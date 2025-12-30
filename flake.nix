{
  description = "Flake Configuration";

  inputs = {
    flake-compat.url = "https://flakehub.com/f/edolstra/flake-compat/1.tar.gz";
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1.*.tar.gz";
  };
  outputs =
    { self
    , nixpkgs
    , flake-compat
    ,
    }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-darwin" ];
      forEachSupportedSystem = f:
        nixpkgs.lib.genAttrs supportedSystems (system:
          f {
            pkgs = import nixpkgs {
              inherit system;
            };
          });
    in
      {
      devShells = forEachSupportedSystem ({ pkgs }: {
        default = pkgs.mkShell {
          packages = (with pkgs; [
            jdk17
            ant
            go
            python311
            maven
          ]);
          shellHook = ''
            export CASSANDRA_USE_JDK11=true
            export CASSANDRA_JDK_UNSUPPORTED=true
            '';
        };
      });
    };
}
