$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$out = @()
# Exact-case file list relative to root, forward slashes
$files = Get-ChildItem $root -Recurse -File | Where-Object { $_.FullName -notmatch '\\(\.git|\.kilo)\\' } |
  ForEach-Object { $_.FullName.Substring($root.Length + 1).Replace('\', '/') }
$set = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$files | ForEach-Object { [void]$set.Add($_) }
$referenced = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$web = Get-ChildItem "$root\*.html", "$root\*.css", "$root\*.js"
foreach ($p in $web) {
  $t = [IO.File]::ReadAllText($p.FullName, $utf8)
  $refs = [regex]::Matches($t, '(?:href|src)="([^"#?:]+)|url\(''?([^'')"]+)') | ForEach-Object { if ($_.Groups[1].Success) { $_.Groups[1].Value } else { $_.Groups[2].Value } }
  foreach ($r in $refs) {
    if ($r -in @('', 'data', 'http', 'https', 'mailto', 'tel')) { continue }
    [void]$referenced.Add($r)
    if (-not $set.Contains($r)) { $out += "CASE/MISSING $($p.Name) -> $r" }
  }
  if ($t -match 'file:///|localhost|127\.0\.0\.1|C:\\\\|\\assets') { $out += "LOCALPATH $($p.Name)" }
  if ($t -match '(?:href|src)="/[^/]') { $out += "ROOTPATH $($p.Name)" }
}
$out += "--- images (KB) ---"
Get-ChildItem "$root\assets\img" -File | Sort-Object Length -Descending | ForEach-Object {
  $rel = "assets/img/$($_.Name)"
  $used = if ($referenced.Contains($rel)) { '' } else { '  UNUSED' }
  $out += "{0,6} {1}{2}" -f [math]::Round($_.Length / 1KB), $_.Name, $used
}
$total = (Get-ChildItem "$root\assets\img" -File | Measure-Object Length -Sum).Sum
$out += "TOTAL images: $([math]::Round($total / 1MB, 1)) MB"
$out | Set-Content "$root\.kilo\predeploy-log.txt"
