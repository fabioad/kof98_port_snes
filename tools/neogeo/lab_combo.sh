#!/bin/bash
# lab_combo.sh <fighter> <script> <log> <tag>: tools/neogeo/lab_combo.lua in the arcade.
cd "$(dirname "$0")/../.."
d=${LAB_TMP:-$HOME/.cache/kof98_lab/mame_tmp}/w_$1_$4; mkdir -p $d/nv $d/cfg; cp -rn /tmp/opencode/kof98arc/nvst/* $d/nv/ 2>/dev/null
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy LAB_SCRIPT=$2 LAB_OUT=$3 timeout 900 mame kof98 -rompath . -bios us -plugin dummy -autoboot_script tools/neogeo/lab_combo.lua -video none -sound none -nothrottle -nvram_directory $d/nv -cfg_directory $d/cfg -state 2p_$1 -state_directory work/neogeo/states3 >/dev/null 2>&1
