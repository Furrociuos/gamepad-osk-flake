{
  description = "gamepad-osk - gamepad-controlled on-screen keyboard (standalone package + NixOS module)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Both are pinned by flake.lock.
    # Update with: nix flake update gamepad-osk-src
    gamepad-osk-src = {
      url = "github:0x90shell/gamepad-osk";
      flake = false;
    };
    promptfont-src = {
      url = "github:Shinmera/promptfont";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, gamepad-osk-src, promptfont-src }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in
    {
      packages = forAllSystems (pkgs: rec {
        # The repo only ships the .sfd source, so build the TTF with fontforge.
        promptfont = pkgs.stdenvNoCC.mkDerivation {
          pname = "promptfont";
          version = "git";
          src = promptfont-src;
          nativeBuildInputs = [ pkgs.fontforge ];
          dontConfigure = true;
          buildPhase = ''
            runHook preBuild
            fontforge -lang=ff -c 'Open($1); Generate($2)' promptfont.sfd promptfont.ttf
            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall
            install -Dm644 promptfont.ttf $out/share/fonts/truetype/promptfont.ttf
            runHook postInstall
          '';
          meta.license = pkgs.lib.licenses.ofl;
        };

        gamepad-osk = pkgs.callPackage ./package.nix {
          src = gamepad-osk-src;
          inherit promptfont;
        };

        default = gamepad-osk;
      });

      overlays.default = final: _prev: {
        gamepad-osk = self.packages.${final.stdenv.hostPlatform.system}.gamepad-osk;
      };

      nixosModules.default = import ./module.nix { inherit self; };
    };
}
