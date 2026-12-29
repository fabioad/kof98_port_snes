"""Moves whose tables now come from the arcade (tools/arcade_moves.json).

Tests that spell out the rows of the package a move was imported from do not
apply to them: tools/kof98_re/compare_port.py checks those moves in the ROM.
"""
import json
import os
import sys
import unittest

_TOOLS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, _TOOLS)
import arcade_moves                                     # noqa: E402

_PATH = os.path.join(_TOOLS, "arcade_moves.json")


def measured(*moves):
    """Skip when one of ("fighter", sid) plays its arcade timeline."""
    with open(_PATH, encoding="utf-8") as fh:
        table = json.load(fh)
    hit = [f"{name} {sid}" for name, sid in moves
           if str(sid) in (arcade_moves.measured(table, name) or ())]
    off = os.environ.get("KOF_ARCADE_MOVES", "1") == "0"
    return unittest.skipIf(bool(hit) and not off,
                           f"arcade timeline: {', '.join(hit)}")
