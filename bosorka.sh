#!/usr/bin/env bash
# bosorka.sh - ASCII animacia: bosorka s mackou leti na metle nad nocnym mestom.
# Spustenie:  chmod +x bosorka.sh && ./bosorka.sh
# Ovladanie:  q = koniec, medzernik = pauza
# Funguje aj so starym bash 3.2 (macOS) - ziadne bash 4 vychytavky.

set -u

COLS=$(tput cols 2>/dev/null || echo 80)
ROWS=$(tput lines 2>/dev/null || echo 24)
W=$(( COLS < 90 ? COLS : 90 ))
H=$(( ROWS - 1 < 22 ? ROWS - 1 : 22 ))
if (( W < 40 || H < 16 )); then
  echo "Terminal je prilis maly (treba aspon 40x17)."
  exit 1
fi

E=$'\e'
RST="$E[0m"; YEL="$E[1;33m"; AMB="$E[33m"; MAG="$E[35m"; GRY="$E[90m"; CYN="$E[36m"; WHT="$E[1;97m"

# --- postavy ---------------------------------------------------------------
S=(
'            /\'
'           /  \'
'          /____\'
'  /\_/\   ( ^_^)'
' ( o.o )___/##\___'
' {{{{{============>'
'           /  \'
)
MOON=(
'   _.._'
' .'"'"'    '"'"'.'
'(  ()    )'
' '"'"'._  _.'"'"''
'    '"''"''
)
BOB=(0 1 2 2 1 0 -1 -2 -2 -1)
TRB=(0 0 1 1 0 0 -1 -1)
TRC="*+.'.*+"
TW="..+*+. ..  "

