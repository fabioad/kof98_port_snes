#!/bin/sh
# run_probe.sh <prog.bin> <moves_dir> <saida_dir> [char...]: roda a sonda, um MAME por personagem
R=$(cd "$(dirname "$0")/../.." && pwd); T=$R/tools/kof98_re
PROG=$(realpath "$1"); MV=$(realpath "$2"); mkdir -p "$3"; OUT=$(realpath "$3"); shift 3
PLAN=${PLAN:-plan}; export R T PROG MV OUT PLAN
printf '%s\n' "$@" | xargs -P 10 -I{} sh -c '
  W=$OUT/run_{}; rm -rf "$W"; mkdir -p "$W/st/kof98"; cd "$W" || exit 1
  cp "$R/work/neogeo/states3/kof98/2p_{}.sta" st/kof98/
  python3 "$T/${PLAN:-plan}.py" "$PROG" "$MV" {} s.txt >/dev/null
  KP_SCRIPT=s.txt KP_OUT="$OUT/{}.txt" KP_READY=ready SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
  timeout 5400 mame kof98 -rompath "$R" -bios us -video none -sound none -nothrottle \
    -state_directory st -state 2p_{} -autoboot_script "$T/moves_probe.lua" \
    -nvram_directory nv -cfg_directory cfg >log.txt 2>&1
  echo "{} $(grep -c ^EXP "$OUT/{}.txt") $(grep -c NAOSAIU "$OUT/{}.txt") $(tail -1 "$OUT/{}.txt")"'
