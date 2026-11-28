# futbal.ps1 - ASCII animacia: hrac s cislom 11 sa rozbehne, kopne loptu do sibenice,
# brankar skoci na zlu stranu, sietka sa trasie a tribuny jasaju.
# Spustenie:  dvojklik na futbal.bat
#        alebo: powershell -NoProfile -ExecutionPolicy Bypass -File futbal.ps1
# Ovladanie:  q = koniec, medzernik = pauza

param([int]$Frames = 0)   # volitelne: pocet snimok (0 = donekonecna)

# --- zapnutie ANSI farieb v klasickej konzole Windows ------------------------
$sig = @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int n);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);
'@
if ($env:OS -eq 'Windows_NT') {
    try {
        if (-not ('Futbal.Vt' -as [type])) { Add-Type -MemberDefinition $sig -Name Vt -Namespace Futbal -ErrorAction Stop }
        $h = [Futbal.Vt]::GetStdHandle(-11)
        $m = [uint32]0
        if ([Futbal.Vt]::GetConsoleMode($h, [ref]$m)) { [void][Futbal.Vt]::SetConsoleMode($h, ($m -bor 4)) }
    } catch {}
}

$E   = [char]27
$RST = "$E[0m"; $RED = "$E[1;31m"; $GRN = "$E[32m"; $YEL = "$E[1;33m"; $WHT = "$E[1;97m"
$GRY = "$E[90m"; $CYN = "$E[1;36m"; $MAG = "$E[1;35m"
$CROWDC = @($RED, $WHT, $CYN, $YEL)

$interactive = $true
try { $interactive = -not [Console]::IsOutputRedirected -and -not [Console]::IsInputRedirected } catch { $interactive = $false }

$cols = 80; $rows = 24
try { $cols = [Console]::WindowWidth; $rows = [Console]::WindowHeight } catch {}
$W = [Math]::Min($cols - 1, 90)
$H = 20
if ($W -lt 60 -or $rows -lt 22) { Write-Host "Okno je prilis male (treba aspon 61x22)."; exit 1 }

# --- rozlozenie sceny ----------------------------------------------------------
$GT = 11; $G = 17; $GX = $W - 15; $CYC = 160

