#!/bin/bash
# mk2p.sh <name>: make work/neogeo/states3/kof98/2p_<name>.sta
cd "$(dirname "$0")/../.."
d=/tmp/opencode/kof98arc/w_$1; mkdir -p $d/nv $d/cfg; cp -r /tmp/opencode/kof98arc/nvst/* $d/nv/ 2>/dev/null
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy LAB_NAME=$1 timeout 300 mame kof98 -rompath . -bios us -plugin dummy -autoboot_script tools/neogeo/mk2p.lua -video none -sound none -nothrottle -nvram_directory $d/nv -cfg_directory $d/cfg -state $1 -state_directory work/neogeo/states3 2>&1 | grep "SAVED\|FAIL"
