{
  lib,
  stdenvNoCC,
  fetchurl,
  cpio,
  xar,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "azookey";
  version = "0.1.5";

  src = fetchurl {
    url = "https://github.com/azooKey/azooKey-Desktop/releases/download/v${finalAttrs.version}/azooKey-release-signed.pkg";
    hash = "sha256-yMZMe30w55y2P/+OGVMZICYqS7w7rNT1LSoUK/EOMOU=";
  };

  nativeBuildInputs = [
    cpio
    xar
  ];

  unpackPhase = ''
    runHook preUnpack
    xar -xf $src
    gunzip -c azooKey-tmp.pkg/Payload | cpio -idm
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Library/Input Methods"
    cp -R azooKeyMac.app "$out/Library/Input Methods"
    runHook postInstall
  '';

  # Fixup rewrites files that the code signature covers.
  dontFixup = true;

  meta = {
    description = "Japanese input method with neural kana-kanji conversion";
    homepage = "https://github.com/azooKey/azooKey-Desktop";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
