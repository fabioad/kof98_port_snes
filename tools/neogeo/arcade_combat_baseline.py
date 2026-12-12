#!/usr/bin/env python3
"""Extract reproducible Kyo arcade combat measurements from lab.lua logs."""
import json
from pathlib import Path

from lab_summary import load

ROOT = Path(__file__).resolve().parents[2]
LAB = ROOT / "work/neogeo/lab"
OUT = ROOT / "work/neogeo/arcade_combat_baseline.json"


def hits(rows):
    return [b[0] for a, b in zip(rows, rows[1:]) if b[7] < a[7]]


def travel(rows):
    h = hits(rows)
    if not h:
        return None
    x = next(r[4] for r in rows if r[0] == h[0])
    return max(r[4] for r in rows if r[0] >= h[0]) - x


def recovery_after_contact(rows):
    h = hits(rows)
    if not h:
        return None
    before = next(r[6] for r in rows if r[0] == h[0])
    for r in rows:
        if r[0] > h[0] and r[6] != before:
            # The log is sampled at frame_done; life changes on the next
            # row, whereas the active-frame record is the previous row.
            return r[0] - h[0] + 1
    return None


def main():
    single = dict(load(LAB / "kyo.log"))
    chains = dict(load(LAB / "kyo2.log"))
    stun = dict(load(LAB / "kyo3.log"))
    result = {
        "source": "MAME kof98 2p_kyo.sta, tools/neogeo/lab.lua",
        "units": "arcade pixels and 60 Hz video frames",
        "pushback_px": {key: travel(single[key]) for key in
                        ("A", "B", "crA", "crB", "clC", "clD", "crC",
                         "farC", "farD", "CD")},
        "time_to_act_after_hit_frames": {
            key: recovery_after_contact(stun[key]) for key in
            ("stun_A", "stun_B", "stun_C", "stun_D", "stun_crA",
             "stun_crB", "stun_crC", "hop_A", "hop_B", "hop_C", "hop_D")},
        "chain_first_two_hit_press_gap_frames": {},
    }
    for family, start in (("crBcrB", 9), ("crBcrA", 9),
                          ("crBstA", 9), ("AA", 9)):
        gaps = range(start, 34, 2)
        result["chain_first_two_hit_press_gap_frames"][family] = next(
            (gap for gap in gaps if len(hits(chains[f"{family}{gap}"])) >= 2),
            None)
    OUT.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print(OUT)


if __name__ == "__main__":
    main()