R1='      _      |^|          /\          _      '
R2='   __| |__   | |   ___   /  \   __   | |     '
R3='__|  o  o |__|o|__|o o|_/ o  \_|oo|__|o|_____'
CL=${#R1}
C1=""; C2=""; C3=""
while (( ${#C1} < W + CL )); do C1+="$R1"; C2+="$R2"; C3+="$R3"; done

BLANK=$(printf "%${W}s" "")
SKY=$(( H - 3 ))

# hviezdy
NS=$(( W * 2 / 5 ))
SX=(); SY=(); SP=()
for (( i = 0; i < NS; i++ )); do
  SX[i]=$(( RANDOM % W )); SY[i]=$(( RANDOM % (SKY - 3) )); SP[i]=$(( RANDOM % ${#TW} ))
done

# netopiere: x, y, faza
NB=3
BX=(); BY=(); BP=()
for (( i = 0; i < NB; i++ )); do
  BX[i]=$(( W / 3 + i * W / 4 )); BY[i]=$(( 2 + RANDOM % (SKY - 6) )); BP[i]=$(( RANDOM % 10 ))
done

# padajuca hviezda
SH=0; SHX=0; SHY=0

L=()

# vlozi text do riadku; tr=1 => medzery su priehladne
put() {
  local y=$1 x=$2 s=$3 tr=$4 n i c xx a s2
  (( y < 0 || y >= H )) && return
  n=${#s}
  if (( tr == 0 )); then
    a=$x; s2=$s
    if (( a < 0 )); then (( -a >= n )) && return; s2=${s2:$(( -a ))}; a=0; fi
    (( a >= W )) && return
    (( a + ${#s2} > W )) && s2=${s2:0:$(( W - a ))}
    L[y]="${L[y]:0:a}$s2${L[y]:$(( a + ${#s2} ))}"
    return
  fi
  for (( i = 0; i < n; i++ )); do
    c=${s:i:1}
    [[ "$c" == " " ]] && continue
    xx=$(( x + i ))
    (( xx < 0 || xx >= W )) && continue
    L[y]="${L[y]:0:xx}$c${L[y]:$(( xx + 1 ))}"
  done
}

color_sky() {
  local l=$1
  l=${l//\*/${YEL}*${RST}}
  l=${l//+/${YEL}+${RST}}
  l=${l//\#/${MAG}#${RST}}
  l=${l//\{/${AMB}\{${RST}}
  l=${l//=/${AMB}=${RST}}
  l=${l//>/${AMB}>${RST}}
  l=${l//v/${CYN}v${RST}}
  OUT=$l
}

color_city() {
  local l=$1
  l=${l//o/${YEL}o${GRY}}
  OUT="${GRY}${l}${RST}"
}

frame() {
  local y i c sx sy bx by off k ty row
  for (( y = 0; y < H; y++ )); do L[y]="$BLANK"; done

  # hviezdy
  for (( i = 0; i < NS; i++ )); do
    c=${TW:$(( (SP[i] + t / 3) % ${#TW} )):1}
    put "${SY[i]}" "${SX[i]}" "$c" 1
  done

  # mesiac
  for (( i = 0; i < ${#MOON[@]}; i++ )); do put $(( 1 + i )) $(( W - 14 )) "${MOON[i]}" 0; done

  # padajuca hviezda
  if (( SH == 0 && RANDOM % 120 == 0 )); then SH=1; SHX=$(( W / 3 + RANDOM % (W / 2) )); SHY=0; fi
  if (( SH == 1 )); then
    put $SHY $SHX "*---" 1
    SHX=$(( SHX - 3 )); (( t % 2 == 0 )) && SHY=$(( SHY + 1 ))
    (( SHX < -5 || SHY > SKY - 6 )) && SH=0
  fi

  # netopiere
  for (( i = 0; i < NB; i++ )); do
    if (( t % 2 == 0 )); then BX[i]=$(( BX[i] - 1 )); fi
    if (( BX[i] < -4 )); then BX[i]=$(( W + RANDOM % 15 )); BY[i]=$(( 2 + RANDOM % (SKY - 6) )); fi
    by=$(( BY[i] + TRB[(t / 2 + BP[i]) % 8] ))
    if (( (t / 2 + BP[i]) % 2 == 0 )); then put $by "${BX[i]}" "^v^" 1; else put $by "${BX[i]}" "-v-" 1; fi
  done

  # bosorka + macka
  sx=$(( (t * 2 / 3) % (W + 34) - 24 ))
  sy=$(( 3 + BOB[(t / 3) % 10] ))
  for (( k = 1; k <= 7; k++ )); do
    ty=$(( sy + 5 + TRB[(t + 80 - k) % 8] ))
    put $ty $(( sx + 1 - k * 2 )) "${TRC:$(( (k + t) % ${#TRC} )):1}" 1
  done
  for (( i = 0; i < ${#S[@]}; i++ )); do
    row=${S[i]}
    if (( i == 3 && t % 45 < 3 )); then row='  /\_/\   ( -_-)'; fi
    if (( i == 4 && (t / 4) % 2 == 0 )); then row='~( o.o )___/##\___'; fi
    put $(( sy + i )) $sx "$row" 1
  done

  # mesto
  off=$(( (t / 3) % CL ))
  put $(( H - 3 )) 0 "${C1:off:W}" 0
  put $(( H - 2 )) 0 "${C2:off:W}" 0
  put $(( H - 1 )) 0 "${C3:off:W}" 0

  # vykreslenie naraz (bez blikania)
  local buf="${E}[H"
  for (( y = 0; y < H; y++ )); do
    if (( y < SKY )); then color_sky "${L[y]}"; else color_city "${L[y]}"; fi
    buf+="${OUT}${E}[K"$'\n'
  done
  buf+="${GRY} q = koniec, medzernik = pauza${RST}${E}[K"
  printf '%s' "$buf"
}

OLD_STTY=""
cleanup() {
  [[ -n "$OLD_STTY" ]] && stty "$OLD_STTY" 2>/dev/null
  printf '%s' "$RST"
  tput cnorm 2>/dev/null
  tput rmcup 2>/dev/null || printf '%s[2J%s[H' "$E" "$E"
}
trap cleanup EXIT
trap 'exit 0' INT TERM

if [[ -t 0 ]]; then
  OLD_STTY=$(stty -g)
  stty -icanon -echo min 0 time 0
fi
tput smcup 2>/dev/null
tput civis 2>/dev/null
printf '%s[2J' "$E"

MAX=${1:-0}   # volitelne: pocet snimok (0 = donekonecna)
t=0; run=1; n=0
while :; do
  if [[ -t 0 ]]; then
    key=$(dd bs=1 count=1 2>/dev/null)
    case "$key" in
      q|Q) break ;;
      " ") run=$(( 1 - run )) ;;
    esac
  fi
  if (( run )); then frame; t=$(( t + 1 )); fi
  n=$(( n + 1 ))
  (( MAX > 0 && n >= MAX )) && break
  sleep 0.08
done
