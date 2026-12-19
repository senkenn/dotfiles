{
  lib,
  stdenv,
  swift,
}:

stdenv.mkDerivation {
  pname = "display-idle-off";
  version = "0";

  src = ./display-idle-off.swift;
  dontUnpack = true;

  nativeBuildInputs = [ swift ];

  buildPhase = ''
    runHook preBuild
    swiftc -O -o display-idle-off $src
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 display-idle-off $out/bin/display-idle-off
    runHook postInstall
  '';

  meta = {
    description = "Turns the display off after the system's display sleep time without input";
    platforms = lib.platforms.darwin;
  };
}
