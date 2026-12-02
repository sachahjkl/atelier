{
  description = "Atelier: installer and updater for Froment Software apps";

  # The binary cache that the CI fills: nix run and nix develop download what it already built.
  nixConfig = {
    extra-substituters = ["https://cache.froment.software"];
    extra-trusted-public-keys = ["homelab-cache-1:ZaUHSv8slKsAKc9kd0AGI8p1HUjUumfho7ShgUVlnUg="];
  };

  inputs = {
    # The toolkit, at the submodule's commit: reuse its prebuilt `odin` and `native` (libgt_native.a)
    # derivations directly from https://cache.froment.software (0s Cargo).
    gui_toolkit = {
      url = "github:sachahjkl/gui_toolkit/a35b7fe0a0df9eba2489127500ade45b36335122";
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
    gui_toolkit,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    inherit (pkgs) lib;

    inherit (gui_toolkit.packages.${system}) odin;
    gtNative = gui_toolkit.packages.${system}.native;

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
      curl # gt:http opens libcurl at run time: the updates, and the live check's DevTools WebSocket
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
      inherit odin;
      gt-native = gtNative;
    };
    checks.${system}.pre-commit = preCommitCheck;
    formatter.${system} = pkgs.alejandra;

    devShells.${system}.default = pkgs.mkShell {
      # (sway and dbus: ateliertool shots and live; gh and curl: the programs' releases, ateliertool bundle; libwebp: site build)
      packages = [odin] ++ (with pkgs; [sway dbus gh curl libwebp]) ++ preCommitCheck.enabledPackages;
      buildInputs = [pkgs.fontconfig];
      shellHook =
        preCommitCheck.shellHook
        + ''
          export GT_NATIVE_PREBUILT=${gtNative}
          export LD_LIBRARY_PATH=${lib.makeLibraryPath runtime}
        '';
    };
  };
}
