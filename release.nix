# You can build this repository using Nix by running:
#
#     $ nix-build
#
# You can also open up this repository inside of a Nix shell by running:
#
#     $ nix-shell
#
# ... and then Nix will supply the correct Haskell development environment for
# you
let
  packageSet = builtins.getFlake "github:bglgwyng/my-ghc9141-package-set?ref=base";
  system = builtins.currentSystem;
  pkgs = packageSet.legacyPackages.${system};
  haskellLib = packageSet.inputs.nixpkgs.legacyPackages.${system}.haskell.lib;

  haskellPackages = pkgs.haskellPackages.override {
    overrides = haskellPackagesNew: haskellPackagesOld: {
      mmorph = haskellLib.doJailbreak
        (haskellPackagesNew.callHackage "mmorph" "1.2.1" { });
      monad-control = haskellLib.doJailbreak
        (haskellPackagesNew.callHackage "monad-control" "1.0.3.1" { });
      pipes = haskellLib.dontCheck
        (haskellPackagesNew.callHackage "pipes" "4.3.16" {
          QuickCheck = null;
          criterion = null;
          optparse-applicative = null;
          test-framework = null;
          test-framework-quickcheck2 = null;
        });
      pipes-safe = haskellPackagesNew.callPackage ./default.nix { };
      void = haskellPackagesNew.callHackage "void" "0.7.3" { };
    };
  };

in
  { pipes-safe = haskellPackages.pipes-safe;
  }
