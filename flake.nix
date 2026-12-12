{
  description = "Atelier: high power tools for your desktop";

  # The binary cache that the CI fills: nix run and nix develop download what it already built.
  nixConfig = {
    extra-substituters = ["https://cache.froment.software"];
    extra-trusted-public-keys = ["homelab-cache-1:ZaUHSv8slKsAKc9kd0AGI8p1HUjUumfho7ShgUVlnUg="];
  };

  inputs = {
    # The toolkit, at the submodule's commit: reuse its prebuilt `formula` and `native` (libtrame_native.a)
    # derivations directly from https://cache.froment.software (0s Cargo).
    trame = {
      url = "github:sachahjkl/trame/eabf98cdcf2fe934207477c1fc266f657babe780";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2605";
    git-hooks = {
      url = "https://flakehub.com/f/cachix/git-hooks.nix/0.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    git-hooks,
    trame,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (pkgs) lib;

    inherit (trame.packages.${system}) formula;
    trameNative = trame.packages.${system}.native;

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
      curl # trame:http opens libcurl at run time: the updates, and the live check's DevTools WebSocket
    ];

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
    # (no package of atelier: on Nix each program is installed from its own flake; atelier is the download for the others)
    packages.${system} = {
      inherit formula;
      trame-native = trameNative;
    };
    checks.${system}.pre-commit = preCommitCheck;
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      # (sway and dbus: ateliertool shots and live; gh, curl and jq: the programs' releases, ateliertool bundle; libwebp: site build; patchelf: Linux release interpreter)
      packages = [formula] ++ (with pkgs; [sway dbus gh curl jq libwebp patchelf]) ++ preCommitCheck.enabledPackages;
      buildInputs = [pkgs.fontconfig];
      shellHook =
        preCommitCheck.shellHook
        + ''
          export TRAME_NATIVE_PREBUILT=${trameNative}
          export XDG_DATA_DIRS="${pkgs.mesa}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
          export LD_LIBRARY_PATH=${lib.makeLibraryPath runtime}
        '';
    };
  };
}
