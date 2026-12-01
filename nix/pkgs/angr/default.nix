# Keep the original angr-python and angr-ipython launchers alongside the angr CLI.
{ lib
, callPackage
, runCommand
}:

let
  python = callPackage ./python.nix { };
  env = python.withPackages (ps:
    [ ps.angr ps.ipython ]
    ++ ps.angr.optional-dependencies.unicorn
    ++ ps.angr.optional-dependencies.angrdb);
in
runCommand "angr-${python.pkgs.angr.version}"
{
  passthru = { inherit env; angrPython = python; };
  meta = {
    description = "Binary analysis platform, with an interpreter and IPython REPL that can import angr";
    homepage = "https://angr.io/";
    license = lib.licenses.bsd2;
    mainProgram = "angr-ipython";
    platforms = lib.platforms.unix;
  };
} ''
  mkdir -p $out/bin
  # Symlinks, not wrapProgram: these are already the wrapped entry points of a
  # python.withPackages env, so PYTHONPATH is baked in and a wrapper would only
  # add a layer.
  ln -s ${env}/bin/python3 $out/bin/angr-python
  ln -s ${env}/bin/ipython $out/bin/angr-ipython
  ln -s ${env}/bin/angr    $out/bin/angr
''
