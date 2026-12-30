#!/usr/bin/env bash
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd)
PAYLOAD=$(realpath "${1:?native Linux payload directory}")
VERSION=${2:?version (e.g. 0.117)}
APP=com.greenkappalabs.AWEntities
RUNTIME=org.freedesktop.Platform/x86_64/25.08
if [ -x "$HERE/tools/root/usr/bin/flatpak" ]; then
  export LD_LIBRARY_PATH="$HERE/tools/root/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  export FLATPAK_VALIDATE_ICON="$HERE/tools/root/usr/libexec/flatpak-validate-icon"
  FP="$HERE/tools/root/usr/bin/flatpak"
  OST="$HERE/tools/root/usr/bin/ostree"
else
  FP=$(command -v flatpak)
  OST=$(command -v ostree)
fi
BUILD="$HERE/build-$VERSION"
REPO="$HERE/repo-$VERSION"
BUNDLE="$HERE/AWEntities-IRREGULAR-$VERSION-x86_64.flatpak"
mkdir -p "$BUILD/files/bin" "$BUILD/files/share/awentities" "$BUILD/files/share/licenses/$APP" "$BUILD/export/share/applications" "$BUILD/export/share/icons/hicolor/256x256/apps" "$BUILD/export/share/metainfo"
for f in AWEntities.x86_64 AWEntities.pck; do
   rm -f "$BUILD/files/share/awentities/$f"; ln "$PAYLOAD/$f" "$BUILD/files/share/awentities/$f" || cp "$PAYLOAD/$f" "$BUILD/files/share/awentities/$f"
done
cp "$PAYLOAD"/GODOT-*.txt "$BUILD/files/share/licenses/$APP/"
cat > "$BUILD/metadata" <<META
[Application]
name=$APP
runtime=$RUNTIME
sdk=org.freedesktop.Sdk/x86_64/25.08
command=awentities

[Context]
shared=ipc;
sockets=x11;wayland;pulseaudio;
devices=dri;input;
filesystems=xdg-data/godot/app_userdata/AWEntities- IRREGULAR:ro;

META
cat > "$BUILD/files/bin/awentities" <<'WRAPPER'
#!/bin/sh
set -eu
old="$HOME/.local/share/godot/app_userdata/AWEntities- IRREGULAR"
new="$XDG_DATA_HOME/godot/app_userdata/AWEntities- IRREGULAR"
# Import native saves only when the sandbox has no existing game data. The source remains read-only.
if [ -d "$old" ] && [ ! -e "$new" ]; then
    mkdir -p "$(dirname "$new")"
    staging="$new.import-$$"
    if mkdir "$staging" && cp -a -- "$old/." "$staging/"; then
        if [ ! -e "$new" ]; then mv -T -- "$staging" "$new"; else rm -rf -- "$staging"; fi
    else
        printf '%s\n' 'Existing native saved cases could not be copied; original storage is unchanged.' >&2
        rm -rf -- "$staging"
    fi
fi
exec /app/share/awentities/AWEntities.x86_64 "$@"
WRAPPER
chmod 755 "$BUILD/files/bin/awentities"
cat > "$BUILD/export/share/applications/$APP.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=AWEntities: IRREGULAR
Comment=An original paranatural investigation RPG by GreenKappa Labs
Exec=awentities
Icon=$APP
Terminal=false
Categories=Game;RolePlaying;
StartupNotify=true
DESKTOP
python3 - "$PAYLOAD/AWEntities.png" "$BUILD/export/share/icons/hicolor/256x256/apps/$APP.png" <<'PY'
from PIL import Image
import sys
im=Image.open(sys.argv[1]).convert('RGBA'); im.thumbnail((256,256),Image.Resampling.LANCZOS)
canvas=Image.new('RGBA',(256,256));canvas.paste(im,((256-im.width)//2,(256-im.height)//2));canvas.save(sys.argv[2])
PY
cat > "$BUILD/export/share/metainfo/$APP.metainfo.xml" <<METAINFO
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>$APP</id>
  <name>AWEntities: IRREGULAR</name>
  <summary>Investigate reality's anomalies in an original creature-collecting RPG</summary>
  <metadata_license>CC0-1.0</metadata_license>
  <project_license>LicenseRef-proprietary</project_license>
  <developer id="com.greenkappalabs"><name>GreenKappa Labs</name></developer>
  <description><p>Explore Twelve Pines, investigate paranormal incidents, and bond with anomalous entities in Episode Zero of AWEntities: IRREGULAR.</p></description>
  <launchable type="desktop-id">$APP.desktop</launchable>
  <url type="homepage">https://awentities.online/</url>
  <content_rating type="oars-1.1"/>
  <releases><release version="$VERSION-alpha" date="2026-12-30" type="development"/></releases>
</component>
METAINFO
# Keep application files as well as export tree so app retains resources in its sandbox.
mkdir -p "$BUILD/files/share/applications" "$BUILD/files/share/metainfo" "$BUILD/files/share/icons/hicolor/256x256/apps"
cp "$BUILD/export/share/applications/$APP.desktop" "$BUILD/files/share/applications/"
cp "$BUILD/export/share/metainfo/$APP.metainfo.xml" "$BUILD/files/share/metainfo/"
cp "$BUILD/export/share/icons/hicolor/256x256/apps/$APP.png" "$BUILD/files/share/icons/hicolor/256x256/apps/"
"$FP" build-export --disable-sandbox --no-update-summary "$REPO" "$BUILD" stable
"$FP" build-bundle --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo "$REPO" "$BUNDLE" "$APP" stable
sha256sum "$BUNDLE" > "$BUNDLE.sha256"
"$OST" --repo="$REPO" fsck
"$OST" --repo="$REPO" show "app/$APP/x86_64/stable"
sha256sum "$PAYLOAD/AWEntities.pck" "$BUILD/files/share/awentities/AWEntities.pck"
ls -lh "$BUNDLE"
