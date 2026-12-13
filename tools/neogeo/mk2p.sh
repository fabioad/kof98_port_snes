#!/bin/bash
# mk2p.sh <name>: make work/neogeo/states3/kof98/2p_<name>.sta
# Starts from the verified 1P round-start state in states2 and lets P2 join.
cd "$(dirname "$0")/../.."
name=$1
[ -z "$name" ] && { echo "usage: mk2p.sh <fighter>"; exit 1; }
one=work/neogeo/states2/kof98/$name.sta
[ -f "$one" ] || { echo "FAIL missing 1P state $one"; exit 1; }
out=work/neogeo/states3
mkdir -p "$out/kof98" "$out/$name"
# the loader and the saver share -state_directory, so stage the 1P state there
cp "$one" "$out/kof98/$name.sta"
d=/tmp/kof98lab/kof98arc/w_$name; rm -rf "$d"; mkdir -p "$d/nv" "$d/cfg"
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy LAB_NAME=$name timeout 300 mame kof98 \
  -rompath . -bios us -plugin dummy -autoboot_script tools/neogeo/mk2p.lua \
  -video none -sound none -nothrottle \
  -state "$name" -state_directory "$out" \
  -nvram_directory "$d/nv" -cfg_directory "$d/cfg" 2>&1 | grep -E "SAVED|FAIL"
rm -f "$out/kof98/$name.sta"
