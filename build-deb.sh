#!/bin/bash
# Build script for Node.js iOS .deb package
#
# Usage:
#   ./build-deb.sh                    # Uses node from ../ClaudeCode-iOS/node
#   NODE_BINARY=/path/to/node ./build-deb.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR"
BUILD_DIR="$SCRIPT_DIR/build"
OUTPUT_DIR="$SCRIPT_DIR/dist"

echo "========================================"
echo "  Building Node.js iOS Package"
echo "========================================"
echo ""

# Find Node.js binary
NODE_BINARY="${NODE_BINARY:-}"

if [ -z "$NODE_BINARY" ]; then
    # Check common locations
    if [ -f "$SCRIPT_DIR/../ClaudeCode-iOS/node" ]; then
        NODE_BINARY="$SCRIPT_DIR/../ClaudeCode-iOS/node"
    elif [ -f "$SCRIPT_DIR/../nodejs-mobile/out/Release/node" ]; then
        NODE_BINARY="$SCRIPT_DIR/../nodejs-mobile/out/Release/node"
    elif [ -f "$SCRIPT_DIR/node" ]; then
        NODE_BINARY="$SCRIPT_DIR/node"
    fi
fi

if [ -z "$NODE_BINARY" ] || [ ! -f "$NODE_BINARY" ]; then
    echo "Error: Node.js binary not found!"
    echo ""
    echo "Options:"
    echo "  1. Set NODE_BINARY=/path/to/node"
    echo "  2. Copy the binary to: $SCRIPT_DIR/node"
    echo "  3. Copy from ClaudeCode-iOS: cp ../ClaudeCode-iOS/node ."
    echo ""
    exit 1
fi

echo "Using Node.js binary: $NODE_BINARY"

# Create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$OUTPUT_DIR"

# Copy package structure
cp -r "$PACKAGE_DIR/DEBIAN" "$BUILD_DIR/"
cp -r "$PACKAGE_DIR/var" "$BUILD_DIR/"

# Copy Node.js binary
echo "Copying Node.js binary..."
cp "$NODE_BINARY" "$BUILD_DIR/var/jb/usr/local/lib/nodejs/node"

# Set permissions
echo "Setting permissions..."
chmod 755 "$BUILD_DIR/DEBIAN/postinst"
chmod 755 "$BUILD_DIR/var/jb/usr/local/bin/node"
chmod 755 "$BUILD_DIR/var/jb/usr/local/lib/nodejs/node"

# Calculate installed size
INSTALLED_SIZE=$(du -sk "$BUILD_DIR" | cut -f1)
echo "Installed-Size: $INSTALLED_SIZE" >> "$BUILD_DIR/DEBIAN/control"

# Build package
if command -v dpkg-deb &>/dev/null; then
    echo "Building .deb package..."
    dpkg-deb --build "$BUILD_DIR" "$OUTPUT_DIR/nodejs_18.20.4-1_iphoneos-arm64.deb"

    echo ""
    echo "========================================"
    echo "  Package built successfully!"
    echo "========================================"
    echo ""
    echo "Output: $OUTPUT_DIR/nodejs_18.20.4-1_iphoneos-arm64.deb"
    echo ""
    echo "To install on device:"
    echo "  1. Copy .deb to iPhone"
    echo "  2. Run: dpkg -i nodejs_18.20.4-1_iphoneos-arm64.deb"
    echo "  3. Run: node --version"
else
    echo "dpkg-deb not found, creating tar.gz archive instead..."
    cd "$BUILD_DIR"
    tar -czvf "$OUTPUT_DIR/nodejs_18.20.4-1_iphoneos-arm64.tar.gz" var DEBIAN

    echo ""
    echo "========================================"
    echo "  Archive built successfully!"
    echo "========================================"
    echo ""
    echo "Output: $OUTPUT_DIR/nodejs_18.20.4-1_iphoneos-arm64.tar.gz"
fi
echo ""
