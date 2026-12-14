# Termux OpenJDK JNI Investigation

## Overview

Investigation of a reproducible OpenJDK and Kotlin
compiler crash on Android 17 (API 37) using Termux.

## Original Error

Native registration unable to find class
'com/android/internal/protolog/ProtoLogNative';
aborting...

## Findings

OpenJDK loads libjimage.so, which has the following
transitive native dependency chain:

libjimage.so
  -> libjvm.so
  -> libandroid-shmem.so
  -> libandroid.so
  -> libandroid_runtime.so

Although libjimage.so does not export JNI_OnLoad,
OpenJDK reports finding this symbol when loading it.

Using Python ctypes and dladdr(), symbol resolution
through libjimage.so was experimentally shown to
resolve JNI_OnLoad from:

/system/lib64/libandroid_runtime.so

This strongly supports an unintended JNI symbol
resolution as the cause of the native registration
failure.

## Experimental Workaround

A small C compatibility library was developed to
provide a JNI_OnLoad implementation returning
JNI_VERSION_1_8.

Using patchelf, the compatibility library was added
as the first dependency of libjimage.so within an
isolated copy of OpenJDK.

The original OpenJDK installation and Android
system libraries were not modified.

## Validation

- Java compilation: PASS
- Java execution: PASS
- Kotlin compiler startup: PASS
- Kotlin compilation: PASS
- Kotlin JAR execution: PASS

Final Kotlin test output:

    KOTLIN OK
    ELF-001 has been tamed!

## Limitations

This is an experimental workaround, not an official
upstream fix.

Broader compatibility, long-term stability and
affected Android versions require further testing.

## Project Origin

This issue was discovered during development of
Creature Breeders, an Android virtual creature game.

ELF-001 became the project's first internal test
creature, inspired by this investigation.

## Reproducing the Workaround

### Requirements

- Termux
- OpenJDK 21
- Kotlin
- Clang
- Patchelf
- Python
- Approximately 300 MB of available storage

Install the required packages:

    pkg install openjdk-21 kotlin clang patchelf python

From the repository directory, execute:

    bash build-patch.sh
    bash test-patch.sh

Expected final output:

    JVM OK
    KOTLIN OK
    ELF-001 has been tamed!
    ALL FUNCTIONAL TESTS PASSED

## Using the Patched Environment

From the repository directory:

    export JAVA_HOME="$PWD/jdk-test"
    export JAVACMD="$JAVA_HOME/bin/java"
    export PATH="$JAVA_HOME/bin:$PATH"

These environment changes apply to the current
shell session.

## Reproducibility

The automated build and functional test scripts
were successfully validated in a separate clean
working directory on the original test device.

## Related Upstream Reports

This investigation independently reproduced a
previously reported Android 17 compatibility issue.

Related reports and alternative workaround:

- https://github.com/termux-play-store/termux-issues/issues/1662
- https://github.com/termux/termux-packages/issues/32788
- https://github.com/black1771/Java21-Android17-Termux-Fix

Our investigation explores an alternative approach
based on JNI symbol resolution.

## Safety and Limitations

The workaround modifies only a separate JDK copy.

The compatibility library is referenced using an
absolute path. Moving the patched installation
requires rebuilding it.

This workaround is experimental and may interfere
with native library initialization in untested
scenarios.

It is not intended to replace an official fix.
