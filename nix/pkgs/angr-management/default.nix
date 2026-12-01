{ angr-management, callPackage }:

let
  python = callPackage ../angr/python.nix { };
in
(angr-management.override { python3 = python; }).overridePythonAttrs (old: {
  dependencies = old.dependencies ++ python.pkgs.angr.optional-dependencies.unicorn;
})
