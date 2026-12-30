#!/bin/sh
# Installiert clipi ohne root nach ~/.local/bin (oder --prefix ORDNER).
# Mit C-Compiler wird das Programm gebaut, sonst das Shell-Skript genommen.
set -eu
URL=${SRC_URL:-https://raw.githubusercontent.com/henosch/clipi/main}
PREFIX=${PREFIX:-$HOME/.local/bin}
while [ $# -gt 0 ]; do
    case $1 in
        --prefix) PREFIX=${2:?Ordner fehlt}; shift 2 ;;
        *) echo "Aufruf: install.sh [--prefix ORDNER]"; [ "$1" = --help ]; exit ;;
    esac
done
here=$(cd "$(dirname "$0")" && pwd)

# Datei aus diesem Ordner, sonst aus dem Netz
src() {
    if [ -f "$here/clipi.c" ] && [ -f "$here/clipi.sh" ]; then command cat "$here/$1"
    elif command -v curl >/dev/null 2>&1; then curl -fsSL "$URL/$1"
    else wget -qO- "$URL/$1"; fi
}

mkdir -p "$PREFIX"
new=$PREFIX/.clipi.new
if command -v cc >/dev/null 2>&1 && src clipi.c | cc -std=c99 -O2 -x c -o "$new" -; then
    kind=Programm
else
    src clipi.sh > "$new"
    [ -s "$new" ] || { echo "install.sh: clipi.sh nicht gefunden" >&2; exit 1; }
    kind=Shell-Skript
fi
chmod 755 "$new"
mv -f "$new" "$PREFIX/clipi"
echo "$kind installiert: $PREFIX/clipi"
case ":$PATH:" in *":$PREFIX:"*) ;; *) echo "Hinweis: $PREFIX steht nicht im PATH" ;; esac
