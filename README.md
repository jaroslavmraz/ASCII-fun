# ascii-fun

Terminalove ASCII animacie: bosorka s mackou na metle a futbalovy gol s jasajucimi tribunami.

- **Bosorka** (`bosorka.*`, `live.txt`): bosorka s mackou na metle, netopiere, padajuce hviezdy, posuvajuce sa mesto.
- **Futbal** (`futbal.*`, `futbal.txt`): hrac s cislom 11 kope gol do sibenice, brankar skoci na zlu stranu, tribuny jasaju.

## Live cez curl (bez stiahnutia)

### Bosorka na metle

Windows (PowerShell alebo cmd, najlepsie vo Windows Terminal):

```
curl.exe -s --limit-rate 30k https://raw.githubusercontent.com/jaroslavmraz/ASCII-fun/main/live.txt
```

macOS / Linux:

```bash
curl -s --limit-rate 30k https://raw.githubusercontent.com/jaroslavmraz/ASCII-fun/main/live.txt
```

Animacia trva cca 25 sekund. `--limit-rate` urcuje rychlost: `20k` = pomalsie, `50k` = rychlejsie.
Bez neho sa cely subor vypise naraz a animaciu neuvidis. Koniec: `Ctrl+C`.

Donekonecna v PowerShelli:

```powershell
while ($true) { curl.exe -s --limit-rate 30k https://raw.githubusercontent.com/jaroslavmraz/ASCII-fun/main/live.txt }
```

### Futbal: gol do sibenice a jasajuce tribuny

```
curl.exe -s --limit-rate 30k https://raw.githubusercontent.com/jaroslavmraz/ASCII-fun/main/futbal.txt
```

(na macOS / Linux bez `.exe`)

Lokalne: macOS / Linux `./futbal.sh`, Windows dvojklik na `futbal.bat` (ovladanie rovnake ako pri bosorke).

### Generovanie

Subory pre curl sa generuju skriptom `render-live.sh` (spusti ho znova po uprave animacie):

```bash
./render-live.sh                            # bosorka.sh -> live.txt
./render-live.sh futbal.sh futbal.txt 320   # futbal.sh  -> futbal.txt
```

## macOS / Linux

```bash
chmod +x bosorka.sh futbal.sh
./bosorka.sh
./futbal.sh
```

Bezi aj na bash 3.2 (predvoleny na macOS).

## Windows

Daj `.ps1` a `.bat` subor do jedneho priecinka a dvojklikni na `.bat`:

- bosorka: `bosorka.bat` (rucne `powershell -NoProfile -ExecutionPolicy Bypass -File bosorka.ps1`)
- futbal: `futbal.bat` (rucne `powershell -NoProfile -ExecutionPolicy Bypass -File futbal.ps1`)

## Ovladanie

- `q` - koniec
- medzernik - pauza
