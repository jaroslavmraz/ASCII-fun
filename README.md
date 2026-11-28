# ascii-fun

Terminalove ASCII animacie: bosorka s mackou na metle a futbalovy gol s jasajucimi tribunami.
Su v nej aj netopiere, padajuce hviezdy, blikajuce hviezdy a posuvajuce sa mesto.

## Live cez curl (bez stiahnutia)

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

Lokalne: `./futbal.sh` (macOS / Linux, ovladanie rovnake ako pri bosorke).

### Generovanie

Subory pre curl sa generuju skriptom `render-live.sh` (spusti ho znova po uprave animacie):

```bash
./render-live.sh                            # bosorka.sh -> live.txt
./render-live.sh futbal.sh futbal.txt 320   # futbal.sh  -> futbal.txt
```

## macOS / Linux

```bash
chmod +x bosorka.sh
./bosorka.sh
```

Bezi aj na bash 3.2 (predvoleny na macOS).

## Windows

Daj `bosorka.ps1` a `bosorka.bat` do jedneho priecinka a dvojklikni na `bosorka.bat`.
Rucne: `powershell -NoProfile -ExecutionPolicy Bypass -File bosorka.ps1`

## Ovladanie

- `q` - koniec
- medzernik - pauza
