#!/usr/bin/env bash
# render-live.sh - vyrenderuje animaciu do suboru live.txt na prehravanie cez curl.
# Subor obsahuje snimky s ANSI escape kodmi; curl --limit-rate ich pusta postupne.
# Pouzitie: ./render-live.sh [pocet_snimok]   (predvolene 342 = dva prelety bosorky)

set -eu
cd "$(dirname "$0")"
N=${1:-342}
E=$'\e'

TERM=xterm COLUMNS=80 LINES=24 bash ./bosorka.sh "$N" </dev/null > live.raw

python3 - "$E" <<'PY'
import re, sys
E = sys.argv[1]
s = open('live.raw', encoding='latin-1').read()
# odstranit alternativnu obrazovku, skrytie kurzora a zaverecne cistenie od tput
s = re.sub(r'\x1b\[\?(1049|47|1047|25)[hl]', '', s)
s = re.sub(r'\x1b\[\?12l|\x1b\[\?25h|\x1b7|\x1b8', '', s)
first = s.find('\x1b[H')
last = s.rfind('\x1b[H')
frames = s[first:]
# useknut vsetko za poslednou snimkou (rmcup/clear z cleanup)
end = frames.rfind('pauza')
frames = frames[:end + len('pauza')]
frames = frames.replace('q = koniec, medzernik = pauza', 'Ctrl+C = koniec   github.com/jaroslavmraz/ASCII-fun')
out = '\x1b[0m\x1b[2J' + frames + '\x1b[0m\n'
open('live.txt', 'w', encoding='latin-1', newline='').write(out)
print(f"live.txt: {len(out)} bajtov, {frames.count(chr(27)+'[H')} snimok")
PY
rm -f live.raw
