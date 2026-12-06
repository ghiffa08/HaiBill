# ONNX Runtime JNI & Flutter plugin bridge:
# Native libonnxruntime looks up Java classes by name via JNI; R8 must not rename/strip them.
-keep class ai.onnxruntime.** { *; }
-keepclassmembers class ai.onnxruntime.** { *; }
-keep class com.masicai.flutteronnxruntime.** { *; }
-dontwarn ai.onnxruntime.**

# Tink / AndroidX Security Crypto (flutter_secure_storage & cryptography_flutter):
-keep class com.google.crypto.tink.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class dev.dint.cryptography_flutter.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn org.conscrypt.**
-dontwarn org.joda.time.**

# CameraX & Guava (camera_android_camerax):
-dontwarn com.google.j2objc.annotations.**
-dontwarn org.checkerframework.**
