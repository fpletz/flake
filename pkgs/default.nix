{ lib, inputs, ... }:
let
  byNamePackages =
    pkgs:
    lib.filesystem.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ./by-name;
    };
in
{
  perSystem =
    { pkgs, system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [
          inputs.self.overlays.default
        ];
        config.allowUnfreePredicate =
          pkg:
          builtins.elem (lib.getName pkg) [
            "barbar.nvim"
            "git-conflict.nvim"
          ];
      };

      packages = {
        nvim = inputs.nixvim.legacyPackages.${system}.makeNixvimWithModule {
          inherit pkgs;
          module = import ../home/nixvim;
        };
      }
      // byNamePackages pkgs;
    };

  flake.overlays.default =
    final: prev:
    byNamePackages final
    // {
      # FIXME: remove when https://github.com/NixOS/nixpkgs/pull/606829 is merged
      nixd = prev.nixd.override { llvmPackages = final.llvmPackages_21; };
    };
}
