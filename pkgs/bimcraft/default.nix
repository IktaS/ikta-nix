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
  pname = "bimcraft";
  version = "1.0.0-pre.1";

  src = fetchurl {
    url = "https://github.com/IPedrax/BIMCraft/releases/download/v${version}/bimcraft-${version}-linux-x86_64.tar.gz";
    hash = "sha256-1pMsVVqrfG53YYIwM/6B4ftMslmCg/QKFls6UNoq408=";
  };

  sourceRoot = "bimcraft-${version}-linux-x86_64";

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
    for bin in bimcraft bimcraft-cli; do
      wrapProgram $out/bin/$bin \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}:/run/opengl-driver/lib" \
        --prefix XDG_DATA_DIRS : "$out/share:/run/opengl-driver/share"
    done
    runHook postInstall
  '';

  meta = {
    description = "Open-source building information modeling (BIM) app";
    homepage = "https://github.com/IPedrax/BIMCraft";
    license = with lib.licenses; [mit asl20];
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = ["x86_64-linux"];
    mainProgram = "bimcraft";
  };
}
