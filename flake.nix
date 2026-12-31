{
  description = "Dev shell for this ansible repo";

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.11";
  };
  outputs = {
    self,
    nixpkgs,
  }: let
    # Supported systems for your flake packages, shell, etc.
    systems = [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
    ];
    # This is a function that generates an attribute by calling a function you
    # pass to it, with each system as an argument
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
    devShells = forAllSystems (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            (pkgs.python314.withPackages (python-pkgs:
              with python-pkgs; [
                # select Python packages here
                python-lsp-server
                python-lsp-ruff
                pylsp-mypy
                pylsp-rope
                requests
                sentry-sdk
              ]))
            ruff
          ];
        };
      }
    );
  };
}
