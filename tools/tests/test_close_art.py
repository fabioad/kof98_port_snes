"""Close normals drawn with their own clip (close_normals.art_clip)."""
import contextlib
import io
import os
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools"))

with contextlib.redirect_stdout(io.StringIO()):
    import build_fight as bf
    import close_normals as cn

BOX = [(0, 0, 8, 8)]


def element(number, attack=False):
    return (200, number, 0, 0, 3, "", BOX if attack else [], BOX)


def clips(name):
    """{sid: art_clip} of one fighter, as build_char and umfe_anims see it."""
    cfg = bf.CHARS[name]
    path = bf.asset_path(cfg["air"])
    air = bf.parse_air(path)
    orig = bf.parse_air(path + ".orig") \
        if os.path.exists(path + ".orig") else {}
    with contextlib.redirect_stdout(io.StringIO()):
        headers = bf.parse_cns(
            bf.asset_path(cfg["cns"]), cfg.get("coord_scale", 1),
            cfg.get("damage_scale", 1), char=name,
            char_scale=bf.char_scale_for(name, cfg))[3]
    far = {**cfg["anims"], **bf.UMFE_FAR_NORMALS.get(name, {})}
    out = {}
    for sid in range(5, 9):
        clip = cn.art_clip(name, sid, air, orig, headers,
                           air.get(far.get(sid), ((), 0))[0])
        if clip:
            out[sid] = clip
    return out


class CloseArt(unittest.TestCase):
    def test_arcade_rows_fit_the_source_clips(self):
        """A row fitted on another clip loses the arcade timing silently."""
        for name, rows in bf.UMFE_CLOSE_ANIMS.items():
            own = clips(name)
            for sid, row in rows.items():
                with self.subTest(name=name, sid=sid):
                    clip = own.get(int(sid))
                    self.assertEqual("src" in row, clip is not None)
                    if clip:
                        self.assertEqual(row["src"], clip[1])
                        self.assertEqual(row["sprites"],
                                         [list(f[:2]) for f in clip[2]])

    def test_orochi_forms_use_the_source_distance_split(self):
        """chris_cmd.cns / king.cmd: `P2bodydist` picks the close states."""
        chris = bf.CHARS["orochichris"]
        self.assertEqual([chris["moves"][s] for s in range(5, 9)],
                         [200, 240, 220, 260])
        self.assertEqual(cn.SOURCE["orochichris"], (None, 230, 210, 250))
        self.assertEqual({s: c[1] for s, c in clips("orochichris").items()},
                         {6: 230, 7: 210, 8: 250})
        self.assertEqual({s: c[1] for s, c in clips("orochishermie").items()},
                         {6: 225, 8: 1015})

    def test_conditional_animation_takes_the_cleared_branch(self):
        self.assertEqual(cn.anim_number(
            {"anim": "IfElse((Var(50)>0),206,205)"}), 205)
        self.assertEqual(cn.anim_number({"anim": " 215 "}), 215)
        self.assertIsNone(cn.anim_number({"anim": "var(3)"}))

    def test_extra_contact_needs_its_own_strike(self):
        clip = [element(0), element(1, True), element(2), element(3, True)]
        hits = [{"active": 2, "damage": 8}, {"active": 4, "damage": 8}]
        self.assertEqual(cn.contacts("nobody", 6, hits, clip), (2, [2, 4]))
        clip[3] = element(3)
        self.assertEqual(cn.contacts("nobody", 6, hits, clip), (1, None))
        # On the far cels the engine repeats the hit in place instead.
        self.assertEqual(cn.contacts("nobody", 6, hits), (2, None))

    def test_rows_rearm_only_the_extra_contacts(self):
        clip = [element(i) for i in range(4)]
        rows = cn.close_rows("nobody", 6, [2, 4],
                             [(0x80, 7, 9, 0), (3, 18, 0, 0), (1, 7, 5, 0),
                              (9, 7, 5, 0)], [], clip)
        self.assertEqual(rows, [(1, 7, 5, 0), (3, 18, 1, 0), (0x80, 7, 9, 0)])


if __name__ == "__main__":
    unittest.main()
