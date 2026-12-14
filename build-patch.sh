#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

cd "$(dirname "$0")"

SOURCE="$PREFIX/lib/jvm/java-21-openjdk"
TARGET="$PWD/jdk-test"
GUARD="$PWD/libjni_guard.so"

echo "[1/5] Checking dependencies..."

for cmd in clang patchelf; do
    command -v "$cmd" >/dev/null || {
        echo "Missing dependency: $cmd"
        exit 1
    }
done

if [ ! -d "$SOURCE" ]; then
    echo "OpenJDK 21 installation not found."
    exit 1
fi

if [ -e "$TARGET" ]; then
    echo "jdk-test already exists."
    echo "Aborting to protect existing files."
    exit 1
fi

echo "[2/5] Creating isolated JDK copy..."
cp -a "$SOURCE" "$TARGET"

echo "[3/5] Compiling JNI compatibility library..."

clang -shared -fPIC \
    -I"$TARGET/include" \
    -I"$TARGET/include/linux" \
    jni_guard.c \
    -o "$GUARD"

echo "[4/5] Applying experimental patch..."

cp -a "$TARGET/lib/libjimage.so" \
    libjimage.so.original

patchelf --add-needed "$GUARD" \
    "$TARGET/lib/libjimage.so"

echo "[5/5] Verifying dependencies..."

patchelf --print-needed \
    "$TARGET/lib/libjimage.so"

echo
echo "Experimental patch applied."
echo "Original OpenJDK remains unchanged."
echo "Run functional tests before use."
