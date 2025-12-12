{
  lib,
  mkShell,
  pkg-config,
  bun,
  cargo-tauri,
  rustc,
  cargo,
  rust-analyzer,
  cmake,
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
  nodejs,
}:

mkShell {
  nativeBuildInputs = [
    pkg-config
    cargo-tauri
    rustc
    cargo
    rust-analyzer
    cmake
    bun
    nodejs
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

  shellHook = ''
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [
      vulkan-loader
      libayatana-appindicator
      gtk3
      webkitgtk_4_1
      libsoup_3
      alsa-lib
      dbus
    ]}:$LD_LIBRARY_PATH"

    export PKG_CONFIG_PATH="${openssl.dev}/lib/pkgconfig:$PKG_CONFIG_PATH"
    export WEBKIT_DISABLE_DMABUF_RENDERER=1

    # Setup VAD model if not present
    if [ ! -f src-tauri/resources/models/silero_vad_v4.onnx ]; then
      echo "Downloading VAD model..."
      mkdir -p src-tauri/resources/models
      curl -o src-tauri/resources/models/silero_vad_v4.onnx https://blob.handy.computer/silero_vad_v4.onnx
    fi

    echo "Handy dev environment ready. Run: bun tauri dev"
  '';
}
