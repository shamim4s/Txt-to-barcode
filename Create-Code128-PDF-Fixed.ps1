# Code 128 barcode PDF generator - pure PowerShell/.NET, no Python or modules.
$ErrorActionPreference = "Stop"
[System.Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::InvariantCulture

$dataFile = Join-Path $PSScriptRoot "data.txt"
$outputPdf = Join-Path $PSScriptRoot "barcodes.pdf"
if (!(Test-Path -LiteralPath $dataFile)) { throw "data.txt was not found beside this script." }

# Code 128 symbol patterns, symbol values 0..106.
$patterns = @(
"212222","222122","222221","121223","121322","131222","122213","122312","132212","221213",
"221312","231212","112232","122132","122231","113222","123122","123221","223211","221132",
"221231","213212","223112","312131","311222","321122","321221","312212","322112","322211",
"212123","212321","232121","111323","131123","131321","112313","132113","132311","211313",
"231113","231311","112133","112331","132131","113123","113321","133121","313121","211331",
"231131","213113","213311","213131","311123","311321","331121","312113","312311","332111",
"314111","221411","431111","111224","111422","121124","121421","141122","141221","112214",
"112412","122114","122411","142112","142211","241211","221114","413111","241112","134111",
"111242","121142","121241","114212","124112","124211","411212","421112","421211","212141",
"214121","412121","111143","111341","131141","114113","114311","411113","411311","113141",
"114131","311141","411131","211412","211214","211232","2331112"
)

function Get-Code128BValues([string]$value) {
    $list = [System.Collections.Generic.List[int]]::new()
    $list.Add(104) # Start B
    $sum = 104
    for ($i = 0; $i -lt $value.Length; $i++) {
        $n = [int][char]$value[$i]
        if ($n -lt 32 -or $n -gt 126) {
            throw "Value '$value' contains a character outside printable ASCII. Code 128 B supports ASCII 32-126."
        }
        $v = $n - 32
        $list.Add($v)
        $sum += $v * ($i + 1)
    }
    $list.Add($sum % 103)
    $list.Add(106) # Stop
    return $list.ToArray()
}
function Escape-PdfString([string]$s) {
    $s = $s.Replace('\','\\')
    $s = $s.Replace('(','\(')
    return $s.Replace(')','\)')
}

# Split tabs/newlines/spaces/commas/semicolons. Trim and discard empty entries.
$raw = [IO.File]::ReadAllText($dataFile)
$values = @([regex]::Split($raw.Trim(), '[\s,;]+') | Where-Object { $_.Length -gt 0 })
if ($values.Count -eq 0) { throw "No barcode values found in data.txt." }
Write-Host "Read $($values.Count) barcode value(s) from data.txt."

# A4 page dimensions in points.
$pw = 595.276; $ph = 841.890
$mx = 28.0; $mt = 28.0; $gx = 18.0; $gy = 8.0
$cols = 2; $labelW = ($pw - 2*$mx - $gx)/2
$labelH = 72.0; $rows = [math]::Floor(($ph - 2*$mt + $gy)/($labelH+$gy))
$perPage = $cols * $rows
$barH = 36.0; $moduleW = 0.78

$pageStreams = [System.Collections.Generic.List[string]]::new()
for ($page = 0; $page -lt [math]::Ceiling($values.Count / $perPage); $page++) {
    $sb = [Text.StringBuilder]::new()
    $first = $page * $perPage
    $last = [math]::Min($values.Count - 1, $first + $perPage - 1)

    for ($i = $first; $i -le $last; $i++) {
        $pos = $i - $first
        $col = $pos % $cols
        $row = [math]::Floor($pos / $cols)
        $x = $mx + $col * ($labelW + $gx)
        $top = $ph - $mt - $row * ($labelH + $gy)
        $y = $top - $labelH

        # Label border.
        [void]$sb.AppendLine(("0.82 G 0.4 w {0:F3} {1:F3} {2:F3} {3:F3} re S" -f $x,$y,$labelW,$labelH))

        $value = [string]$values[$i]
        $codes = Get-Code128BValues $value
        $all = ""
        foreach ($code in $codes) { $all += $patterns[$code] }
        $moduleCount = 0
        foreach ($ch in $all.ToCharArray()) { $moduleCount += [int]::Parse([string]$ch) }
        $scale = [math]::Min(1.0, ($labelW - 18.0) / ($moduleCount * $moduleW))
        $u = $moduleW * $scale
        $barcodeWidth = $moduleCount * $u
        $bx = $x + ($labelW - $barcodeWidth)/2
        $by = $y + 24.0

        $cursor = $bx
        $bar = $true
        foreach ($ch in $all.ToCharArray()) {
            $w = [int]::Parse([string]$ch) * $u
            if ($bar) {
                [void]$sb.AppendLine(("0 g {0:F3} {1:F3} {2:F3} {3:F3} re f" -f $cursor,$by,$w,$barH))
            }
            $cursor += $w
            $bar = -not $bar
        }

        # Center the human-readable value (digits use Helvetica at 10 pt, approx 5.56 pt each).
        $escaped = Escape-PdfString $value
        $approxTextW = $value.Length * 5.56
        $tx = $x + ($labelW - $approxTextW)/2
        $ty = $y + 9.0
        [void]$sb.AppendLine(("BT /F1 10 Tf 0 g 1 0 0 1 {0:F3} {1:F3} Tm ({2}) Tj ET" -f $tx,$ty,$escaped))
    }
    $pageStreams.Add($sb.ToString())
}

# Assemble PDF objects and a byte-accurate cross-reference table.
$objects = [System.Collections.Generic.List[string]]::new()
$objects.Add('<< /Type /Catalog /Pages 2 0 R >>')
$kids = [System.Collections.Generic.List[string]]::new()
for ($i=0; $i -lt $pageStreams.Count; $i++) { $kids.Add("$((4 + 2 * $i)) 0 R") }
$objects.Add("<< /Type /Pages /Kids [$($kids -join ' ')] /Count $($pageStreams.Count) >>")
$objects.Add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>')

for ($i=0; $i -lt $pageStreams.Count; $i++) {
    $pageObj = 4 + 2*$i
    $streamObj = $pageObj + 1
    $stream = $pageStreams[$i]
    $streamBytes = [Text.Encoding]::ASCII.GetBytes($stream)
    $objects.Add("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 $pw $ph] /Resources << /Font << /F1 3 0 R >> >> /Contents $streamObj 0 R >>")
    $objects.Add("<< /Length $($streamBytes.Length) >>`nstream`n$stream`nendstream")
}

$ms = [IO.MemoryStream]::new()
$enc = [Text.Encoding]::ASCII
$header = $enc.GetBytes("%PDF-1.4`n")
$ms.Write($header,0,$header.Length)
$offsets = [System.Collections.Generic.List[long]]::new()
for ($i=0; $i -lt $objects.Count; $i++) {
    $offsets.Add($ms.Position)
    $objBytes = $enc.GetBytes("$($i+1) 0 obj`n$($objects[$i])`nendobj`n")
    $ms.Write($objBytes,0,$objBytes.Length)
}
$xrefPos = $ms.Position
$xref = "xref`n0 $($objects.Count+1)`n0000000000 65535 f `n"
foreach ($offset in $offsets) { $xref += ("{0:D10} 00000 n `n" -f $offset) }
$xref += "trailer`n<< /Size $($objects.Count+1) /Root 1 0 R >>`nstartxref`n$xrefPos`n%%EOF`n"
$xrefBytes = $enc.GetBytes($xref)
$ms.Write($xrefBytes,0,$xrefBytes.Length)
[IO.File]::WriteAllBytes($outputPdf,$ms.ToArray())
$ms.Dispose()

Write-Host "SUCCESS: Created $outputPdf with $($values.Count) barcode(s)." -ForegroundColor Green
Write-Host "The barcode bars are vector shapes; the numbers are selectable PDF text."
