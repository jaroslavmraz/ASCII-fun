# bosorka.ps1 - ASCII animacia: bosorka s mackou leti na metle nad nocnym mestom.
# Spustenie:  dvojklik na bosorka.bat
#        alebo: powershell -NoProfile -ExecutionPolicy Bypass -File bosorka.ps1
# Ovladanie:  q = koniec, medzernik = pauza
# Funguje vo Windows PowerShell 5.1 aj PowerShell 7, v klasickej konzole aj vo Windows Terminal.

param([int]$Frames = 0)   # volitelne: pocet snimok (0 = donekonecna)

# --- zapnutie ANSI farieb v klasickej konzole Windows ------------------------
$sig = @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);
'@
if ($env:OS -eq 'Windows_NT') {
    try {
        Add-Type -MemberDefinition $sig -Name Vt -Namespace Bosorka -ErrorAction Stop
        $h = [Bosorka.Vt]::GetStdHandle(-11)
        $m = [uint32]0
        if ([Bosorka.Vt]::GetConsoleMode($h, [ref]$m)) { [void][Bosorka.Vt]::SetConsoleMode($h, ($m -bor 4)) }
    } catch {}
}

$E   = [char]27
$RST = "$E[0m"; $YEL = "$E[1;33m"; $AMB = "$E[33m"; $MAG = "$E[35m"; $GRY = "$E[90m"; $CYN = "$E[36m"

$interactive = $true
try { $interactive = -not [Console]::IsOutputRedirected -and -not [Console]::IsInputRedirected } catch { $interactive = $false }

$cols = 80; $rows = 24
try { $cols = [Console]::WindowWidth; $rows = [Console]::WindowHeight } catch {}
$W = [Math]::Min($cols - 1, 90)
$H = [Math]::Min($rows - 1, 22)
if ($W -lt 40 -or $H -lt 16) { Write-Host "Okno je prilis male (treba aspon 41x17)."; exit 1 }

# --- postavy -----------------------------------------------------------------
$S = @(
    '            /\',
    '           /  \',
    '          /____\',
    '  /\_/\   ( ^_^)',
    ' ( o.o )___/##\___',
    ' {{{{{============>',
    '           /  \'
)
$MOON = @(
    "   _.._",
    " .'    '.",
    "(  ()    )",
    " '._  _.'",
    "    ''"
)
$BOB = @(0, 1, 2, 2, 1, 0, -1, -2, -2, -1)
$TRB = @(0, 0, 1, 1, 0, 0, -1, -1)
$TRC = "*+.'.*+"
$TW  = "..+*+. ..  "

$R1 = '      _      |^|          /\          _      '
$R2 = '   __| |__   | |   ___   /  \   __   | |     '
$R3 = '__|  o  o |__|o|__|o o|_/ o  \_|oo|__|o|_____'
$CL = $R1.Length
$C1 = ''; $C2 = ''; $C3 = ''
while ($C1.Length -lt ($W + $CL)) { $C1 += $R1; $C2 += $R2; $C3 += $R3 }

$SKY = $H - 3
$rnd = New-Object System.Random

$NS = [int][Math]::Floor($W * 2 / 5)
$SX = @(); $SY = @(); $SP = @()
for ($i = 0; $i -lt $NS; $i++) {
    $SX += $rnd.Next($W); $SY += $rnd.Next($SKY - 3); $SP += $rnd.Next($TW.Length)
}

$NB = 3
$BX = @(0, 0, 0); $BY = @(0, 0, 0); $BP = @(0, 0, 0)
for ($i = 0; $i -lt $NB; $i++) {
    $BX[$i] = [int][Math]::Floor($W / 3) + $i * [int][Math]::Floor($W / 4)
    $BY[$i] = 2 + $rnd.Next($SKY - 6)
    $BP[$i] = $rnd.Next(10)
}

$script:SH = 0; $script:SHX = 0; $script:SHY = 0
$script:L = New-Object 'char[][]' $H

function Div([int]$a, [int]$b) { return [int][Math]::Floor($a / $b) }

# vlozi text do riadku; $tr = $true => medzery su priehladne
function Put([int]$y, [int]$x, [string]$s, [bool]$tr) {
    if ($y -lt 0 -or $y -ge $script:H) { return }
    $row = $script:L[$y]
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]
        if ($tr -and $c -eq ' ') { continue }
        $xx = $x + $i
        if ($xx -lt 0 -or $xx -ge $script:W) { continue }
        $row[$xx] = $c
    }
}

