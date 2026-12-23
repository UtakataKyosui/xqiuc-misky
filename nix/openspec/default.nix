# nixpkgs の openspec は 2.0.0 のため、npm の公開版を package-lock.json で固定して使う。
# 更新: package.json の version と依存を書き換え、npm install --package-lock-only を実行する。
{
  lib,
  importNpmLock,
  nodejs,
  writeShellScriptBin,
}:
let
  nodeModules = importNpmLock.buildNodeModules {
    npmRoot = ./.;
    inherit nodejs;
  };
in
writeShellScriptBin "openspec" ''
  exec ${lib.getExe nodejs} ${nodeModules}/node_modules/@fission-ai/openspec/bin/openspec.js "$@"
''
