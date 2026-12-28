#!/usr/bin/env python3
"""Chamas de Mai (Ryuuen Bu) e pilar do Lucky (Hell Bound), do SFF deles."""
from import_leona_slashes import run

if __name__ == "__main__":
    run("assets/characters/Mai-KOF98/Mai.sff",
        {"mai_086": (3001, [(2, 3), (4, 5), (6, 6), (8, 7), (10, 7)])})
    run("assets/characters/LUCKY/lucky.sff",
        {"lucky_0b5": (3100, [(1, 6), (3, 6), (4, 8), (6, 8)])})
