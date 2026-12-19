{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "clipy";
  version = "1.4.2";

  src = fetchurl {
    url = "https://github.com/Clipy/Clipy/releases/download/${finalAttrs.version}/Clipy_${finalAttrs.version}.dmg";
    hash = "sha256-HqpgdsEdMeNCf3dcErev290U3t+WgoOQzzZTdq3CJaI=";
  };

  nativeBuildInputs = [ undmg ];
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R Clipy.app $out/Applications
    runHook postInstall
  '';

  meta = {
    description = "Clipboard extension app for macOS";
    homepage = "https://github.com/Clipy/Clipy";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
