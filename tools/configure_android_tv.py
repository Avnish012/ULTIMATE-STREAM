#!/usr/bin/env python3
"""Configure separate Mobile and Android TV Flutter product flavors."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ANDROID = ROOT / "android"
APP_GRADLE_KTS = ANDROID / "app/build.gradle.kts"
APP_GRADLE_GROOVY = ANDROID / "app/build.gradle"
MAIN_MANIFEST = ANDROID / "app/src/main/AndroidManifest.xml"
TV_MANIFEST = ANDROID / "app/src/tv/AndroidManifest.xml"
TV_BANNER = ANDROID / "app/src/tv/res/drawable/tv_banner.xml"
ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)


def a(name: str) -> str:
    return f"{{{ANDROID_NS}}}{name}"


def configure_gradle(path: Path, kotlin: bool) -> None:
    content = path.read_text(encoding="utf-8")
    if kotlin:
        flavor_marker = 'create("mobile")'
        flavor_block = """
    flavorDimensions += "distribution"
    productFlavors {
        create("mobile") {
            dimension = "distribution"
            resValue("string", "app_name", "Ultimate Stream Mobile")
        }
        create("tv") {
            dimension = "distribution"
            applicationIdSuffix = ".tv"
            resValue("string", "app_name", "Ultimate Stream TV")
        }
    }
"""
        build_features = """    buildFeatures {
        resValues = true
    }
"""
    else:
        flavor_marker = "mobile {"
        flavor_block = """
    flavorDimensions "distribution"
    productFlavors {
        mobile {
            dimension "distribution"
            resValue "string", "app_name", "Ultimate Stream Mobile"
        }
        tv {
            dimension "distribution"
            applicationIdSuffix ".tv"
            resValue "string", "app_name", "Ultimate Stream TV"
        }
    }
"""
        build_features = """    buildFeatures {
        resValues true
    }
"""

    if flavor_marker not in content:
        anchor = re.search(r"(?m)^\s*defaultConfig\s*\{", content)
        if not anchor:
            raise SystemExit(f"Could not find defaultConfig in {path}")
        content = content[:anchor.start()] + flavor_block + content[anchor.start():]

    # ProductFlavor.resValue requires the Android Gradle Plugin resValues feature.
    if re.search(r"(?m)^\s*buildFeatures\s*\{", content):
        if kotlin:
            if not re.search(r"(?m)^\s*resValues\s*=\s*true\b", content):
                content = re.sub(
                    r"(?m)^(\s*buildFeatures\s*\{)",
                    r"\1\n        resValues = true",
                    content,
                    count=1,
                )
        elif not re.search(r"(?m)^\s*resValues\s+true\b", content):
            content = re.sub(
                r"(?m)^(\s*buildFeatures\s*\{)",
                r"\1\n        resValues true",
                content,
                count=1,
            )
    else:
        anchor = re.search(r"(?m)^\s*android\s*\{", content)
        if not anchor:
            raise SystemExit(f"Could not find android block in {path}")
        content = content[:anchor.end()] + "\n" + build_features + content[anchor.end():]

    path.write_text(content, encoding="utf-8")
    print(f"Configured Mobile/TV flavors and resValues in {path.name}.")



def configure_compile_sdk(path: Path, kotlin: bool) -> None:
    """Keep Android compile SDK aligned with the newest required plugin APIs."""
    content = path.read_text(encoding="utf-8")
    if kotlin:
        pattern = r"(?m)^(\\s*)compileSdk\\s*=\\s*[^\\n]+$"
        replacement = r"\\g<1>compileSdk = 36"
        if re.search(pattern, content):
            content = re.sub(pattern, replacement, content, count=1)
        else:
            anchor = re.search(r"(?m)^\\s*android\\s*\\{", content)
            if not anchor:
                raise SystemExit(f"Could not find android block in {path}")
            content = content[:anchor.end()] + "\\n    compileSdk = 36" + content[anchor.end():]
    else:
        pattern = r"(?m)^(\\s*)compileSdkVersion\\s+[^\\n]+$"
        replacement = r"\\g<1>compileSdkVersion 36"
        if re.search(pattern, content):
            content = re.sub(pattern, replacement, content, count=1)
        else:
            anchor = re.search(r"(?m)^\\s*android\\s*\\{", content)
            if not anchor:
                raise SystemExit(f"Could not find android block in {path}")
            content = content[:anchor.end()] + "\\n    compileSdkVersion 36" + content[anchor.end():]
    path.write_text(content, encoding="utf-8")
    print(f"Configured Android compile SDK 36 in {path.name}.")


def configure_signing(path: Path, kotlin: bool) -> None:
    content = path.read_text(encoding="utf-8")
    if "ANDROID_KEYSTORE_PATH" in content:
        return
    if kotlin:
        block = """
