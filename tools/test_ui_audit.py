#!/usr/bin/env python3
"""اختبارات ui_audit (stdlib): python3 tools/test_ui_audit.py"""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ui_audit  # noqa: E402


def project(files):
    root = tempfile.mkdtemp()
    for rel, text in files.items():
        path = os.path.join(root, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)
    return ui_audit.audit(root)


CARD = '''
@Composable
fun ListCard(title: String) {
    Row(Modifier.entrance().pressScale(press)) { Text(title) }
}
'''


class TemplateSigns(unittest.TestCase):
    def test_gradients_glass_and_default_look_are_counted(self):
        rep = project({"ui/Home.kt": "import androidx.compose.ui.draw.blur\nval a = Brush.linearGradient(x)\n"
                                     "val m = Modifier.blur(8.dp)\nval c = Color(0xFF6200EE)\n"})
        signs = rep["template_signs"]
        self.assertEqual([sum(signs[k].values()) for k in ("gradients", "glass", "default_look")], [1, 1, 1])

    def test_stock_icons_are_reported_but_an_own_icons_object_is_not(self):
        stock = project({"ui/A.kt": "import androidx.compose.material.icons.Icons\nIcon(Icons.Default.Add, null)\n"})
        own = project({"ui/Icons.kt": "object Icons {\n val Add = 1\n}\n", "ui/A.kt": "Icon(Icons.Add, null)\n"})
        self.assertEqual(sum(stock["template_signs"]["stock_icons"].values()), 1)
        self.assertEqual(own["template_signs"]["stock_icons"], {})

    def test_one_radius_everywhere_is_measured(self):
        rep = project({"ui/A.kt": "RoundedCornerShape(16.dp)\n" * 9 + "RoundedCornerShape(4.dp)\n"})
        self.assertEqual((rep["same_radius"]["value"], rep["same_radius"]["share"]), (16, 0.9))

    def test_waiver_silences_a_deliberate_gradient(self):
        rep = project({"ui/A.kt": "// ui-audit-ok: ضوء الشعار\nval a = Brush.linearGradient(x)\n"})
        self.assertEqual(rep["template_signs"]["gradients"], {})


class SharedComponents(unittest.TestCase):
    def test_screen_moving_through_a_component_is_not_flat(self):
        rep = project({"ui/Card.kt": CARD, "ui/Tools.kt": "@Composable\nfun ToolsScreen() {\n    ListCard(\"a\")\n}\n"})
        self.assertEqual(rep["flat"], [])
        self.assertEqual(rep["via_components"], ["ui/Tools.kt"])

    def test_motion_travels_through_two_components(self):
        rep = project({
            "ui/Card.kt": CARD,
            "ui/Group.kt": "@Composable\nfun Group() {\n    ListCard(\"x\")\n}\n",
            "ui/Home.kt": "@Composable\nfun HomeScreen() {\n    Group()\n}\n",
        })
        self.assertEqual(rep["flat"], [])

    def test_a_screen_with_nothing_is_flat(self):
        rep = project({"ui/Card.kt": CARD, "ui/About.kt": "@Composable\nfun AboutScreen() {\n    Text(\"hi\")\n}\n"})
        self.assertEqual(rep["flat"], ["ui/About.kt"])

    def test_modifier_extension_counts_as_a_component(self):
        rep = project({
            "ui/Fx.kt": "@Composable\nfun Modifier.glow(): Modifier = this.animateContentSize()\n",
            "ui/Home.kt": "@Composable\nfun HomeScreen() {\n    Box(Modifier.glow())\n}\n",
        })
        self.assertEqual(rep["flat"], [])


class ReducedMotion(unittest.TestCase):
    def test_compose_animations_follow_the_system_scale(self):
        rep = project({"ui/A.kt": "@Composable\nfun AScreen() {\n    val c by animateColorAsState(x)\n}\n"})
        self.assertEqual(rep["ignores_reduced"], [])

    def test_raw_haptics_need_a_check(self):
        rep = project({"ui/A.kt": "fun AScreen() {\n    haptic.performHapticFeedback(LongPress)\n}\n"})
        self.assertEqual(rep["ignores_reduced"], ["ui/A.kt"])

    def test_checked_haptics_pass(self):
        rep = project({"ui/A.kt": "fun x() {\n    if (rememberMotionEnabled()) haptic.performHapticFeedback(LongPress)\n}\n"})
        self.assertEqual(rep["ignores_reduced"], [])

    def test_waived_frame_wait_passes(self):
        rep = project({"ui/A.kt": "import androidx.compose.runtime.withFrameNanos\nsuspend fun s() {\n    withFrameNanos { } // ui-audit-ok: measuring only\n}\n"})
        self.assertEqual(rep["ignores_reduced"], [])

    def test_flutter_animations_need_a_check(self):
        rep = project({"lib/a.dart": "class HomePage extends StatelessWidget {\n  Widget build() => AnimatedOpacity();\n}\n"})
        self.assertEqual(rep["ignores_reduced"], ["lib/a.dart"])


class FalsePositives(unittest.TestCase):
    def test_determinate_progress_is_real_progress(self):
        rep = project({"ui/A.kt": "fun a() {\n    LinearProgressIndicator(\n        progress = { p },\n    )\n}\n"})
        self.assertEqual(rep["spinners"], {})

    def test_indeterminate_spinner_is_reported(self):
        rep = project({"ui/A.kt": "fun a() {\n    CircularProgressIndicator(Modifier.size(20.dp))\n}\n"})
        self.assertEqual(rep["spinners"], {"ui/A.kt": 1})

    def test_waiver_on_the_line_before(self):
        rep = project({"ui/A.kt": "fun a() {\n    // ui-audit-ok: تثبيت\n    CircularProgressIndicator()\n}\n"})
        self.assertEqual(rep["spinners"], {})

    def test_imports_are_not_spinners(self):
        rep = project({"ui/A.kt": "import androidx.compose.material3.CircularProgressIndicator\nfun a() {}\n"})
        self.assertEqual(rep["spinners"], {})

    def test_local_colors_holder_is_not_a_color(self):
        rep = project({"ui/A.kt": "val extra = LocalBarqColors.current\n"})
        self.assertEqual(rep["colors"], {})

    def test_hard_coded_colors_are_reported(self):
        rep = project({"ui/A.kt": "val a = Color(0xFF112233)\nval b = Colors.red\n"})
        self.assertEqual(rep["colors"], {"ui/A.kt": 2})

    def test_spacers_and_thin_lines_are_not_fixed_heights(self):
        rep = project({"ui/A.kt": "Spacer(Modifier.height(24.dp))\nBox(Modifier.height(2.dp))\nCanvas(Modifier.height(140.dp))\n"})
        self.assertEqual(rep["fixed_height"], {})

    def test_text_container_height_is_reported(self):
        rep = project({"ui/A.kt": "Button(modifier = Modifier.height(48.dp)) { Text(\"go\") }\n"})
        self.assertEqual(rep["fixed_height"], {"ui/A.kt": 1})

    def test_decorative_icon_beside_text_is_fine(self):
        rep = project({"ui/A.kt": "Row {\n    Icon(i, contentDescription = null)\n    Text(label)\n}\n"})
        self.assertEqual(rep["no_desc"], {})

    def test_lonely_icon_button_needs_a_label(self):
        rep = project({"ui/A.kt": "IconButton(onClick = go) {\n    Icon(i, contentDescription = null)\n}\n"})
        self.assertEqual(rep["no_desc"], {"ui/A.kt": 1})


if __name__ == "__main__":
    unittest.main()
