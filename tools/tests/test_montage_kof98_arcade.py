import json
from pathlib import Path
import subprocess
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import montage_kof98_arcade as mk

TOOLS = Path(__file__).resolve().parents[1]
SCRIPT = TOOLS / "montage_kof98_arcade.py"

FPS_FILTER = "60000/1013"  # ~59,1856 Hz, clock de vídeo Neo Geo no MAME


def have_ffmpeg():
    try:
        subprocess.run(["ffmpeg", "-version"], capture_output=True, check=True)
        subprocess.run(["ffprobe", "-version"], capture_output=True, check=True)
    except (OSError, subprocess.CalledProcessError):
        return False
    return True


def synth_clip(path, seconds=1.0, size="320x224", tone=440):
    subprocess.run([
        "ffmpeg", "-nostdin", "-y", "-loglevel", "error",
        "-f", "lavfi", "-i", f"testsrc=size={size}:rate={FPS_FILTER}:duration={seconds}",
        "-f", "lavfi", "-i", f"sine=frequency={tone}:sample_rate=48000:duration={seconds}",
        "-ac", "2", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-c:a", "aac", str(path),
    ], check=True)


def write_manifest(path, entries):
    path.write_text(json.dumps({"fighters": entries}, indent=2), encoding="utf-8")


def one_fighter(moves, name="KYO KUSANAGI", fid="kyo"):
    return [{"id": fid, "name": name, "moves": moves}]


class UnitTests(unittest.TestCase):
    def test_arrow_conversion(self):
        self.assertEqual(mk.input_to_arrows("236236+A/C"), "↓ ↘ → ↓ ↘ → + A/C")
        self.assertEqual(mk.input_to_arrows("6321463214+A/C [close]"),
                         "→ ↘ ↓ ↙ ← → ↘ ↓ ↙ ← + A/C close")
        self.assertEqual(mk.input_to_arrows(""), "")

    def test_arrow_conversion_preserves_names_and_years(self):
        # dígitos colados a letras (nomes de golpe) não viram setas
        self.assertNotIn("↓", mk.input_to_arrows("108-Shiki"))
        self.assertNotIn("·", mk.input_to_arrows("KOF98"))
        # dígitos sozinhos com 0/5 não são motions válidos mas tampouco quebram
        self.assertEqual(mk.input_to_arrows("2141236+A [hold]"),
                         "↓ ↙ ← ↙ ↓ ↘ → + A hold")

    def test_invalid_moves_are_listed_not_included(self):
        fighters = one_fighter([
            {"name": "Zero", "file": "x.mp4", "damage": 0},
            {"name": "Negativo", "file": "x.mp4", "damage": -5},
            {"name": "Sem dano", "file": "x.mp4"},
            {"name": "Sem arquivo", "damage": 100},
        ])
        valid, invalid = mk.collect_moves(fighters, Path("/nonexistent"))
        self.assertEqual(valid, [])
        self.assertEqual(len(invalid), 4)
        joined = " ".join(r for e in invalid for r in e.reasons)
        self.assertIn("dano inválido", joined)
        self.assertIn("arquivo de vídeo ausente", joined)

    def test_duplicate_moves_are_invalid(self):
        fighters = one_fighter([
            {"name": "Geyser", "file": "x.mp4", "damage": 100},
            {"name": "Geyser", "file": "x.mp4", "damage": 100},
        ])
        valid, invalid = mk.collect_moves(fighters, Path("/nonexistent"))
        self.assertEqual(len(invalid), 2)
        self.assertTrue(any("duplicada" in r for e in invalid for r in e.reasons))

    def test_fraction_is_mame_clock(self):
        self.assertAlmostEqual(float(mk.FPS), 59.1856, places=4)


