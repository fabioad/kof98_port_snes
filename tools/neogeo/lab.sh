#!/bin/bash
# lab.sh <fighter> <script> <log>: run tools/neogeo/lab.lua in the arcade.
cd "$(dirname "$0")/../.."
d=/tmp/opencode/kof98arc/w_$1; mkdir -p $d/nv $d/cfg; cp -rn /tmp/opencode/kof98arc/nvst/* $d/nv/ 2>/dev/null
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy LAB_SCRIPT=$2 LAB_OUT=$3 timeout 600 mame kof98 -rompath . -bios us -plugin dummy -autoboot_script tools/neogeo/lab.lua -video none -sound none -nothrottle -nvram_directory $d/nv -cfg_directory $d/cfg -state 2p_$1 -state_directory work/neogeo/states3 >/dev/null 2>&1
