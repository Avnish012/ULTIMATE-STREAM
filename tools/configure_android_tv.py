#!/usr/bin/env python3
"""Apply Android TV / Google TV launcher metadata to Flutter's generated project."""
from pathlib import Path
import xml.etree.ElementTree as ET

ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)
ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
BANNER = ROOT / "android/app/src/main/res/drawable/tv_banner.xml"


def android_attr(name: str) -> str:
    return f"{{{ANDROID_NS}}}{name}"


def add_optional_feature(root: ET.Element, feature_name: str) -> None:
    for element in root.findall("uses-feature"):
        if element.get(android_attr("name")) == feature_name:
            element.set(android_attr("required"), "false")
            return
    ET.SubElement(root, "uses-feature", {
        android_attr("name"): feature_name,
        android_attr("required"): "false",
    })


def main() -> None:
    if not MANIFEST.is_file():
        raise SystemExit(f"Flutter Android manifest not found: {MANIFEST}")

    tree = ET.parse(MANIFEST)
    root = tree.getroot()
    application = root.find("application")
    if application is None:
        raise SystemExit("Generated Android manifest has no application element.")

    application.set(android_attr("label"), "Ultimate Stream")
    application.set(android_attr("banner"), "@drawable/tv_banner")
    add_optional_feature(root, "android.software.leanback")
    add_optional_feature(root, "android.hardware.touchscreen")

    launcher_found = False
    for activity in application.findall("activity"):
        for intent_filter in activity.findall("intent-filter"):
            actions = {
                item.get(android_attr("name"))
                for item in intent_filter.findall("action")
            }
            if "android.intent.action.MAIN" not in actions:
                continue
            launcher_found = True
            categories = {
                item.get(android_attr("name"))
                for item in intent_filter.findall("category")
            }
            if "android.intent.category.LEANBACK_LAUNCHER" not in categories:
                ET.SubElement(intent_filter, "category", {
                    android_attr("name"): "android.intent.category.LEANBACK_LAUNCHER"
                })

    if not launcher_found:
        raise SystemExit("No MAIN launcher activity found in generated Android manifest.")

    BANNER.parent.mkdir(parents=True, exist_ok=True)
    BANNER.write_text("""<?xml version="1.0" encoding="utf-8"?>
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

    ET.indent(tree, space="    ")
    tree.write(MANIFEST, encoding="utf-8", xml_declaration=True)
    print("Android TV / Google TV launcher metadata configured.")


if __name__ == "__main__":
    main()
