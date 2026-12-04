{
  description = "Atelier: installer and updater for Froment Software apps";

  # The binary cache that CI fills: nix run and nix develop download prebuilt derivations.
  nixConfig = {
    extra-substituters = ["https://cache.froment.software"];
    extra-trusted-public-keys = ["homelab-cache-1:ZaUHSv8slKsAKc9kd0AGI8p1HUjUumfho7ShgUVlnUg="];
  };

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2605";
    git-hooks = {
      url = "https://flakehub.com/f/cachix/git-hooks.nix/0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    formula = {
      url = "github:sachahjkl/formula/v0.4.3";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        git-hooks.follows = "git-hooks";
      };
    };
    gui_toolkit = {
      url = "github:sachahjkl/gui_toolkit/62444e4d0282c67ed25a474c3a01842e03b41a94";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        git-hooks.follows = "git-hooks";
        formula.follows = "formula";
      };
    };
  };

  outputs = {
    nixpkgs,
    git-hooks,
    formula,
    gui_toolkit,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (pkgs) lib;

    formulaPkg = formula.packages.${system}.default;

    runtime = with pkgs; [
      vulkan-loader
      mesa
      libxkbcommon
      wayland
      libx11
      libxcb
      libxcb-cursor
      fontconfig
      freetype
      dbus
    ];

    atelier = pkgs.stdenvNoCC.mkDerivation {
      pname = "atelier";
      version = "0.12.11";
      src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [
          ./build.fm
          ./src
          ./i18n
          ./CHANGELOG.md
          ./LICENSE
        ];
      };
      nativeBuildInputs = [formulaPkg];
      dontConfigure = true;
      dontFixup = true;
      buildPhase = ''
        runHook preBuild
        formula --release --collection gt=${gui_toolkit}/src --out "$TMPDIR/out" build build.fm
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        install -Dm755 "$TMPDIR/out/atelier" "$out/bin/atelier"
        runHook postInstall
      '';
    };

    ateliertool = pkgs.stdenvNoCC.mkDerivation {
      pname = "ateliertool";
      version = "0.12.11";
      src = lib.fileset.toSource {
        root = ./.;
        fileset = ./tools/ateliertool;
      };
      nativeBuildInputs = [formulaPkg pkgs.makeWrapper];
      dontConfigure = true;
      dontFixup = true;
      buildPhase = ''
        runHook preBuild
        formula --release --collection gt=${gui_toolkit}/src --out "$TMPDIR/out" build tools/ateliertool/build.fm
        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall
        install -Dm755 "$TMPDIR/out/ateliertool" "$out/bin/ateliertool"
        wrapProgram "$out/bin/ateliertool" --set-default FORMULA_BIN "${formulaPkg}/bin/formula"
        runHook postInstall
      '';
    };

    formulaTests =
      pkgs.runCommand "atelier-formula-tests" {
        nativeBuildInputs = [formulaPkg];
      } ''
        export HOME="$TMPDIR"
        cp -r ${
          lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./build.fm
              ./src
              ./tests
              ./i18n
              ./CHANGELOG.md
              ./LICENSE
            ];
          }
        } "$TMPDIR/work"
        chmod -R u+w "$TMPDIR/work"
        cd "$TMPDIR/work"
        formula --collection gt=${gui_toolkit}/src test tests/test_atelier.fm
        formula --release --collection gt=${gui_toolkit}/src test tests/test_atelier.fm
        formula --collection gt=${gui_toolkit}/src test tests/test_parity.fm
        formula --release --collection gt=${gui_toolkit}/src test tests/test_parity.fm
        ${atelier}/bin/atelier --headless-test
        touch "$out"
      '';

    preCommitCheck = git-hooks.lib.${system}.run {
      package = pkgs.prek;
      src = ./.;
      hooks = {
        alejandra.enable = true;
        deadnix.enable = true;
        statix.enable = true;
      };
    };
  in {
    packages.${system} = {
      default = atelier;
      inherit atelier ateliertool;
      formula = formulaPkg;
    };
    checks.${system} = {
      pre-commit = preCommitCheck;
      formula_tests = formulaTests;
    };
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      packages = [formulaPkg ateliertool] ++ (with pkgs; [sway dbus libwebp]) ++ preCommitCheck.enabledPackages;
      buildInputs = [pkgs.fontconfig];
      shellHook =
        preCommitCheck.shellHook
        + ''
          export FORMULA_BIN=${formulaPkg}/bin/formula
          export LD_LIBRARY_PATH=${lib.makeLibraryPath runtime}
        '';
    };
  };
}
