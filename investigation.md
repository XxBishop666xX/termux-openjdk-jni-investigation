# Technical Investigation

## 1. Initial Failure

OpenJDK and Kotlin installed successfully.
However, javac and kotlinc aborted with:

Native registration unable to find class
'com/android/internal/protolog/ProtoLogNative';
aborting...

The failure was reproduced independently of Kotlin.

## 2. Native Dependency Analysis

ELF DT_NEEDED inspection confirmed:

libjimage.so
  -> libjvm.so
  -> libandroid-shmem.so
  -> libandroid.so
  -> libandroid_runtime.so

## 3. JNI Symbol Inspection

Android's libandroid_runtime.so exports:

JNI_OnLoad (GLOBAL, FUNC, DEFAULT)

No JNI_OnLoad symbol was found in libjimage.so.

However, OpenJDK native library tracing reported:

Loaded library libjimage.so
Found JNI_OnLoad in library
Native registration unable to find class
'com/android/internal/protolog/ProtoLogNative'

## 4. Symbol Ownership Verification

Python ctypes and dladdr() returned:

Symbol: b'JNI_OnLoad'
Owner: b'/system/lib64/libandroid_runtime.so'

This demonstrated that JNI_OnLoad lookup through
libjimage.so can resolve Android's implementation.

## 5. Controlled Experiment

An isolated copy of OpenJDK was created.

The original crash was reproduced in that copy
before applying any modifications.

A small C compatibility library was compiled
and added as a dependency of libjimage.so.

## 6. Results

After applying the experimental patch:

Java compilation: PASS
Java execution: PASS
Kotlin startup: PASS
Kotlin compilation: PASS
Kotlin execution: PASS

## 7. Conclusion

The evidence strongly supports unintended JNI
symbol resolution through transitive native
dependencies as the crash mechanism.

Symbol ownership was verified using Python,
not directly inside the JVM.

The successful controlled patch experiment
provides additional causal evidence.

Further upstream investigation is recommended.
