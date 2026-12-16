{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
  wayland,
}:

let
  pname = "noteriv";
  version = "3.2.1";

  src = fetchurl {
    url = "https://github.com/thejacedev/Noteriv/releases/download/v${version}/Noteriv_${version}_amd64.AppImage";
    hash = "sha256-VS1cjNedIiAr/F+WWMb+wvY4haj5nP+2tiUJmLms/ns=";
  };

  # Reuse the official icon shipped inside the AppImage.
  appimageContents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  # Tauri's Linux runtime expects WebKitGTK and the libraries below.
  # The AppImage wrapper supplies them inside its FHS environment.
  extraPkgs =
    pkgs: with pkgs; [
      webkitgtk_4_1
      libsoup_3
      glib-networking
      libayatana-appindicator
      librsvg
      libgpg-error
      libgcrypt
      wayland
    ];

  extraInstallCommands = ''
    # wrapType2 creates the launcher as $out/bin/noteriv.
    # Preload NixOS's Wayland client library to avoid the EGL_BAD_PARAMETER
    # failure caused by the older copy bundled in the AppImage.
    wrapProgram "$out/bin/${pname}" \
      --prefix LD_PRELOAD : \
      "${lib.getLib wayland}/lib/libwayland-client.so.0"

    mkdir -p "$out/share/applications" "$out/share/icons/hicolor/512x512/apps"

    # AppImages normally expose their application icon as .DirIcon.
    if [ -f "${appimageContents}/.DirIcon" ]; then
      install -Dm644 "${appimageContents}/.DirIcon" \
        "$out/share/icons/hicolor/512x512/apps/noteriv.png"
    else
      icon="$(find "${appimageContents}/usr/share/icons" -type f \
        \( -iname '*.png' -o -iname '*.svg' \) 2>/dev/null | head -n1)"
      if [ -z "$icon" ]; then
        echo "Could not find the Noteriv icon in the AppImage" >&2
        exit 1
      fi
      install -Dm644 "$icon" \
        "$out/share/icons/hicolor/512x512/apps/noteriv.$(basename "$icon" | sed 's/.*\.//')"
    fi

    cat > "$out/share/applications/noteriv.desktop" <<'EOF_DESKTOP'
    [Desktop Entry]
    Type=Application
    Name=Noteriv
    Comment=Local-first Markdown note-taking app
    Exec=noteriv %U
    Terminal=false
    Categories=Office;Utility;
    StartupNotify=true
    Icon=noteriv
    EOF_DESKTOP
  '';

  meta = {
    description = "Local-first Markdown editor with graph view, plugins and Git/WebDAV sync";
    homepage = "https://github.com/thejacedev/Noteriv";
    downloadPage = "https://github.com/thejacedev/Noteriv/releases";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "noteriv";
  };
}
