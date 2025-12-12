{
  lib,
  stdenv,
  rustPlatform,
  fetchurl,
  pkg-config,
  bun,
  cargo-tauri,
  wrapGAppsHook3,
  cmake,
  makeWrapper,
  openssl,
  alsa-lib,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  librsvg,
  glib,
  gdk-pixbuf,
  cairo,
  pango,
  at-spi2-atk,
  libayatana-appindicator,
  vulkan-loader,
  vulkan-headers,
  dbus,
}:

let
  version = "0.6.6";

  vadModel = fetchurl {
    url = "https://blob.handy.computer/silero_vad_v4.onnx";
    sha256 = "sha256-o16/Uv085fFGmyo2FY26dhvEe5c+ozgrMYbKFbH1ryg=";
  };
in
rustPlatform.buildRustPackage {
  pname = "handy";
  inherit version;

  src = ./..;

  cargoRoot = "src-tauri";

  cargoLock = {
    lockFile = ../src-tauri/Cargo.lock;
    outputHashes = {
      # Git dependencies - run `nix build` to get correct hashes from error output
      # Example: "error: hash mismatch ... got: sha256-XXXX"
      "rdev-0.5.0-2" = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
      "vad-rs-0.1.5" = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
      "rodio-0.20.1" = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
    };
  };

  nativeBuildInputs = [
    pkg-config
    cargo-tauri
    bun
    wrapGAppsHook3
    cmake
    makeWrapper
  ];

  buildInputs = [
    openssl
    alsa-lib
    gtk3
    webkitgtk_4_1
    libsoup_3
    librsvg
    glib
    gdk-pixbuf
    cairo
    pango
    at-spi2-atk
    libayatana-appindicator
    vulkan-loader
    vulkan-headers
    dbus
  ];

  # Disable default cargo build phases - we use cargo-tauri instead
  dontCargoBuild = true;
  doCheck = false;

  postPatch = ''
    # Setup VAD model
    mkdir -p src-tauri/resources/models
    cp ${vadModel} src-tauri/resources/models/silero_vad_v4.onnx
  '';

  preBuild = ''
    # Build frontend
    export HOME=$TMPDIR
    bun install --frozen-lockfile
    bun run build
  '';

  buildPhase = ''
    runHook preBuild

    export WEBKIT_DISABLE_DMABUF_RENDERER=1
    cd src-tauri
    cargo tauri build --bundles none

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp src-tauri/target/release/handy $out/bin/

    mkdir -p $out/share/applications
    mkdir -p $out/share/icons/hicolor/256x256/apps

    cat > $out/share/applications/handy.desktop << 'EOF'
[Desktop Entry]
Name=Handy
Comment=Voice-to-text transcription
Exec=handy
Icon=handy
Terminal=false
Type=Application
Categories=Utility;Audio;
EOF

    cp src-tauri/icons/icon.png $out/share/icons/hicolor/256x256/apps/handy.png 2>/dev/null || true

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/handy \
      --set WEBKIT_DISABLE_DMABUF_RENDERER 1 \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
        vulkan-loader
        libayatana-appindicator
        gtk3
        webkitgtk_4_1
        libsoup_3
      ]}
  '';

  meta = with lib; {
    description = "Voice-to-text transcription app";
    homepage = "https://github.com/cjpais/Handy";
    license = licenses.mit;
    maintainers = [ ];
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "handy";
  };
}
