# AEL の公式リリースバイナリ（https://github.com/0xff-ai/ael/releases）。
# hash はリリースの SHA256SUMS に載っている値。更新時は version と一緒に差し替える。
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
let
  version = "0.3.0";
  sources = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-gnu";
      sha256 = "77fb50379f891f3ae3923cd16dbd9d64b5da8dfcbc3b19fc58583ac9240c4b4c";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-gnu";
      sha256 = "09456de5f2de2560cd496b8509034458077e1db5ab458e19edc652a643d38ecb";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      sha256 = "28706e5ec4373fa09a58b8ffcd8683aee5a4ae2543779331ee842958372fa016";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "ael";
  inherit version;

  src = fetchurl {
    url = "https://github.com/0xff-ai/ael/releases/download/v${version}/ael-${source.target}.tar.gz";
    inherit (source) sha256;
  };
  sourceRoot = ".";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ (lib.getLib stdenv.cc.cc) ];

  # macOS の署名を壊さないように strip しない
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ael "$out/bin/ael"
    runHook postInstall
  '';

  meta = {
    description = "Agentic Engineering Language CLI";
    homepage = "https://ael.sh";
    license = lib.licenses.asl20;
    mainProgram = "ael";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
