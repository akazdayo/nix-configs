{
  lib,
  stdenv,
  bash,
  coreutils,
  fetchurl,
  _7zz,
  python3,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  brotli,
  cairo,
  cups,
  fontconfig,
  freetype,
  glib,
  gtk3,
  harfbuzz,
  krb5,
  dbus,
  libdrm,
  libgbm,
  libglvnd,
  libusb1,
  libx11,
  libxaw,
  libxcb,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-util,
  libxcb-wm,
  libxkbcommon,
  libxrandr,
  libxt,
  pango,
  systemdLibs,
  wayland,
  zlib,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rebocap";
  version = "0.1-preview-1";

  src = fetchurl {
    url = "https://doc.rebocap.com/files/rebocap-linux-preview-0.1-1.run";
    hash = "sha256-ZLimhkPu5AKdOTDwQtI0hShsTC3YDCjMnb5bxwL8N5c=";
  };

  nativeBuildInputs = [
    _7zz
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
    python3
  ];

  buildInputs = [
    brotli
    cairo
    cups
    fontconfig
    freetype
    glib
    gtk3
    harfbuzz
    krb5
    dbus
    libdrm
    libgbm
    libglvnd
    libx11
    libxaw
    libxcb
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-util
    libxcb-wm
    libxkbcommon
    libxrandr
    libxt
    pango
    stdenv.cc.cc.lib
    systemdLibs
    wayland
    zlib
    zstd
  ];

  dontBuild = true;
  dontStrip = true;

  unpackPhase = ''
    runHook preUnpack

    mkdir rebocap
    cd rebocap
    python3 ${./unpack-installer.py} "$src"

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    app="$out/lib/rebocap"
    mkdir -p "$app" "$out/share"
    mv icons "$out/share/"
    rm rebocap-ui uninstall.sh rebocap-installed-files.bin
    # The bundled Qt lacks the private library needed by the KMS plugin.
    rm PySide6/qt-plugins/egldeviceintegrations/libqeglfs-kms-integration.so
    mv ./* "$app/"

    install -Dm644 ${./70-rebocap.rules} "$out/lib/udev/rules.d/70-rebocap.rules"

    # The vendor installer scripts target mutable system directories.
    rm -r "$app/linux"
    rm -f "$app"/data/rebo3d{,_linux/bin}/{app*.log*,pipe_port*,rebocap_ogre.log*}

    {
      echo '#!${bash}/bin/bash'
      cat ${./launcher.sh}
    } > launcher.in
    substitute launcher.in launcher \
      --subst-var-by app "$app" \
      --subst-var-by libgl "${lib.getLib libglvnd}" \
      --subst-var-by libusb "${lib.getLib libusb1}"
    install -Dm755 launcher "$out/bin/rebocap"
    wrapProgram "$out/bin/rebocap" \
      --prefix PATH : "${lib.makeBinPath [ coreutils ]}"

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath --no-recurse "$out/lib/rebocap"
    addAutoPatchelfSearchPath "$out/lib/rebocap/lib"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "rebocap";
      desktopName = "Rebocap";
      exec = "rebocap";
      icon = "rebocap";
      categories = [ "Graphics" ];
    })
  ];

  meta = {
    description = "Rebocap motion capture client";
    homepage = "https://doc.rebocap.com/";
    downloadPage = "https://doc.rebocap.com/docs/tutorial/software_install/";
    license = lib.licenses.unfree;
    mainProgram = "rebocap";
    platforms = [ "x86_64-linux" ];
  };
})
