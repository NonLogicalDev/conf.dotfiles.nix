{ pkgs, pname, ... }:

pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname;
  version = "0.5.0";

  # The editor extension is still available in the exact2-final release.
  src = pkgs.fetchFromGitHub {
    owner = "expo";
    repo = "exact";
    rev = "6c5aa5ea7ce7436deecdc363df92dac5e390a3f2";
    hash = "sha256-VSKoTdEqR3553mEzoAk9Oyae6oBRKURLng85Fb5VuLQ=";
  };

  nativeBuildInputs = [
    pkgs.vsce
    pkgs.bun
    pkgs.jq
    pkgs.writableTmpDirAsHomeHook
  ];

  buildPhase = ''
    runHook preBuild
    cd editors/vscode
    jq -e '.publisher == "exact" and .name == "exact-contract" and .version == "${finalAttrs.version}"' package.json
    cp ../../LICENSE .
    jq '.files += ["LICENSE"]' package.json > manifest.json
    mv manifest.json package.json
    vsce package --no-dependencies --allow-missing-repository --out exact-contract.vsix
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    # These upstream editor tests do not require the optional Contract CLI.
    bun test ./vscode.test.mjs -t 'a view repeats|a number with|TypeScript 7 extension|Enter indents|Forma grammar'
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 exact-contract.vsix "$out/exact-contract.vsix"
    runHook postInstall
  '';

  meta = {
    description = "Exact Contract language support for VSCodium and VS Code";
    license = pkgs.lib.licenses.mit;
    homepage = "https://github.com/expo/exact/tree/exact2-final/editors/vscode";
  };
})
