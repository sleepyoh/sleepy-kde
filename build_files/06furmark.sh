#!/bin/bash
set -ouex pipefail

# FurMark from the official Linux build. geeks3d has no stable "latest" link, so the URL
# and sha256 are read from Flathub's manifest, which tracks each release.
MANIFEST=$(curl -fsSL https://raw.githubusercontent.com/flathub/com.geeks3d.furmark/master/com.geeks3d.furmark.yml)
URL=$(grep -o 'https://gpumagick.com/[^ ]*_linux64\.7z' <<< "$MANIFEST")
SHA256=$(grep -A1 '_linux64\.7z' <<< "$MANIFEST" | grep -o 'sha256: [0-9a-f]\{64\}' | cut -d' ' -f2)
test -n "$URL" && test -n "$SHA256"

cd /tmp
curl -fsSL -o furmark.7z "$URL"
echo "$SHA256  furmark.7z" | sha256sum -c
7z x -o/tmp furmark.7z >/dev/null
rm furmark.7z
mv /tmp/FurMark_linux64 /usr/lib/furmark
chmod -R u=rwX,go=rX /usr/lib/furmark
chmod 755 /usr/lib/furmark/FurMark_GUI /usr/lib/furmark/furmark

# FurMark writes its logs next to the binaries, and /usr is read-only, so point them at /tmp
ln -sf /tmp/furmark_gui_log.txt /usr/lib/furmark/_geexlab_log.txt
ln -sf /tmp/furmark_log.txt /usr/lib/furmark/_furmark_log.txt

# Launchers (symlinks, so FurMark finds its files next to the real binary), icon and menu entry
ln -s /usr/lib/furmark/FurMark_GUI /usr/bin/FurMark_GUI
ln -s /usr/lib/furmark/furmark /usr/bin/furmark

curl -fsSL -o /tmp/furmark.png https://www.geeks3d.com/furmark/i/20240220-furmark-logo-02.png
install -Dm644 /tmp/furmark.png /usr/share/pixmaps/furmark.png
rm /tmp/furmark.png

cat > /usr/share/applications/furmark.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=FurMark
Comment=OpenGL and Vulkan GPU stress test
Exec=FurMark_GUI
Icon=furmark
Terminal=false
Categories=System;
Keywords=FurMark;OpenGL;Vulkan;GPU;Stress;Benchmark;Test;
DESKTOP
