# R8 rules for the release build (minify + shrink resources).
# Flutter adds its own engine rules, and each plugin AAR ships consumer rules.
# These are extra safety nets for the plugins we use; every one of them was
# tested in the minified release APK (see docs/SECURITY.md).

# Flutter embedding + plugin registrant (reflection from the engine).
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-dontwarn io.flutter.embedding.**

# Our activity (FlutterFragmentActivity for local_auth).
-keep class lk.salora.pos.MainActivity { *; }

# local_auth -> androidx.biometric / fragment.
-keep class androidx.biometric.** { *; }
-keep class androidx.fragment.app.** { *; }

# flutter_secure_storage -> EncryptedSharedPreferences / Tink (Keystore).
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class androidx.security.crypto.** { *; }
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn com.google.api.client.**
-dontwarn org.joda.time.**

# drift -> sqlite3 native library loaded through JNI.
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }
-keepclasseswithmembernames class * { native <methods>; }

# image_picker, url_launcher, share_plus, path_provider, connectivity_plus.
-keep class io.flutter.plugins.imagepicker.** { *; }
-keep class io.flutter.plugins.urllauncher.** { *; }
-keep class dev.fluttercommunity.plus.share.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class dev.fluttercommunity.plus.connectivity.** { *; }
-keep class androidx.core.content.FileProvider { *; }

# Play Core (deferred components) is referenced by the engine but not used.
-dontwarn com.google.android.play.core.**

# Keep line numbers for readable crash reports; hide source file names.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
