package lk.salora.pos

import android.os.Build
import java.io.File

// Simple, package-free root / emulator check (owner decision 2026-12-09).
// It only feeds a one-time WARNING; the app never blocks. It catches common
// roots (su binary, test-keys builds) but not hidden ones (Magisk DenyList),
// which is fine for a warning.
object DeviceIntegrity {
    private val suPaths = listOf(
        "/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su",
        "/system/sd/xbin/su", "/system/bin/failsafe/su", "/data/local/su",
        "/data/local/bin/su", "/data/local/xbin/su", "/system/app/Superuser.apk",
        "/data/adb/magisk", "/sbin/.magisk",
    )

    fun isRooted(): Boolean =
        Build.TAGS?.contains("test-keys") == true ||
            suPaths.any { runCatching { File(it).exists() }.getOrDefault(false) }

    fun isEmulator(): Boolean {
        val fp = Build.FINGERPRINT.orEmpty()
        val hw = Build.HARDWARE.orEmpty()
        val product = Build.PRODUCT.orEmpty()
        return fp.startsWith("generic") || fp.contains("emulator") ||
            hw == "goldfish" || hw == "ranchu" ||
            product.contains("sdk") || product.contains("emulator") ||
            Build.MODEL.orEmpty().contains("Android SDK built for")
    }
}
