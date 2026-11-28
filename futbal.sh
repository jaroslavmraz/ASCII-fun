#!/usr/bin/env bash
# futbal.sh - ASCII animacia: hrac s cislom 11 sa rozbehne, kopne loptu do sibenice,
# brankar skoci na zlu stranu, sietka sa trasie a tribuny jasaju.
# Spustenie:  chmod +x futbal.sh && ./futbal.sh
# Ovladanie:  q = koniec, medzernik = pauza
# Funguje aj so starym bash 3.2 (macOS).

set -u

COLS=$(tput cols 2>/dev/null || echo 80)
ROWS=$(tput lines 2>/dev/null || echo 24)
W=$(( COLS < 90 ? COLS : 90 ))
H=20
if (( W < 60 || ROWS < 22 )); then
  echo "Terminal je prilis maly (treba aspon 60x22)."
  exit 1
fi

E=$'\e'
RST="$E[0m"; RED="$E[1;31m"; GRN="$E[32m"; YEL="$E[1;33m"; WHT="$E[1;97m"
GRY="$E[90m"; CYN="$E[1;36m"; MAG="$E[1;35m"; BLU="$E[1;34m"
CROWDC=("$RED" "$WHT" "$CYN" "$YEL")

# --- rozlozenie scény -------------------------------------------------------
GT=11          # brvno
G=17           # riadok, na ktorom stoja nohy
GX=$(( W - 15 ))
T=160          # dlzka jedneho cyklu v snimkach

