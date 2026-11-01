"""Validate both RCM desktop profiles without changing either live session."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
HOSTS = ("framework13", "framework-desktop")


class DesktopConfigTests(unittest.TestCase):
    def links(self, host):
        result = subprocess.run(
            ["lsrc", "-d", str(ROOT), "-B", host, "-t", "linux",
             "config/hypr", "config/waybar"],
            env={**os.environ, "RCRC": "/dev/null"},
            check=True, capture_output=True, text=True,
        )
        home = Path.home()
        return {
            str(Path(destination).relative_to(home)): Path(source)
            for destination, source in (
                line.split(":", 1) for line in result.stdout.splitlines()
            )
        }

    @unittest.skipUnless(shutil.which("lsrc"), "RCM is not installed")
    def test_rcm_selects_host_overrides_and_shared_config(self):
        for host in HOSTS:
            with self.subTest(host=host):
                links = self.links(host)
                for relative in ("config/hypr/host.lua",
                                 "config/hypr/hyprlock-host.conf",
                                 "config/waybar/host.jsonc"):
                    self.assertEqual(links["." + relative], ROOT / f"host-{host}" / relative)
                for relative in ("config/hypr/hyprland.lua",
                                 "config/hypr/hypridle.conf",
                                 "config/hypr/hyprlock.conf",
                                 "config/waybar/config.jsonc"):
                    self.assertEqual(links["." + relative], ROOT / "tag-linux" / relative)
                self.assertTrue(all(source.is_file() for source in links.values()))

    def test_waybar_profiles(self):
        common = json.loads((ROOT / "tag-linux/config/waybar/config.jsonc").read_text())
        self.assertEqual(common["include"], ["~/.config/waybar/host.jsonc"])
        self.assertNotIn("modules-right", common)
        self.assertNotIn("battery", common)
        self.assertEqual(common["temperature"]["input-filename"], "temp1_input")
        for host in HOSTS:
            with self.subTest(host=host):
                profile = json.loads((ROOT / f"host-{host}/config/waybar/host.jsonc").read_text())
                self.assertEqual("battery" in profile["modules-right"], host == "framework13")
                if host == "framework13":
                    self.assertEqual(profile["battery"]["bat"], "BAT1")

    @unittest.skipUnless(shutil.which("fc-match"), "Fontconfig is not installed")
    def test_configured_fonts_are_installed(self):
        kitty = (ROOT / "tag-linux/config/kitty/kitty.conf").read_text()
        waybar = (ROOT / "tag-linux/config/waybar/style.css").read_text()
        self.assertIn("font_family             FiraCode Nerd Font Mono", kitty)
        self.assertIn('font-family: "FiraCode Nerd Font Mono", "Symbols Nerd Font"', waybar)
        for family in ("FiraCode Nerd Font Mono", "Symbols Nerd Font"):
            with self.subTest(family=family):
                result = subprocess.run(
                    ["fc-match", "-f", "%{family}", family],
                    check=True, capture_output=True, text=True,
                )
                self.assertIn(family, result.stdout.split(","))

    @unittest.skipUnless(shutil.which("Hyprland") and shutil.which("lsrc"),
                         "Hyprland and RCM are required")
    def test_hyprland_parses_both_profiles(self):
        for host in HOSTS:
            with self.subTest(host=host), tempfile.TemporaryDirectory() as directory:
                home = Path(directory)
                runtime = home / "runtime"
                runtime.mkdir(mode=0o700)
                for relative, source in self.links(host).items():
                    destination = home / relative
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    destination.symlink_to(source)
                result = subprocess.run(
                    ["Hyprland", "--verify-config", "-c",
                     str(home / ".config/hypr/hyprland.lua")],
                    env={**os.environ, "HOME": directory,
                         "XDG_CONFIG_HOME": str(home / ".config"),
                         "XDG_RUNTIME_DIR": str(runtime)},
                    capture_output=True, text=True, timeout=20,
                )
                output = result.stdout + result.stderr
                self.assertEqual(result.returncode, 0, output)
                self.assertIn("config ok", output)


if __name__ == "__main__":
    unittest.main()
