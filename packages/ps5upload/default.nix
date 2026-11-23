{
  lib,
  appimageTools,
  fetchurl,
}: let
  inherit (lib.lists) singleton;

  # `ps5upload-desktop` is the upstream AppImage binary and the name its desktop
  # entry, StartupWMClass and icons all use, so the wrapped executable must keep
  # it for the app to appear under the right name in the launcher and on the
  # taskbar.
  pname = "ps5upload-desktop";
  version = "12.6.25";
in
  appimageTools.wrapType2 (finalAttrs: {
    inherit pname version;

    src = fetchurl {
      url = "https://github.com/phantomptr/ps5upload/releases/download/v${version}/PS5Upload-${version}-linux-x64.AppImage";
      hash = "sha256-PaNk2KvHJKTSxbwrSubfuKIQ/A2kSxfVBu3q2tfixnE=";
    };

    # The AppImage already ships a desktop entry and icons; reuse them verbatim
    # so the scheme handler and StartupWMClass stay exactly as upstream set.
    extraInstallCommands =
      /*
      bash
      */
      ''
        install --mode=444 -D ${finalAttrs.contents}/usr/share/applications/PS5Upload.desktop \
          --target-directory "$out/share/applications"

        for size in 32x32 128x128 256x256@2; do
          install --mode=444 -D \
            ${finalAttrs.contents}/usr/share/icons/hicolor/$size/apps/${pname}.png \
            "$out/share/icons/hicolor/$size/apps/${pname}.png"
        done
      '';

    meta = {
      description = "Send games, apps and homebrew to a jailbroken PS5, and manage the console";
      homepage = "https://github.com/phantomptr/ps5upload";
      license = lib.licenses.gpl3Only;
      platforms = singleton "x86_64-linux";
      mainProgram = pname;
    };
  })
