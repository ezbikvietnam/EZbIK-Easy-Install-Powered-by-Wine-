#!/bin/bash
set -e

echo "=== [1/6] Enabling 32-bit architecture ==="
sudo dpkg --add-architecture i386

echo "=== [2/6] Creating keyrings directory ==="
sudo mkdir -pm755 /etc/apt/keyrings

echo "=== [3/6] Adding WineHQ GPG key ==="
sudo wget -O /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key

echo "=== [4/6] Adding WineHQ repository ==="
. /etc/os-release
CODENAME="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
DISTRO_ID="ubuntu"
[ "$ID" = "debian" ] && DISTRO_ID="debian"
sudo wget -NP /etc/apt/sources.list.d/ "https://dl.winehq.org/wine-builds/${DISTRO_ID}/dists/${CODENAME}/winehq-${CODENAME}.sources"

echo "=== [5/6] Updating package list ==="
sudo apt update

echo "=== [6/6] Installing WineHQ Stable ==="
sudo apt install --install-recommends -y winehq-stable

echo "=== Setting Linux to open .exe files with Wine ==="
sudo tee /usr/local/bin/wine-auto-run >/dev/null << 'RUNNER'
#!/bin/bash
EXE_PATH="$1"
[ -z "$EXE_PATH" ] && exit 1
export WINEPREFIX="${WINEPREFIX:-$HOME/.wine}"
[ ! -d "$WINEPREFIX" ] && wineboot -u >/dev/null 2>&1 || true
cd "$(dirname "$EXE_PATH")" 2>/dev/null || true
exec wine "$EXE_PATH"
RUNNER
sudo chmod +x /usr/local/bin/wine-auto-run

mkdir -p "$HOME/.local/share/applications"
cat << 'DESKTOP' > "$HOME/.local/share/applications/wine-auto-run.desktop"
[Desktop Entry]
Type=Application
Name=Wine Auto Runner
Comment=Open Windows .exe files with Wine
Exec=/usr/local/bin/wine-auto-run %f
Icon=wine
Terminal=false
MimeType=application/x-ms-dos-executable;application/x-msdownload;
NoDisplay=false
DESKTOP

xdg-mime default wine-auto-run.desktop application/x-ms-dos-executable || true
xdg-mime default wine-auto-run.desktop application/x-msdownload || true
update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true

echo ""
echo "ALL DONE! Wine is installed and .exe files will open with Wine."
read -p "Press Enter to exit..."
