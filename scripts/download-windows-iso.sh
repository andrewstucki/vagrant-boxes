#!/usr/bin/env bash
# download-windows-iso.sh — Download and build a Windows 11 ARM ISO from Microsoft via UUP dump.
#
# Usage: download-windows-iso.sh <output-dir> [lang] [edition]
#
# Requires: curl, jq, aria2c, cabextract, wimlib-imagex, mkisofs, chntpw, git
#
# Queries the UUP dump API for the latest stable Windows 11 ARM64 build, downloads
# the update components from Microsoft's CDN, and assembles a bootable ISO.
#
# No-ops if an ISO already exists in <output-dir>. Set FORCE_DOWNLOAD=1 to re-download.

set -euo pipefail

OUTPUT_DIR="${1:?Usage: download-windows-iso.sh <output-dir> [lang] [edition]}"
LANG_CODE="${2:-en-us}"
EDITION="${3:-professional}"

# Skip if an ISO already exists unless FORCE_DOWNLOAD=1.
if [ "${FORCE_DOWNLOAD:-}" != "1" ]; then
  EXISTING=$(find "$OUTPUT_DIR" -maxdepth 1 -iname "*.iso" 2>/dev/null | grep -iv "ubuntu" | head -1)
  if [ -n "$EXISTING" ]; then
    echo "Windows ISO already exists: $EXISTING"
    echo "Set FORCE_DOWNLOAD=1 to re-download."
    exit 0
  fi
fi

UUP_API="https://api.uupdump.net"
UUP_CONVERTER_REPO="https://git.uupdump.net/uup-dump/converter.git"

# Check dependencies.
for cmd in curl jq aria2c cabextract wimlib-imagex mkisofs chntpw git; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "ERROR: Required command '$cmd' not found." >&2
    echo "Install dependencies with:" >&2
    echo "  brew tap minacle/chntpw" >&2
    echo "  brew install aria2 cabextract wimlib cdrtools minacle/chntpw/chntpw jq" >&2
    exit 1
  fi
done

mkdir -p "$OUTPUT_DIR"

# Query the UUP dump API for the latest stable ARM64 build.
echo "Querying UUP dump API for latest Windows 11 ARM64 build..."
BUILD_JSON=$(curl -sfS "${UUP_API}/listid.php?search=windows+11+arm64&sortByDate=1")

# Find the first non-Insider ARM64 build.
BUILD_INFO=$(echo "$BUILD_JSON" \
  | jq -r '.response.builds | to_entries | map(.value) | map(select(.arch == "arm64" and (.title | test("Insider Preview") | not))) | first')

if [ "$BUILD_INFO" = "null" ] || [ -z "$BUILD_INFO" ]; then
  echo "ERROR: No stable ARM64 build found." >&2
  exit 1
fi

UUID=$(echo "$BUILD_INFO" | jq -r '.uuid')
TITLE=$(echo "$BUILD_INFO" | jq -r '.title')
echo "Found: $TITLE"
echo "UUID:  $UUID"
echo ""

# Get download URLs from the JSON API.
echo "Fetching file list..."
FILES_JSON=$(curl -sfS "${UUP_API}/get.php?id=${UUID}&lang=${LANG_CODE}&edition=${EDITION}")

API_ERROR=$(echo "$FILES_JSON" | jq -r '.response.error // empty')
if [ -n "$API_ERROR" ]; then
  echo "ERROR from UUP dump API: $API_ERROR" >&2
  exit 1
fi

# Generate aria2 input file.
WORK_DIR=$(mktemp -d "${OUTPUT_DIR}/uup-build.XXXXXX")
UUP_DIR="$WORK_DIR/UUPs"
mkdir -p "$UUP_DIR"
ARIA2_INPUT="$WORK_DIR/aria2_input.txt"

# Write one aria2 entry per file: URL, out=filename, optional checksum, blank line.
echo "$FILES_JSON" | jq -r '
  .response.files | to_entries[] | select(.value.url != "") |
  [ .value.url, "  out=\(.key)" ] +
  (if .value.sha1 != "" then ["  checksum=sha-1=\(.value.sha1)"] else [] end) +
  [""] | .[]
' > "$ARIA2_INPUT"
FILE_COUNT=$(echo "$FILES_JSON" | jq '.response.files | length')

echo "Downloading $FILE_COUNT files from Microsoft CDN..."
aria2c --no-conf --log-level=warn --console-log-level=notice \
  -x16 -s16 -j5 -c -R \
  -d "$UUP_DIR" -i "$ARIA2_INPUT"
echo ""

# Clone converter and build ISO.
CONVERTER_DIR="$WORK_DIR/converter"
if [ ! -d "$CONVERTER_DIR" ]; then
  echo "Cloning UUP dump converter..."
  git clone --depth 1 "$UUP_CONVERTER_REPO" "$CONVERTER_DIR"
fi

echo "Building ISO (this takes a few minutes)..."
chmod +x "$CONVERTER_DIR/convert.sh"
cd "$WORK_DIR"
"$CONVERTER_DIR/convert.sh" wim "$UUP_DIR" 0

# Move the resulting ISO to the output directory.
ISO=$(find "$WORK_DIR" -maxdepth 1 -iname "*.iso" | head -1)
if [ -z "$ISO" ]; then
  echo "ERROR: ISO conversion failed — no .iso file produced." >&2
  echo "Build directory preserved at: $WORK_DIR" >&2
  exit 1
fi

mv "$ISO" "$OUTPUT_DIR/"
ISO_NAME=$(basename "$ISO")
echo ""
echo "ISO ready: $OUTPUT_DIR/$ISO_NAME"

# Clean up the build directory.
rm -rf "$WORK_DIR"
