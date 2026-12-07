# Re-encode large JPEGs: max 1600px wide, quality 80. Originals kept in .kilo\img-originals.
Add-Type -AssemblyName System.Drawing
$root = 'c:\Users\HP\Downloads\maa adventures'
$img = "$root\assets\img"
$bak = "$root\.kilo\img-originals"
New-Item -ItemType Directory -Force -Path $bak | Out-Null
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'
$params = New-Object System.Drawing.Imaging.EncoderParameters(1)
$params.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]80)
$maxW = 1600
$log = @()
foreach ($f in Get-ChildItem $img -File -Include *.jpg, *.jpeg -Recurse) {
  if ($f.Length -lt 200KB) { continue }
  if (-not (Test-Path "$bak\$($f.Name)")) { Copy-Item $f.FullName "$bak\$($f.Name)" }
  $src = [System.Drawing.Image]::FromFile("$bak\$($f.Name)")
  # honour EXIF orientation
  if ($src.PropertyIdList -contains 0x0112) {
    $o = $src.GetPropertyItem(0x0112).Value[0]
    switch ($o) { 3 { $src.RotateFlip('Rotate180FlipNone') } 6 { $src.RotateFlip('Rotate90FlipNone') } 8 { $src.RotateFlip('Rotate270FlipNone') } }
  }
  $w = $src.Width; $h = $src.Height
  if ($w -gt $maxW) { $h = [int]($h * $maxW / $w); $w = $maxW }
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'HighQuality'; $g.PixelOffsetMode = 'HighQuality'
  $g.DrawImage($src, 0, 0, $w, $h)
  $tmp = "$($f.FullName).tmp"
  $bmp.Save($tmp, $codec, $params)
  $g.Dispose(); $bmp.Dispose(); $src.Dispose()
  $newLen = (Get-Item $tmp).Length
  $orig = (Get-Item "$bak\$($f.Name)").Length
  if ($newLen -lt $orig) { Move-Item $tmp $f.FullName -Force; $log += "{0,-28} {1,5} KB -> {2,5} KB  ({3}x{4})" -f $f.Name, [math]::Round($orig/1KB), [math]::Round($newLen/1KB), $w, $h }
  else { Remove-Item $tmp; $log += "$($f.Name) kept" }
}
$total = (Get-ChildItem $img -File | Measure-Object Length -Sum).Sum
$log += "TOTAL now: $([math]::Round($total / 1MB, 1)) MB"
$log | Set-Content "$root\.kilo\optimize-log.txt"
