#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail
cd "$(dirname "$0")"

export JAVA_HOME="$PWD/jdk-test"
export JAVACMD="$JAVA_HOME/bin/java"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

echo "=== JNI Symbol Verification ==="
python verify-symbol.py "$JAVA_HOME/lib"

echo "=== Java Compilation ==="

cat > "$WORK/Test.java" <<'JAVA'
class Test {
    public static void main(String[] args) {
        System.out.println("JVM OK");
    }
}
JAVA

"$JAVA_HOME/bin/javac" "$WORK/Test.java"

echo "=== Java Execution ==="
"$JAVA_HOME/bin/java" -cp "$WORK" Test

echo "=== Kotlin Compilation ==="
kotlinc Test.kt -include-runtime -d "$WORK/Test.jar"

echo "=== Kotlin Execution ==="
"$JAVA_HOME/bin/java" -jar "$WORK/Test.jar"

echo "ALL FUNCTIONAL TESTS PASSED"