RUN_A=('  O  ' ' /#\ ' '  #  ' ' / \ ')
RUN_B=('  O  ' ' \#/ ' '  #  ' '  |\ ')
KICK=( '  O  ' ' /#\ ' '  #\ ' ' /  \_')
STAND=('  O  ' ' /#\ ' '  #  ' ' / \ ')
CELEB=(' \O/ ' '  #  ' '  #  ' ' / \ ')
KEEP=( ' O ' '/H\' '/ \')
BANNER=(
'  %%%%%    %%%%%   %%        %%'
' %%       %%   %%  %%        %%'
' %%  %%%  %%   %%  %%        %%'
' %%   %%  %%   %%  %%          '
'  %%%%%    %%%%%   %%%%%%%   %%'
)
NET_A=':.:.:.:.:.:'
NET_B='.:.:.:.:.:.'

PX0=2; PXK=25            # start a miesto kopu hraca
BX0=$(( PXK + 5 ))        # lopta lezi pred hracom
TX=$(( GX + 3 )); TY=$(( GT + 1 ))
N=22                      # pocet snimok letu lopty

BLANK=$(printf "%${W}s" "")
GRASS1=""; GRASS2=""
while (( ${#GRASS1} < W )); do GRASS1+='"'; GRASS2+=",'"; done
GRASS2=${GRASS2:0:W}

# konfety
NC=30
CX=(); CY=()
for (( i = 0; i < NC; i++ )); do CX[i]=$(( RANDOM % W )); CY[i]=$(( 6 + RANDOM % 5 )); done
CC="*+*.+"

L=()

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

sprite() {  # sprite y x meno_pola
  local y=$1 x=$2 name=$3 i cnt row
  eval "cnt=\${#$name[@]}"
  for (( i = 0; i < cnt; i++ )); do
    eval "row=\${$name[i]}"
    put $(( y + i )) "$x" "$row" 1
  done
}

color_field() {
  local l=$1
  l=${l//\#/${RED}#${RST}}
  l=${l//H/${GRN}H${RST}}
  l=${l//@/${WHT}@${RST}}
  l=${l//%/${YEL}%${RST}}
  l=${l//:/${GRY}:${RST}}
  l=${l//\*/${MAG}*${RST}}
  l=${l//+/${CYN}+${RST}}
  l=${l//!/${YEL}!${RST}}
  OUT=$l
}

frame() {
  local t=$(( $1 % T )) y i x s px py bx by f goal cheer row base

  for (( y = 0; y < H; y++ )); do L[y]="$BLANK"; done
  goal=0; (( t >= 68 )) && goal=1

  # --- tribuna ---
  put 0 0 "${BLANK// /_}" 0
  for (( y = 1; y <= 4; y++ )); do
    for (( x = (y % 2) * 1; x < W - 2; x += 3 )); do
      if (( goal )); then
        if (( (x / 3 + y + t / 2) % 2 == 0 )); then s='\o/'; else s='_o_'; fi
      else
        if (( (x * 7 + y * 13 + t / 6) % 17 == 0 )); then s='\o '; else s=' o '; fi
      fi
      put $y $x "$s" 1
    done
  done
  s=""; while (( ${#s} < W )); do s+='|_____'; done
  put 5 0 "${s:0:W}" 0

  # --- branka a sietka ---
  put $GT $GX "+-----------+" 0
  for (( y = GT + 1; y <= G; y++ )); do
    if (( goal && t < 100 && (t + y) % 2 == 0 )); then row=$NET_B
    elif (( y % 2 == 0 )); then row=$NET_A; else row=$NET_B; fi
    put $y $GX "|${row}|" 0
  done

  # --- brankar ---
  if (( t < 52 )); then
    sprite $(( G - 2 )) $(( GX + 5 + (t / 8) % 2 )) KEEP
  else
    put $G $(( GX + 4 )) 'O=HH=<' 0
  fi

  # --- hrac ---
  if (( t < 40 )); then
    px=$(( PX0 + t * (PXK - PX0) / 40 ))
    if (( (t / 3) % 2 == 0 )); then sprite $(( G - 3 )) $px RUN_A; else sprite $(( G - 3 )) $px RUN_B; fi
  elif (( t < 50 )); then
    sprite $(( G - 3 )) $PXK KICK
  elif (( t < 68 )); then
    sprite $(( G - 3 )) $PXK STAND
  else
    px=$(( PXK + (t < 90 ? (t - 68) * 15 / 22 : 15) ))
    py=$(( G - 3 - ( (t / 3) % 2 ) ))
    if (( t < 90 )); then
      if (( (t / 3) % 2 == 0 )); then sprite $(( G - 3 )) $px RUN_A; else sprite $(( G - 3 )) $px RUN_B; fi
    else
      sprite $py $px CELEB
    fi
  fi

  # --- lopta ---
  if (( t < 44 )); then
    bx=$BX0; by=$G
  elif (( t < 44 + N )); then
    f=$(( t - 44 ))
    bx=$(( BX0 + (TX - BX0) * f / N ))
    by=$(( G + (TY - G) * f / N - 4 * 5 * f * (N - f) / (N * N) ))
  elif (( t < 44 + N + 6 )); then
    f=$(( t - 44 - N ))
    bx=$(( TX + f * 7 / 6 )); by=$(( TY + f ))
  else
    bx=$(( TX + 7 )); by=$G
  fi
  put $by $bx '@' 0
  (( t >= 43 && t < 48 )) && put $(( G - 4 )) $(( BX0 - 1 )) 'BUM!' 1

  # --- gol: napis a konfety ---
  if (( goal )); then
    if (( (t / 3) % 3 != 0 )); then
      x=$(( (W - ${#BANNER[0]}) / 2 - 8 ))
      for (( i = 0; i < ${#BANNER[@]}; i++ )); do put $(( 6 + i )) $x "${BANNER[i]}" 1; done
    fi
    for (( i = 0; i < NC; i++ )); do
      if (( t % 2 == 0 )); then
        CY[i]=$(( CY[i] + 1 ))
        CX[i]=$(( CX[i] + RANDOM % 3 - 1 ))
        if (( CY[i] > G )); then CY[i]=6; CX[i]=$(( RANDOM % W )); fi
      fi
      put "${CY[i]}" "${CX[i]}" "${CC:$(( i % ${#CC} )):1}" 1
    done
  else
    for (( i = 0; i < NC; i++ )); do CY[i]=$(( 6 + RANDOM % 5 )); done
  fi

  # --- travnik ---
  put 18 0 "$GRASS1" 0
  put 19 0 "$GRASS2" 0

  # --- vykreslenie ---
  local buf="${E}[H"
  for (( y = 0; y < H; y++ )); do
    if (( y == 0 || y == 5 )); then
      buf+="${GRY}${L[y]}${RST}"
    elif (( y <= 4 )); then
      base=${CROWDC[y - 1]}
      (( goal && t < 80 && t % 2 == 0 )) && base=$WHT
      buf+="${base}${L[y]}${RST}"
    elif (( y >= 18 )); then
      buf+="${GRN}${L[y]}${RST}"
    else
      color_field "${L[y]}"
      buf+="$OUT"
    fi
    buf+="${E}[K"$'\n'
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
  if (( run )); then frame $t; t=$(( t + 1 )); fi
  n=$(( n + 1 ))
  (( MAX > 0 && n >= MAX )) && break
  sleep 0.08
done
