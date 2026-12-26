import os
import subprocess
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import screens


def node(x1, y1, x2, y2, pkg="a.b", click="true"):
    return ET.Element("node", {"package": pkg, "clickable": click, "bounds": f"[{x1},{y1}][{x2},{y2}]"})


class Tabs(unittest.TestCase):
    def test_bottom_bar_is_found_right_to_left(self):
        bar = [node(i * 270, 2100, i * 270 + 270, 2280) for i in range(4)]
        self.assertEqual([x for x, _ in screens.tabs(bar + [node(0, 300, 1080, 500)], "a.b")], [945, 675, 405, 135])

    def test_action_buttons_are_never_tapped(self):
        self.assertEqual(screens.tabs([node(40, 2100, 1040, 2240)], "a.b"), [])
        self.assertEqual(screens.tabs([node(0, 2100, 480, 2240), node(600, 2100, 1080, 2240)], "a.b"), [])

    def test_other_packages_are_ignored(self):
        bar = [node(i * 360, 2100, i * 360 + 360, 2280, pkg="com.android.systemui") for i in range(3)]
        self.assertEqual(screens.tabs(bar, "a.b"), [])


class Publish(unittest.TestCase):
    def test_gallery_keeps_live_branches_and_drops_deleted_ones(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as d:
            g = lambda *a, cwd=None: subprocess.run(["git", *a], cwd=cwd, check=True, capture_output=True, text=True).stdout
            g("init", "-q", "--bare", "-b", "main", f"{d}/r.git")
            g("clone", "-q", f"{d}/r.git", f"{d}/w")
            g("-c", "user.name=t", "-c", "user.email=t@t", "commit", "-q", "--allow-empty", "-m", "أول <b>", cwd=f"{d}/w")
            g("push", "-q", "origin", "HEAD:main", "HEAD:feature/x", cwd=f"{d}/w")
            os.makedirs(f"{d}/out")
            Image.new("RGB", (1080, 2280), "teal").save(f"{d}/out/01-home.png")
            back = os.getcwd()
            os.chdir(f"{d}/w")
            try:
                os.environ.update(GITHUB_REPOSITORY="o/r", GITHUB_RUN_ID="1")
                os.environ.pop("GITHUB_STEP_SUMMARY", None)
                for b in ("main", "feature/x"):
                    os.environ["GITHUB_REF_NAME"] = b
                    screens.publish(f"{d}/out")
                tree = g("ls-tree", "-r", "--name-only", "screens", cwd=f"{d}/r.git").split()
                self.assertIn("main/01-home.webp", tree)
                self.assertIn("feature-x/README.md", tree)
                self.assertEqual(g("rev-list", "--count", "screens", cwd=f"{d}/r.git").strip(), "1")
                self.assertIn("&lt;b&gt;", g("show", "screens:main/README.md", cwd=f"{d}/r.git"))
                g("push", "-q", "origin", ":feature/x", cwd=f"{d}/w")
                os.environ["GITHUB_REF_NAME"] = "main"
                screens.publish(f"{d}/out")
                self.assertNotIn("feature-x/README.md", g("ls-tree", "-r", "--name-only", "screens", cwd=f"{d}/r.git").split())
            finally:
                os.chdir(back)


if __name__ == "__main__":
    unittest.main()
