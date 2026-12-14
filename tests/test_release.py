import json
import subprocess
import tempfile
import unittest
from pathlib import Path
from zipfile import ZipFile

from scripts.build_release import ROOT, SRC, build_archive, verify_archive


class ReleaseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.work = Path(temp.name).resolve()
        cls.package = cls.work / "release.zip"
        build_archive(cls.package)
        with ZipFile(cls.package) as archive:
            archive.extractall(cls.work)
        cls.mod = cls.work / "SilentDLCUnlocker"
        cls.manifest = json.loads((cls.mod / "mod.txt").read_bytes())

    def test_installed_layout(self):
        expected = {
            "core.lua", "dlc_unlock.lua", "equip_guard.lua", "gui_mark.lua",
            "heist_guard.lua", "kick_notice.lua", "logo.png", "menu.lua",
            "mod.txt", "progression_repair.lua", "session_guard.lua",
        }
        with ZipFile(self.package) as archive:
            self.assertCountEqual(archive.namelist(), ["SilentDLCUnlocker/" + x for x in expected])
        self.assertEqual((self.mod / "logo.png").read_bytes(), (SRC / "assets/logo.png").read_bytes())

    def test_updater(self):
        metadata = json.loads((ROOT / "updates/meta.json").read_bytes())
        update = self.manifest["updates"][0]
        self.assertEqual(update["identifier"], metadata[0]["ident"])
        self.assertEqual(self.manifest["version"], metadata[0]["version"])
        self.assertTrue(update["host"]["meta"].endswith("/master/updates/meta.json"))

    def test_reproducible_zip(self):
        other = self.work / "other.zip"
        build_archive(other)
        self.assertEqual(self.package.read_bytes(), other.read_bytes())

    def test_missing_files_rejected(self):
        for name in ("menu.lua", "logo.png", "core.lua"):
            with self.subTest(name=name):
                broken = self.work / "broken.zip"
                with ZipFile(self.package) as source, ZipFile(broken, "w") as target:
                    for path in source.namelist():
                        if path != "SilentDLCUnlocker/" + name:
                            target.writestr(path, source.read(path))
                with self.assertRaisesRegex(ValueError, "Missing mod files"):
                    verify_archive(broken)

    def test_lua_51_syntax(self):
        for folder in (SRC, ROOT / "tests", self.mod):
            for path in sorted(folder.rglob("*.lua")):
                with self.subTest(path=path):
                    subprocess.run(["luac5.1", "-p", path], check=True)

    def run_lua(self, name, *args):
        with tempfile.TemporaryDirectory(dir=self.work) as save:
            subprocess.run(
                ["luajit", ROOT / "tests" / name, save + "/", *args],
                cwd=self.work, check=True,
            )

    def test_startup(self):
        paths = [entry["script_path"] for entry in self.manifest["hooks"]]
        self.run_lua("startup.lua", *paths)

    def test_selective_dlc(self):
        self.run_lua("selective_dlc.lua")
