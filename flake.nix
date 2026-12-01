{
  description = "aoc dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixfmt-tree
          fish
          just

          beam29Packages.elixir_1_20
          zig
        ];

        shellHook = ''
          case "$-" in
            *i*) exec fish ;;
          esac
        '';
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
