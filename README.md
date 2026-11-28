# ascii-fun

Terminalova ASCII animacia: bosorka s mackou leti na metle nad nocnym mestom.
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

`live.txt` sa generuje skriptom `./render-live.sh` (spusti ho znova po uprave `bosorka.sh`).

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
