{
  lib,
  stdenvNoCC,
  rustPlatform,
  bun,
  nodejs,
  cmake,
  ninja,
  pkg-config,
  boost,
  openssl,
  zlib,
  sqlite,
  torrentialSrc,
  libtorrentSrc,
  trySignalSrc,
}: let
  # The engine links libtorrent and OpenSSL statically (see crates/engine/build.rs),
  # so OpenSSL has to be the static build. pkgsStatic would give musl, which a
  # glibc binary cannot link against.
  staticOpenssl = openssl.override {static = true;};

  # crates/daemon/build.rs embeds the web app in the binary, building web/ with
  # bun unless TORRENTIAL_WEB_DIST points at an already built copy. bun install
  # needs the network, so the web app is built as a fixed-output derivation and
  # handed to the Rust build.
  webDist = stdenvNoCC.mkDerivation {
    pname = "torrential-web";
    version = torrentialSrc.version or "unstable";

    src = "${torrentialSrc}/web";

    nativeBuildInputs = [bun nodejs];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR
      bun install --frozen-lockfile
      # bun writes bin scripts with `#!/usr/bin/env node`, and the sandbox has no
      # /usr/bin/env. `patchShebangs node_modules/.bin` does nothing because those
      # entries are symlinks, so patch the files they point at.
      patchShebangs node_modules/typescript/bin node_modules/vite/bin
      bun run build --outDir dist --emptyOutDir
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist/. $out/
      runHook postInstall
    '';

    outputHashMode = "recursive";
    outputHash = "sha256-o2rT5sxSVlDIcWIVbagdcZvVbuIAE8t/W7sI3KE4D44=";
  };
in
  rustPlatform.buildRustPackage {
    pname = "torrential";
    version = torrentialSrc.version or "unstable";

    src = torrentialSrc;

    cargoLock.lockFile = "${torrentialSrc}/Cargo.lock";

    # vendor/libtorrent is a git submodule, which flake source fetches leave out.
    postPatch = ''
      mkdir -p vendor/libtorrent
      cp -r ${libtorrentSrc}/. vendor/libtorrent/
      chmod -R u+w vendor/libtorrent
      mkdir -p vendor/libtorrent/deps/try_signal
      cp -r ${trySignalSrc}/. vendor/libtorrent/deps/try_signal/
      chmod -R u+w vendor/libtorrent/deps/try_signal
    '';

    nativeBuildInputs = [
      cmake
      ninja
      pkg-config
      rustPlatform.bindgenHook
    ];

    # cmake and ninja are here for libtorrent's build script, not for stdenv:
    # keep cargo's own configure/build/install phases.
    dontUseCmakeConfigure = true;
    dontUseNinjaBuild = true;
    dontUseNinjaCheck = true;
    dontUseNinjaInstall = true;

    buildInputs = [
      boost
      staticOpenssl
      zlib
      sqlite
    ];

    env = {
      BOOST_ROOT = "${boost.dev}";
      OPENSSL_ROOT_DIR = "${staticOpenssl.dev}";
      OPENSSL_INCLUDE_DIR = "${staticOpenssl.dev}/include";
      OPENSSL_LIB_DIR = "${staticOpenssl.out}/lib";
      TORRENTIAL_WEB_DIST = "${webDist}";
    };

    # Build and install only the CLI; the crates it depends on come along.
    cargoBuildFlags = ["--package" "torrential"];
    cargoInstallFlags = ["--path" "crates/torrential"];

    # nixpkgs' Rust setup exports AWS_LC_SYS_USE_SYSTEM=1, which makes aws-lc-sys
    # (pulled in by rustls) look for a system AWS-LC and fail, because the
    # OPENSSL_* variables below point at OpenSSL. Let it build its own copy.
    preBuild = ''
      unset AWS_LC_SYS_USE_SYSTEM
    '';

    # The test suite downloads torrents and needs the network.
    doCheck = false;

    meta = {
      description = "Search for torrents and films, and watch them while they download";
      homepage = "https://github.com/nexxeln/torrential";
      license = lib.licenses.mit;
      mainProgram = "torrential";
      platforms = lib.platforms.linux ++ lib.platforms.darwin;
    };
  }
