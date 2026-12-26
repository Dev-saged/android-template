package {{PACKAGE}}

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import kotlin.concurrent.thread

/** جسر التحديث: مجلد التنزيل، فحص الـAPK، إذن التثبيت، والتثبيت عبر مثبّت النظام. */
class UpdateChannel(private val activity: Activity, messenger: BinaryMessenger) {

    private val main = Handler(Looper.getMainLooper())

    init {
        channel = MethodChannel(messenger, NAME).apply { setMethodCallHandler(::handle) }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "dir" -> result.success(updatesDir().path)
            "canInstall" -> result.success(activity.packageManager.canRequestPackageInstalls())
            "openSettings" -> result.success(
                runCatching {
                    activity.startActivity(
                        Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${activity.packageName}")),
                    )
                }.isSuccess,
            )
            "verify" -> background(result) {
                verify(File(call.argument<String>("path").orEmpty()), call.argument<String>("sha256").orEmpty())
            }
            "install" -> background(result) {
                commit(File(call.argument<String>("path").orEmpty()))
                true
            }
            else -> result.notImplemented()
        }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any) {
        thread {
            val outcome = runCatching(work)
            main.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { result.error("update", it.message ?: it.javaClass.simpleName, null) },
                )
            }
        }
    }

    private fun updatesDir() = File(activity.filesDir, "updates").apply { mkdirs() }

    /** نفس الحزمة، أحدث من المثبّت، والبصمة مطابقة إن وُجدت، وإلا لا يُعرض للتثبيت. */
    @Suppress("DEPRECATION")
    private fun verify(file: File, sha256: String): Boolean {
        if (!owned(file)) return false
        val pm = activity.packageManager
        val info = pm.getPackageArchiveInfo(file.path, 0) ?: return false
        if (info.packageName != activity.packageName) return false
        if (code(info) <= code(pm.getPackageInfo(activity.packageName, 0))) return false
        return sha256.isEmpty() || digest(file).equals(sha256, ignoreCase = true)
    }

    private fun owned(file: File) = file.isFile && file.canonicalFile.parentFile == updatesDir().canonicalFile

    @Suppress("DEPRECATION")
    private fun code(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else info.versionCode.toLong()

    private fun digest(file: File): String {
        val md = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buf = ByteArray(64 * 1024)
            while (true) {
                val n = input.read(buf)
                if (n < 0) break
                md.update(buf, 0, n)
            }
        }
        return md.digest().joinToString("") { "%02x".format(java.util.Locale.ROOT, it) }
    }

    private fun commit(file: File) {
        require(owned(file)) { "missing file" }
        val installer = activity.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply {
            setAppPackageName(activity.packageName)
            if (Build.VERSION.SDK_INT >= 31) setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED)
        }
        val id = installer.createSession(params)
        try {
            installer.openSession(id).use { session ->
                file.inputStream().use { input ->
                    session.openWrite("update.apk", 0, file.length()).use { out ->
                        input.copyTo(out)
                        session.fsync(out)
                    }
                }
                val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                    if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
                val intent = Intent(activity, UpdateInstallReceiver::class.java).setPackage(activity.packageName)
                session.commit(PendingIntent.getBroadcast(activity, id, intent, flags).intentSender)
            }
        } catch (e: Exception) {
            runCatching { installer.abandonSession(id) }
            throw e
        }
    }

    companion object {
        private const val NAME = "app/update"
        private var channel: MethodChannel? = null

        fun ended(status: Int, message: String?) {
            channel?.invokeMethod(
                "ended",
                mapOf("aborted" to (status == PackageInstaller.STATUS_FAILURE_ABORTED), "message" to "$status ${message.orEmpty()}".trim()),
            )
        }
    }
}

/** نتيجة مثبّت النظام: يفتح شاشة التأكيد أو يبلّغ بالفشل. */
class UpdateInstallReceiver : BroadcastReceiver() {
    @Suppress("DEPRECATION")
    override fun onReceive(context: Context, intent: Intent) {
        when (val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm = if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                } else {
                    intent.getParcelableExtra(Intent.EXTRA_INTENT)
                } ?: return
                runCatching { context.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)) }
                    .onFailure { UpdateChannel.ended(status, it.message) }
            }
            PackageInstaller.STATUS_SUCCESS -> Unit
            else -> UpdateChannel.ended(status, intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE))
        }
    }
}
