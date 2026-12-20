{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  alsa-lib,
  dbus,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxext,
  vulkan-loader,
  wayland,
}:
stdenv.mkDerivation rec {
  pname = "effectcraft";
  version = "0.27.0";

  src = fetchurl {
    url = "https://github.com/storytold/effectcraft/releases/download/v${version}/effectcraft-${version}-linux-x86_64.tar.gz";
    hash = "sha256-3JN0pwzBUaSgDO6i2/oOkBgcb6iddNERiQeUpiwMsoU=";
  };

  sourceRoot = "effectcraft-${version}-linux-x86_64";

  nativeBuildInputs = [makeWrapper];

  runtimeLibs = [
    alsa-lib
    dbus
    libglvnd
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxext
    vulkan-loader
    wayland
  ];

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin share $out/
    wrapProgram $out/bin/effectcraft \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}:/run/opengl-driver/lib" \
      --prefix XDG_DATA_DIRS : "$out/share:/run/opengl-driver/share"
    runHook postInstall
  '';

  meta = {
    description = "Open-source motion graphics and visual effects compositor";
    homepage = "https://github.com/storytold/effectcraft";
    license = with lib.licenses; [mit asl20];
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = ["x86_64-linux"];
    mainProgram = "effectcraft";
  };
}
