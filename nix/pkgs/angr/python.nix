{ python3 }:

# Both libraries call pycparser's private token-stream constructor. In 3.12
# it takes a token reader, as in pycparser's own CParser.parse.
let
  useTokenReader = package: file: package.overridePythonAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace ${file} \
        --replace-fail '_TokenStream(self.clex)' '_TokenStream(self.clex.token)'
    '';
  });
in
python3.override {
  packageOverrides = _: prev: {
    angr = useTokenReader prev.angr "angr/sim_type.py";
    declib = useTokenReader prev.declib "declib/api/type_parser.py";
  };
}