@unittest.skipUnless(have_ffmpeg(), "ffmpeg/ffprobe ausentes")
class RenderTests(unittest.TestCase):
    def setUp(self):
        import tempfile
        self.dir = Path(tempfile.mkdtemp(prefix="arcade_test_", dir="/tmp/opencode"))
        self.addCleanup(self.cleanup)

    def cleanup(self):
        import shutil
        shutil.rmtree(self.dir, ignore_errors=True)

    def build(self, manifest_moves, extra_args=(), expect_rc=0):
        clips = {}
        for i, move in enumerate(manifest_moves):
            file = move.get("file")
            if file and file not in clips and not file.startswith("missing"):
                clips[file] = True
                synth_clip(self.dir / file, tone=440 + i * 55)
        manifest = self.dir / "manifest.json"
        write_manifest(manifest, one_fighter(manifest_moves))
        out = self.dir / "out.mp4"
        result = subprocess.run(
            [sys.executable, str(SCRIPT), "--manifest", str(manifest), "--out", str(out), *extra_args],
            capture_output=True, text=True)
        self.assertEqual(result.returncode, expect_rc, result.stderr)
        return out, result

    def probe(self, path):
        result = subprocess.run([
            "ffprobe", "-v", "error", "-show_entries",
            "stream=codec_type,width,height,channels,avg_frame_rate:format=duration",
            "-show_chapters", "-of", "json", str(path),
        ], capture_output=True, text=True, check=True)
        return json.loads(result.stdout)

    def test_montage_keeps_arcade_timing_and_chapters(self):
        out, result = self.build([
            {"name": "Orochi Nagi", "command": "2141236+A/C", "mode": "DM/SDM",
             "file": "kyo1.mp4", "damage": 168},
        ])
        self.assertTrue(out.is_file())
        info = self.probe(out)
        video = next(s for s in info["streams"] if s["codec_type"] == "video")
        audio = next(s for s in info["streams"] if s["codec_type"] == "audio")
        self.assertEqual((video["width"], video["height"]), (960, 672))
        self.assertAlmostEqual(eval(video["avg_frame_rate"]), 59.1856, places=3)
        self.assertEqual(audio["channels"], 2)
        titles = [c["tags"]["title"] for c in info["chapters"]]
        self.assertEqual(titles, ["Abertura", "KYO KUSANAGI", "Cobertura"])
        summary = json.loads((self.dir / "out.summary.json").read_text(encoding="utf-8"))
        self.assertEqual(summary["moves"], 1)
        self.assertFalse(summary["invalid_moves"])

    def test_invalid_damage_listed_in_summary_but_not_in_video(self):
        out, result = self.build([
            {"name": "Orochi Nagi", "command": "2141236+A/C", "mode": "DM",
             "file": "kyo1.mp4", "damage": 168},
            {"name": "Ruim", "command": "236236+A", "mode": "DM",
             "file": "kyo2.mp4", "damage": 0},
        ])
        summary = json.loads((self.dir / "out.summary.json").read_text(encoding="utf-8"))
        self.assertEqual(summary["moves"], 1)
        self.assertEqual(len(summary["invalid_moves"]), 1)
        self.assertEqual(summary["invalid_moves"][0]["name"], "Ruim")
        self.assertTrue(summary["partial_coverage"])
        # duração de um clipe de 1 s + cartelas; dois golpes dobrariam a parte de gameplay
        info = self.probe(out)
        self.assertLess(float(info["format"]["duration"]), 9.5)

    def test_require_complete_fails_on_invalid(self):
        out, result = self.build([
            {"name": "Ruim", "file": "kyo1.mp4", "damage": 0},
        ], extra_args=["--require-complete"], expect_rc=1)
        self.assertFalse(out.exists())
        self.assertIn("modo completo cancelado", result.stderr)

    def test_alternate_input_size_is_padded(self):
        synth_clip(self.dir / "terry.mp4", size="352x240")
        manifest = self.dir / "manifest.json"
        write_manifest(manifest, one_fighter([
            {"name": "Power Geyser", "command": "2141236+A/C", "mode": "DM",
             "file": "terry.mp4", "damage": 150},
        ]))
        out = self.dir / "out.mp4"
        result = subprocess.run(
            [sys.executable, str(SCRIPT), "--manifest", str(manifest), "--out", str(out)],
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        info = self.probe(out)
        video = next(s for s in info["streams"] if s["codec_type"] == "video")
        self.assertEqual((video["width"], video["height"]), (1056, 720))

    def test_missing_everything_fails(self):
        manifest = self.dir / "manifest.json"
        write_manifest(manifest, one_fighter([
            {"name": "Nada", "file": "missing.mp4", "damage": 100},
        ]))
        result = subprocess.run(
            [sys.executable, str(SCRIPT), "--manifest", str(manifest), "--out", str(self.dir / "out.mp4")],
            capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)
        self.assertIn("nenhum golpe válido", result.stderr)


if __name__ == "__main__":
    unittest.main()
