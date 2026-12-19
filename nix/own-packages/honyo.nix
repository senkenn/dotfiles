{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "honyo";
  version = "0.7.2";

  src = fetchurl {
    url = "https://github.com/eukarya-inc/honyo/releases/download/v${finalAttrs.version}/Honyo-${finalAttrs.version}-arm64-mac.zip";
    hash = "sha256-nLOshBIWe0rlhrskArxCAeZz1QrJWeACpynwHXA/g8I=";
  };

  nativeBuildInputs = [ unzip ];
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R Honyo.app $out/Applications
    runHook postInstall
  '';

  meta = {
    description = "AI-powered instant translation with double Ctrl/Cmd+C";
    homepage = "https://github.com/eukarya-inc/honyo";
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