// Release signing is enabled only in CI when the private keystore is present.
if (System.getenv("ANDROID_KEYSTORE_PATH") != null) {
    android {
        signingConfigs {
            create("release") {
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
                storeFile = file(System.getenv("ANDROID_KEYSTORE_PATH")!!)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
            }
        }
        buildTypes {
            getByName("release") {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}
"""
    else:
        block = """
// Release signing is enabled only in CI when the private keystore is present.
if (System.getenv('ANDROID_KEYSTORE_PATH') != null) {
    android {
        signingConfigs {
            release {
                keyAlias System.getenv('ANDROID_KEY_ALIAS')
                keyPassword System.getenv('ANDROID_KEY_PASSWORD')
                storeFile file(System.getenv('ANDROID_KEYSTORE_PATH'))
                storePassword System.getenv('ANDROID_KEYSTORE_PASSWORD')
            }
        }
        buildTypes {
            release {
                signingConfig signingConfigs.release
            }
        }
    }
}
"""
    path.write_text(content.rstrip() + "\n\n" + block, encoding="utf-8")
    print(f"Configured conditional release signing in {path.name}.")


def main() -> None:
    gradle = APP_GRADLE_KTS if APP_GRADLE_KTS.is_file() else APP_GRADLE_GROOVY
    if not gradle.is_file() or not MAIN_MANIFEST.is_file():
        raise SystemExit("Generated Flutter Android Gradle or manifest files are missing.")
    configure_compile_sdk(gradle, gradle == APP_GRADLE_KTS)
    configure_gradle(gradle, gradle == APP_GRADLE_KTS)
    configure_signing(gradle, gradle == APP_GRADLE_KTS)

    tree = ET.parse(MAIN_MANIFEST)
    root = tree.getroot()
    internet_permission = next(
        (permission for permission in root.findall("uses-permission")
         if permission.get(a("name")) == "android.permission.INTERNET"),
        None,
    )
    if internet_permission is None:
        internet_permission = ET.Element("uses-permission")
        internet_permission.set(a("name"), "android.permission.INTERNET")
        root.insert(0, internet_permission)

    application = root.find("application")
    if application is None:
        raise SystemExit("Android manifest has no application element.")
    application.set(a("label"), "@string/app_name")
    application.attrib.pop(a("banner"), None)
    for feature in list(root.findall("uses-feature")):
        if feature.get(a("name")) == "android.software.leanback":
            root.remove(feature)
    ET.indent(tree, space="    ")
    tree.write(MAIN_MANIFEST, encoding="utf-8", xml_declaration=True)

    TV_MANIFEST.parent.mkdir(parents=True, exist_ok=True)
    TV_MANIFEST.write_text("""<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-feature android:name="android.software.leanback" android:required="false" />
    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />
    <application android:label="@string/app_name" android:banner="@drawable/tv_banner">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LEANBACK_LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
""", encoding="utf-8")

    TV_BANNER.parent.mkdir(parents=True, exist_ok=True)
    TV_BANNER.write_text("""<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="320dp"
    android:height="180dp"
    android:viewportWidth="320"
    android:viewportHeight="180">
    <path android:fillColor="#080808" android:pathData="M0,0h320v180h-320z" />
    <path android:fillColor="#E50914" android:pathData="M52,49h216a12,12 0,0 1,12 12v58a12,12 0,0 1,-12 12h-216a12,12 0,0 1,-12 -12v-58a12,12 0,0 1,12 -12z" />
    <path android:fillColor="#FFFFFF" android:pathData="M139,76l50,14 -50,14z" />
</vector>
""", encoding="utf-8")
    print("Separate Mobile and TV Android variants configured.")


if __name__ == "__main__":
    main()