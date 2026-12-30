from pathlib import Path
import shutil
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
manifest_path = Path("android/app/src/main/AndroidManifest.xml")
ET.register_namespace("android", "http://schemas.android.com/apk/res/android")
tree = ET.parse(manifest_path)
root = tree.getroot()
android = "{http://schemas.android.com/apk/res/android}"

application = root.find("application")
if application is None:
    raise SystemExit("AndroidManifest.xml has no application element")

application.set(android + "label", "Puzzle Game")
application.set(android + "icon", "@mipmap/ic_launcher")
tree.write(manifest_path, encoding="utf-8", xml_declaration=True)

res = Path("android/app/src/main/res")
icon_src = ROOT / "tool" / "android" / "puzzle_icon.png"
splash_src = ROOT / "tool" / "android" / "puzzle_splash.png"

for folder in ["mipmap-mdpi", "mipmap-hdpi", "mipmap-xhdpi", "mipmap-xxhdpi", "mipmap-xxxhdpi", "drawable"]:
    target_dir = res / folder
    target_dir.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(icon_src, target_dir / "ic_launcher.png")

drawable = res / "drawable"
drawable.mkdir(parents=True, exist_ok=True)
shutil.copyfile(splash_src, drawable / "puzzle_splash.png")
shutil.copyfile(icon_src, drawable / "puzzle_icon.png")

values = res / "values"
values.mkdir(parents=True, exist_ok=True)
(values / "colors.xml").write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="puzzle_splash_background">#0B0618</color>
</resources>
""",
    encoding="utf-8",
)

launch_xml = """<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/puzzle_splash_background" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/puzzle_splash" />
    </item>
</layer-list>
"""
for folder in ["drawable", "drawable-v21"]:
    target = res / folder
    target.mkdir(parents=True, exist_ok=True)
    (target / "launch_background.xml").write_text(launch_xml, encoding="utf-8")

ios_plist = Path("ios/Runner/Info.plist")
if ios_plist.exists():
    text = ios_plist.read_text(encoding="utf-8")
    text = text.replace("<string>puzzle_game</string>", "<string>Puzzle Game</string>")
    text = text.replace("<string>Puzzle</string>", "<string>Puzzle Game</string>")
    ios_plist.write_text(text, encoding="utf-8")

print("Puzzle Game label, launcher icon, and splash screen configured.")
