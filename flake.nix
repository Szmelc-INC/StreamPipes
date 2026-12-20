{
  description = "Toolkit of virtual /dev streams (asciibuffer, shortlog, syspeek, gpt)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        streampipes = pkgs.stdenv.mkDerivation {
          pname = "streampipes";
          version = "0.1.0-unstable-${self.shortRev or self.dirtyShortRev or "dirty"}";
          src = ./.;
          nativeBuildInputs = [ pkgs.gcc ];
          installPhase = ''
            runHook preInstall
            make DESTDIR=$out PREFIX=/ install
            install -Dm644 LICENSE $out/share/licenses/streampipes/LICENSE
            runHook postInstall
          '';
          meta = {
            description = "Virtual /dev streams toolkit";
            homepage = "https://github.com/Szmelc-INC/StreamPipes";
            license = pkgs.lib.licenses.mit;
            platforms = pkgs.lib.platforms.linux;
          };
        };
        default = streampipes;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell { packages = with pkgs; [ gcc ]; };
      });
    };
}
