# Experimental Test Results

## Original OpenJDK

Command:
    python verify-symbol.py

Observed output:
    Symbol: b'JNI_OnLoad'
    Owner: b'/system/lib64/libandroid_runtime.so'

Result: Unintended JNI symbol resolution confirmed
in the Python diagnostic environment.

## Patched OpenJDK

Command:
    python verify-symbol.py "$PWD/jdk-test/lib"

Observed output:
    Symbol: b'JNI_OnLoad'
    Owner: b'/data/data/com.termux/files/home/openjdk-jni-investigation/libjni_guard.so'

Result: Symbol redirection verified.

## Functional Validation

| Test | Result |
|---|---|
| Original crash reproduction | PASS |
| Original symbol identification | PASS |
| Compatibility library compilation | PASS |
| ELF dependency modification | PASS |
| Patched symbol identification | PASS |
| Java compilation | PASS |
| Java execution | PASS |
| Kotlin compiler startup | PASS |
| Kotlin compilation | PASS |
| Kotlin JAR execution | PASS |

## Final Kotlin Output

    KOTLIN OK
    ELF-001 has been tamed!

## Conclusion

The controlled experiment strongly supports the
hypothesis that unintended JNI symbol resolution
caused the original compiler crash.

The compatibility library successfully redirected
symbol resolution and restored tested functionality.

Symbol ownership was verified through Python ctypes,
rather than directly inside the JVM.

Results are limited to the documented environment.
Broader compatibility remains unverified.

## Independent Clean Build Validation

A separate working directory was created:

    ~/openjdk-clean-validation

Only the source and testing scripts were copied.

The following command was executed:

    bash build-patch.sh && bash test-patch.sh

Observed results:

    Experimental patch applied.
    Original OpenJDK remains unchanged.
    Run functional tests before use.
    === JNI Symbol Verification ===
    Symbol: b'JNI_OnLoad'
    Owner: b'/data/data/com.termux/files/home/openjdk-clean-validation/libjni_guard.so'
    === Java Compilation ===
    === Java Execution ===
    JVM OK
    === Kotlin Compilation ===
    === Kotlin Execution ===
    KOTLIN OK
    ELF-001 has been tamed!
    ALL FUNCTIONAL TESTS PASSED

End-to-end reproducibility: PASS

The experimental workaround was successfully
recreated from an unmodified OpenJDK installation
on the documented test device.
