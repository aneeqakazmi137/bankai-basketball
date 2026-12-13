# Flutter engine and plugins are reached from native code, so keep their names.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Drift and sqlite3 use no reflection, but keep JNI entry points.
-keepclasseswithmembernames class * {
    native <methods>;
}
