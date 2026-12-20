{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  wayland,
  libxkbcommon,
  libglvnd,
  vulkan-loader,
  dbus,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libxrender,
  libxext,
  libxcb,
  zenity,
}:
stdenv.mkDerivation rec {
  pname = "solidcraft";
  version = "0.68.0";

  src = fetchurl {
    url = "https://github.com/tangency-labs/solidcraft/releases/download/v${version}/solidcraft-${version}-linux-x86_64.tar.gz";
    hash = "sha256-uFZDvxsjwu24ElRKunZO5x9vtEZYOvj0Ok0O5DcI56c=";
  };

  sourceRoot = "solidcraft-${version}-linux-x86_64";

  nativeBuildInputs = [makeWrapper];

  runtimeLibs = [
    wayland
    libxkbcommon
    libglvnd
    vulkan-loader
    dbus
    libx11
    libxcursor
    libxi
    libxrandr
    libxrender
    libxext
    libxcb
  ];

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r bin share lib $out/
    wrapProgram $out/bin/solidcraft \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}:/run/opengl-driver/lib" \
      --suffix PATH : "${lib.makeBinPath [zenity]}" \
      --set-default XDG_DATA_DIRS /usr/local/share:/usr/share \
      --prefix XDG_DATA_DIRS : "$out/share:/run/opengl-driver/share"
    runHook postInstall
  '';

  meta = {
    description = "Open-source parametric 3D CAD application";
    homepage = "https://solidcraft.io";
    license = with lib.licenses; [mit asl20];
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    platforms = ["x86_64-linux"];
    mainProgram = "solidcraft";
  };
}
