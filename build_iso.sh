#!/bin/bash
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
STAGING=$(mktemp -d)

cp "$DIR/GodBits.HC" "$STAGING/GODBITS.HC"

hdiutil makehybrid -iso -joliet -o "$DIR/GodBits.iso" "$STAGING"

rm -rf "$STAGING"
echo "Created $DIR/GodBits.iso"
echo ""
echo "Next steps:"
echo "  1. Shut down TempleOS VM"
echo "  2. In UTM: add a CD/DVD drive, select GodBits.iso"
echo "  3. Boot TempleOS"
echo '  4. In TempleOS type: Copy("D:/GODBITS.HC","~/GodBits.HC");'
echo '  5. Then type:        #include "~/GodBits.HC"'
echo "  6. On Mac run:       nc localhost 7777 | hexdump -C"