$RUN_A = @('  O  ', ' /#\ ', '  #  ', ' / \ ')
$RUN_B = @('  O  ', ' \#/ ', '  #  ', '  |\ ')
$KICK  = @('  O  ', ' /#\ ', '  #\ ', ' /  \_')
$STAND = @('  O  ', ' /#\ ', '  #  ', ' / \ ')
$CELEB = @(' \O/ ', '  #  ', '  #  ', ' / \ ')
$KEEP  = @(' O ', '/H\', '/ \')
$BANNER = @(
    '  %%%%%    %%%%%   %%        %%',
    ' %%       %%   %%  %%        %%',
    ' %%  %%%  %%   %%  %%        %%',
    ' %%   %%  %%   %%  %%          ',
    '  %%%%%    %%%%%   %%%%%%%   %%'
)
$NET_A = ':.:.:.:.:.:'
$NET_B = '.:.:.:.:.:.'

$PX0 = 2; $PXK = 25; $BX0 = $PXK + 5
$TX = $GX + 3; $TY = $GT + 1; $NF = 22

$GRASS1 = '"' * $W
$GRASS2 = (",'" * $W).Substring(0, $W)
$TOP    = '_' * $W
$RAIL   = ('|_____' * ($W)).Substring(0, $W)

$rnd = New-Object System.Random
$NC = 30
$script:CX = New-Object int[] $NC
$script:CY = New-Object int[] $NC
for ($i = 0; $i -lt $NC; $i++) { $script:CX[$i] = $rnd.Next($W); $script:CY[$i] = 6 + $rnd.Next(5) }
$CC = '*+*.+'

$script:L = New-Object 'char[][]' $H

function Div([int]$a, [int]$b) { return [int][Math]::Floor($a / $b) }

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

function Sprite([int]$y, [int]$x, [string[]]$rows) {
    for ($i = 0; $i -lt $rows.Count; $i++) { Put ($y + $i) $x ($rows[$i]) $true }
}

function ColorField([string]$l) {
    $l = $l.Replace('#', "$RED#$RST").Replace('H', "$GRN" + 'H' + "$RST").Replace('@', "$WHT@$RST")
    $l = $l.Replace('%', "$YEL%$RST").Replace(':', "$GRY" + ':' + "$RST").Replace('*', "$MAG*$RST")
    return $l.Replace('+', "$CYN+$RST").Replace('!', "$YEL!$RST")
}

function Frame([int]$tt) {
    $t = $tt % $CYC
    for ($y = 0; $y -lt $H; $y++) { $script:L[$y] = (' ' * $W).ToCharArray() }
    $goal = ($t -ge 68)

    # tribuna
    Put 0 0 $TOP $false
    for ($y = 1; $y -le 4; $y++) {
        for ($x = ($y % 2); $x -lt ($W - 2); $x += 3) {
            if ($goal) {
                if ((((Div $x 3) + $y + (Div $t 2)) % 2) -eq 0) { $s = '\o/' } else { $s = '_o_' }
            } else {
                if ((($x * 7 + $y * 13 + (Div $t 6)) % 17) -eq 0) { $s = '\o ' } else { $s = ' o ' }
            }
            Put $y $x $s $true
        }
    }
    Put 5 0 $RAIL $false

    # branka a sietka
    Put $GT $GX '+-----------+' $false
    for ($y = $GT + 1; $y -le $G; $y++) {
        if ($goal -and $t -lt 100 -and (($t + $y) % 2) -eq 0) { $row = $NET_B }
        elseif (($y % 2) -eq 0) { $row = $NET_A } else { $row = $NET_B }
        Put $y $GX ('|' + $row + '|') $false
    }

    # brankar
    if ($t -lt 52) { Sprite ($G - 2) ($GX + 5 + ((Div $t 8) % 2)) $KEEP }
    else { Put $G ($GX + 4) 'O=HH=<' $false }

    # hrac
    if ($t -lt 40) {
        $px = $PX0 + (Div ($t * ($PXK - $PX0)) 40)
        if (((Div $t 3) % 2) -eq 0) { Sprite ($G - 3) $px $RUN_A } else { Sprite ($G - 3) $px $RUN_B }
    } elseif ($t -lt 50) {
        Sprite ($G - 3) $PXK $KICK
    } elseif ($t -lt 68) {
        Sprite ($G - 3) $PXK $STAND
    } else {
        if ($t -lt 90) { $px = $PXK + (Div (($t - 68) * 15) 22) } else { $px = $PXK + 15 }
        if ($t -lt 90) {
            if (((Div $t 3) % 2) -eq 0) { Sprite ($G - 3) $px $RUN_A } else { Sprite ($G - 3) $px $RUN_B }
        } else {
            Sprite ($G - 3 - ((Div $t 3) % 2)) $px $CELEB
        }
    }

    # lopta
    if ($t -lt 44) { $bx = $BX0; $by = $G }
    elseif ($t -lt (44 + $NF)) {
        $f = $t - 44
        $bx = $BX0 + (Div (($TX - $BX0) * $f) $NF)
        $by = $G + (Div (($TY - $G) * $f) $NF) - (Div (4 * 5 * $f * ($NF - $f)) ($NF * $NF))
    } elseif ($t -lt (44 + $NF + 6)) {
        $f = $t - 44 - $NF
        $bx = $TX + (Div ($f * 7) 6); $by = $TY + $f
    } else { $bx = $TX + 7; $by = $G }
    Put $by $bx '@' $false
    if ($t -ge 43 -and $t -lt 48) { Put ($G - 4) ($BX0 - 1) 'BUM!' $true }

    # gol: napis a konfety
    if ($goal) {
        if (((Div $t 3) % 3) -ne 0) {
            $x = (Div ($W - $BANNER[0].Length) 2) - 8
            for ($i = 0; $i -lt $BANNER.Count; $i++) { Put (6 + $i) $x ($BANNER[$i]) $true }
        }
        for ($i = 0; $i -lt $NC; $i++) {
            if (($t % 2) -eq 0) {
                $script:CY[$i] += 1
                $script:CX[$i] += $rnd.Next(3) - 1
                if ($script:CY[$i] -gt $G) { $script:CY[$i] = 6; $script:CX[$i] = $rnd.Next($W) }
            }
            Put ($script:CY[$i]) ($script:CX[$i]) ([string]$CC[$i % $CC.Length]) $true
        }
    } else {
        for ($i = 0; $i -lt $NC; $i++) { $script:CY[$i] = 6 + $rnd.Next(5) }
    }

    # travnik
    Put 18 0 $GRASS1 $false
    Put 19 0 $GRASS2 $false

    # vykreslenie naraz
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append("$E[H")
    for ($y = 0; $y -lt $H; $y++) {
        $line = -join $script:L[$y]
        if ($y -eq 0 -or $y -eq 5) { [void]$sb.Append("$GRY$line$RST") }
        elseif ($y -le 4) {
            $base = $CROWDC[$y - 1]
            if ($goal -and $t -lt 80 -and ($t % 2) -eq 0) { $base = $WHT }
            [void]$sb.Append("$base$line$RST")
        }
        elseif ($y -ge 18) { [void]$sb.Append("$GRN$line$RST") }
        else { [void]$sb.Append((ColorField $line)) }
        [void]$sb.Append("$E[K`n")
    }
    [void]$sb.Append("$GRY q = koniec, medzernik = pauza$RST$E[K")
    [Console]::Write($sb.ToString())
}

# --- hlavna slucka -------------------------------------------------------------
[Console]::Write("$E[?1049h$E[2J")
try { [Console]::CursorVisible = $false } catch {}
try {
    $t = 0; $run = $true; $n = 0; $quit = $false
    while (-not $quit) {
        if ($interactive) {
            while ([Console]::KeyAvailable) {
                $key = [Console]::ReadKey($true)
                if ($key.KeyChar -eq 'q' -or $key.KeyChar -eq 'Q') { $quit = $true; break }
                if ($key.Key -eq [ConsoleKey]::Spacebar) { $run = -not $run }
            }
            if ($quit) { break }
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
