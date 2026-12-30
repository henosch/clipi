#!/bin/sh
# Baut clipi. Aufruf: ./build.sh [ZIEL...] [--test]
set -eu
cd "$(dirname "$0")"

usage() {
    /bin/cat <<'TEXT'
Aufruf: ./build.sh [ZIEL...] [--test]

  ohne Ziel   ./clipi fuer diesen Rechner (cc)
  ZIEL        x86_64, arm64, armv7 oder i686: statisch fuer Linux (braucht zig)
  --test      ./clipi danach testen (braucht python3)
TEXT
}

targets='' test=0
for a; do
    case $a in
        x86_64|arm64|armv7|i686) targets="$targets $a" ;;
        --test) test=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; echo "build.sh: unbekannt: $a" >&2; exit 1 ;;
    esac
done

if [ -z "$targets" ] || [ $test = 1 ]; then
    ${CC:-cc} -std=c99 -O2 -Wall -Wextra -o clipi clipi.c
    echo "gebaut: clipi"
fi
for t in $targets; do
    case $t in
        x86_64) z=x86_64-linux-musl ;;
        arm64)  z=aarch64-linux-musl ;;
        armv7)  z=arm-linux-musleabihf ;;
        i686)   z=x86-linux-musl ;;
    esac
    ${ZIG:-zig} cc -target $z -static -std=c99 -O2 -Wall -Wextra -s -o "clipi-linux-$t" clipi.c
    echo "gebaut: clipi-linux-$t"
done
if [ $test = 1 ]; then python3 tests/test.py ./clipi ./clipi.sh; fi
