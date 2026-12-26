#!/usr/bin/env python3
# flutter-bootstrap-managed
"""يولّد مجلدي android وios إن لم يوجدا ثم يعدّل إعدادات أندرويد (idempotent):
minSdk 26، توقيع الإصدار من متغيرات البيئة، صلاحيات الإنترنت والتثبيت، اسم التطبيق، وجسر التحديث من native/android.
الاستخدام: python3 tools/bootstrap.py [اسم_المشروع]   (يشتق applicationId = dev.saged.<اسم>.app)"""
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MARK = "// bootstrap-patched"


def snake(name):
    s = re.sub(r"[^a-z0-9]", "", name.lower())
    if not s:
        s = "app"
    return ("a" + s) if s[0].isdigit() else s


def generate(name):
    if os.path.isdir(os.path.join(ROOT, "android")):
        return
    org = f"dev.saged.{snake(name)}"
    subprocess.run(
        ["flutter", "create", "--org", org, "--project-name", "app", "--platforms", "android,ios", "."],
        cwd=ROOT, check=True)
    junk = os.path.join(ROOT, "test", "widget_test.dart")
    if os.path.exists(junk):
        os.remove(junk)


def patch_gradle():
    path = os.path.join(ROOT, "android", "app", "build.gradle.kts")
    text = open(path, encoding="utf-8").read()
    if MARK in text:
        return
    text = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 26", text)
    signing = f'''    {MARK}
    signingConfigs {{
        create("release") {{
            val store = System.getenv("SIGNING_STORE_FILE")
            if (store != null && file(store).exists()) {{
                storeFile = file(store)
                storePassword = System.getenv("SIGNING_STORE_PASSWORD")
                keyAlias = System.getenv("SIGNING_KEY_ALIAS")
                keyPassword = System.getenv("SIGNING_KEY_PASSWORD")
            }}
        }}
    }}

'''
    text = text.replace("    buildTypes {", signing + "    buildTypes {", 1)
    text = re.sub(
        r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
        'signingConfig = if (System.getenv("SIGNING_STORE_FILE") != null) signingConfigs.getByName("release") else signingConfigs.getByName("debug")',
        text)
    open(path, "w", encoding="utf-8").write(text)


def patch_manifest(label):
    path = os.path.join(ROOT, "android", "app", "src", "main", "AndroidManifest.xml")
    text = open(path, encoding="utf-8").read()
    for perm in ("INTERNET", "REQUEST_INSTALL_PACKAGES", "UPDATE_PACKAGES_WITHOUT_USER_ACTION"):
        if f'android.permission.{perm}"' not in text:
            text = text.replace("<application", f'<uses-permission android:name="android.permission.{perm}"/>\n    <application', 1)
    if ".UpdateInstallReceiver" not in text:
        text = text.replace("</application>", '    <receiver android:name=".UpdateInstallReceiver" android:exported="false"/>\n    </application>', 1)
    text = re.sub(r'android:label="[^"]*"', f'android:label="{label}"', text, count=1)
    open(path, "w", encoding="utf-8").write(text)


def patch_native():
    base = os.path.join(ROOT, "android", "app", "src", "main", "kotlin")
    path = next((os.path.join(d, "MainActivity.kt") for d, _, f in os.walk(base) if "MainActivity.kt" in f), None)
    if path is None:
        sys.exit("bootstrap: MainActivity.kt غير موجود")
    text = open(path, encoding="utf-8").read()
    package = re.search(r"^package\s+(\S+)", text, re.M).group(1)
    names = ["UpdateChannel.kt"]
    if "UpdateChannel(" not in text:
        if re.search(r"class MainActivity\s*:\s*FlutterActivity\(\)\s*(\{\s*\})?\s*$", text):
            names.append("MainActivity.kt")
        else:
            print("::warning::MainActivity معدّل: أضف UpdateChannel(this, flutterEngine.dartExecutor.binaryMessenger) في configureFlutterEngine")
    for name in names:
        source = open(os.path.join(ROOT, "native", "android", name), encoding="utf-8").read()
        open(os.path.join(os.path.dirname(path), name), "w", encoding="utf-8").write(source.replace("{{PACKAGE}}", package))


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else os.path.basename(ROOT)
    generate(name)
    patch_gradle()
    brand = os.path.join(ROOT, "lib", "config", "brand_config.dart")
    label = name
    m = re.search(r"appName\s*=\s*'([^']*)'", open(brand, encoding="utf-8").read())
    if m and "{{" not in m.group(1):
        label = m.group(1)
    patch_manifest(label)
    patch_native()
    print(f"bootstrap ok: {name}")


if __name__ == "__main__":
    main()
