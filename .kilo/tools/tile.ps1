param([string]$Name, [int]$Strip = 2400, [int]$Cols = 5, [int]$Start = 0)
Add-Type -AssemblyName System.Drawing
$dir = Join-Path $PSScriptRoot 'shots'
$src = [System.Drawing.Image]::FromFile((Join-Path $dir "$Name.png"))
$w = $src.Width; $gap = 16
$n = [Math]::Min($Cols, [Math]::Ceiling(($src.Height - $Start) / $Strip))
$out = New-Object System.Drawing.Bitmap(($w + $gap) * $n, $Strip)
$g = [System.Drawing.Graphics]::FromImage($out); $g.Clear([System.Drawing.Color]::FromArgb(40, 40, 40))
for ($i = 0; $i -lt $n; $i++) {
  $y = $Start + $i * $Strip; $h = [Math]::Min($Strip, $src.Height - $y)
  $g.DrawImage($src, (New-Object System.Drawing.Rectangle(($i * ($w + $gap)), 0, $w, $h)), (New-Object System.Drawing.Rectangle(0, $y, $w, $h)), 'Pixel')
}
$path = Join-Path $dir "$Name-tile-$Start.png"
$out.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $out.Dispose(); $src.Dispose()
"$path covers $Start..$($Start + $n * $Strip)"
