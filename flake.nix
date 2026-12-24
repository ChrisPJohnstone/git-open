{
  description = "git-open - Open git repo in browser";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [ self.packages.${system}.default ];

            packages = with pkgs; [
              gnumake
              golangci-lint
            ];
          };
        }
      );
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          buildGoModule = pkgs.buildGoModule.override { go = pkgs.go_latest; };
        in
        {
          default = buildGoModule {
            pname = "git-open";
            src = self;
            version = self.shortRev or self.dirtyShortRev;
            vendorHash = "sha256-QlRs9QG7fiZ1+7frrghzdPCysgr9Eq25x8G+e7P/erQ=";
          };
        }
      );
    };
}
