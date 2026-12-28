"""Moves whose tables now come from the arcade (tools/arcade_moves.json).

Tests that spell out the rows of the package a move was imported from do not
apply to them: tools/kof98_re/compare_port.py checks those moves in the ROM.
"""
import json
import os
import unittest

_PATH = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                     "arcade_moves.json")


def measured(*moves):
    """Skip when one of ("fighter", sid) plays its arcade timeline."""
    with open(_PATH, encoding="utf-8") as fh:
        table = json.load(fh)
    hit = [f"{name} {sid}" for name, sid in moves
           if str(sid) in table.get(name, ())]
    off = os.environ.get("KOF_ARCADE_MOVES", "1") == "0"
    return unittest.skipIf(bool(hit) and not off,
                           f"arcade timeline: {', '.join(hit)}")