function ColorSky([string]$l) {
    $l = $l.Replace('*', "$YEL*$RST").Replace('+', "$YEL+$RST").Replace('#', "$MAG#$RST")
    $l = $l.Replace('{', "$AMB{$RST").Replace('=', "$AMB=$RST").Replace('>', "$AMB>$RST")
    return $l.Replace('v', "$CYN" + 'v' + "$RST")
}
function ColorCity([string]$l) {
    return "$GRY" + $l.Replace('o', "$YEL" + 'o' + "$GRY") + "$RST"
}

function Frame([int]$t) {
    for ($y = 0; $y -lt $H; $y++) { $script:L[$y] = (' ' * $W).ToCharArray() }

    # hviezdy
    for ($i = 0; $i -lt $NS; $i++) {
        $c = [string]$TW[($SP[$i] + (Div $t 3)) % $TW.Length]
        Put ($SY[$i]) ($SX[$i]) $c $true
    }

    # mesiac
    for ($i = 0; $i -lt $MOON.Count; $i++) { Put (1 + $i) ($W - 14) ($MOON[$i]) $false }

    # padajuca hviezda
    if ($script:SH -eq 0 -and $rnd.Next(120) -eq 0) {
        $script:SH = 1; $script:SHX = (Div $W 3) + $rnd.Next((Div $W 2)); $script:SHY = 0
    }
    if ($script:SH -eq 1) {
        Put $script:SHY $script:SHX '*---' $true
        $script:SHX -= 3
        if ($t % 2 -eq 0) { $script:SHY += 1 }
        if ($script:SHX -lt -5 -or $script:SHY -gt ($SKY - 6)) { $script:SH = 0 }
    }

    # netopiere
    for ($i = 0; $i -lt $NB; $i++) {
        if ($t % 2 -eq 0) { $script:BX[$i] -= 1 }
        if ($script:BX[$i] -lt -4) { $script:BX[$i] = $W + $rnd.Next(15); $script:BY[$i] = 2 + $rnd.Next($SKY - 6) }
        $ph = (Div $t 2) + $BP[$i]
        $by = $script:BY[$i] + $TRB[$ph % 8]
        $bx = $script:BX[$i]
        if ($ph % 2 -eq 0) { Put $by $bx '^v^' $true } else { Put $by $bx '-v-' $true }
    }

    # bosorka + macka
    $sx = ((Div ($t * 2) 3) % ($W + 34)) - 24
    $sy = 3 + $BOB[(Div $t 3) % 10]
    for ($k = 1; $k -le 7; $k++) {
        $ty = $sy + 5 + $TRB[($t + 80 - $k) % 8]
        Put $ty ($sx + 1 - $k * 2) ([string]$TRC[($k + $t) % $TRC.Length]) $true
    }
    for ($i = 0; $i -lt $S.Count; $i++) {
        $row = $S[$i]
        if ($i -eq 3 -and ($t % 45) -lt 3) { $row = '  /\_/\   ( -_-)' }
        if ($i -eq 4 -and (Div $t 4) % 2 -eq 0) { $row = '~( o.o )___/##\___' }
        Put ($sy + $i) $sx $row $true
    }

    # mesto
    $off = (Div $t 3) % $CL
    Put ($H - 3) 0 ($C1.Substring($off, $W)) $false
    Put ($H - 2) 0 ($C2.Substring($off, $W)) $false
    Put ($H - 1) 0 ($C3.Substring($off, $W)) $false

    # vykreslenie naraz (bez blikania)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append("$E[H")
    for ($y = 0; $y -lt $H; $y++) {
        $line = -join $script:L[$y]
        if ($y -lt $SKY) { [void]$sb.Append((ColorSky $line)) } else { [void]$sb.Append((ColorCity $line)) }
        [void]$sb.Append("$E[K`n")
    }
    [void]$sb.Append("$GRY q = koniec, medzernik = pauza$RST$E[K")
    [Console]::Write($sb.ToString())
}

# --- hlavna slucka -------------------------------------------------------------
[Console]::Write("$E[?1049h$E[2J")
try { [Console]::CursorVisible = $false } catch {}
try {
    $t = 0; $run = $true; $n = 0
    while ($true) {
        if ($interactive) {
            while ([Console]::KeyAvailable) {
                $key = [Console]::ReadKey($true)
                if ($key.KeyChar -eq 'q' -or $key.KeyChar -eq 'Q') { $n = -1; break }
                if ($key.Key -eq [ConsoleKey]::Spacebar) { $run = -not $run }
            }
            if ($n -lt 0) { break }
        }
        if ($run) { Frame $t; $t++ }
        $n++
        if ($Frames -gt 0 -and $n -ge $Frames) { break }
        Start-Sleep -Milliseconds 80
    }
}
finally {
    [Console]::Write("$RST$E[?1049l")
    try { [Console]::CursorVisible = $true } catch {}
}
