from pathlib import Path
import xml.etree.ElementTree as ET

manifest_path = Path("android/app/src/main/AndroidManifest.xml")
ET.register_namespace("android", "http://schemas.android.com/apk/res/android")
tree = ET.parse(manifest_path)
root = tree.getroot()
android = "{http://schemas.android.com/apk/res/android}"

application = root.find("application")
if application is None:
    raise SystemExit("AndroidManifest.xml has no application element")

application.set(android + "label", "Puzzle")
application.set(android + "icon", "@drawable/puzzle_launcher")
tree.write(manifest_path, encoding="utf-8", xml_declaration=True)
print("Android app label and launcher icon configured.")
