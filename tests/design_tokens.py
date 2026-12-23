"""Check shell design references and direct style literals without a Qt runtime."""
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1] / ".config/qs"
FILES = sorted(ROOT.rglob("*.qml"))
PROPERTY = re.compile(r"^    (?:readonly )?property \w+ (\w+):", re.M)
GROUP = re.compile(r"^    readonly property QtObject (\w+): QtObject \{(.*?)^    }", re.M | re.S)
STYLE = re.compile(
    r"\b(?:width|height|size|radius|spacing|duration|pixelSize|padding|margins|"
    r"\w+(?:Width|Height|Margin|Padding|Spacing|Radius|Size|Gap|Duration)):\s*"
    r"[1-9]\d*(?:\.\d+)?\s*(?=$|[;}]|//)"
)


class DesignTests(unittest.TestCase):
    def test_references(self):
        source = (ROOT / "design/tokens.qml").read_text()
        names = set(PROPERTY.findall(source))
        groups = {name: set(re.findall(r"property \w+ (\w+):", body))
                  for name, body in GROUP.findall(source)}
        for path in FILES:
            text = path.read_text()
            if "Tokens." not in text:
                continue
            with self.subTest(file=path.relative_to(ROOT)):
                imports = re.findall(r'^import "([^"]+)"', text, re.M)
                if path.parent != ROOT / "design":
                    self.assertIn(ROOT / "design", [(path.parent / item).resolve() for item in imports])
                for name, field in re.findall(r"\bTokens\.(\w+)(?:\.(\w+))?", text):
                    self.assertIn(name, names)
                    if field and name in groups:
                        self.assertIn(field, groups[name], f"Unknown Tokens.{name}.{field}")

    def test_ui_dependencies(self):
        for path in FILES:
            relative = path.relative_to(ROOT)
            if relative.parts[0] not in ("modules", "components"):
                continue
            code = path.read_text()
            self.assertNotRegex(code, r"\b(?:shellConfig|rootTheme|root)\s*\??\.", str(relative))
            if relative.parts[0] == "components" or relative.parts[:3] == ("modules", "bar", "widgets"):
                self.assertNotRegex(code, r"Quickshell\.(?:Services|Io|Hyprland|execDetached)\b", str(relative))
        ui = ROOT / "components/ui"
        exports = set(re.findall(r"^(\w+) 1\.0 ", (ui / "qmldir").read_text(), re.M))
        self.assertEqual(exports, {path.stem for path in ui.glob("*.qml")})

    def test_component_styles(self):
        # Zero resets, proportions, timings for services and model data are independent of styling.
        for path in FILES:
            if path.relative_to(ROOT).parts[0] not in ("components", "modules") and path.name != "DistroLogo.qml":
                continue
            for number, line in enumerate(path.read_text().splitlines(), 1):
                code = line.partition("//")[0]
                self.assertNotRegex(code, STYLE, f"{path.relative_to(ROOT)}:{number}")
                self.assertNotRegex(code, r'"#[0-9a-fA-F]{6,8}"', f"{path.relative_to(ROOT)}:{number}")

    def test_local_dependencies(self):
        for path in FILES:
            for item in re.findall(r'^import "([^"]+)"', path.read_text(), re.M):
                self.assertTrue((path.parent / item).exists(), f"{path.name} imports missing {item}")
        for manifest in ROOT.rglob("qmldir"):
            for entry in re.findall(r"\S+\.qml$", manifest.read_text(), re.M):
                self.assertTrue((manifest.parent / entry).is_file(), f"{manifest} lists missing {entry}")


if __name__ == "__main__":
    unittest.main()
