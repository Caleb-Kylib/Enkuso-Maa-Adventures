$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pages = Get-ChildItem "$root\*.html" | Where-Object { (Get-Content $_.FullName -Raw) -match 'class="site-header"' }
$names = New-Object System.Collections.Generic.HashSet[string]
foreach ($p in $pages) {
  $t = [IO.File]::ReadAllText($p.FullName, $utf8)
  foreach ($m in [regex]::Matches($t, '<span class="icon[^"]*"[^>]*>([a-z0-9_]+)</span>')) { [void]$names.Add($m.Groups[1].Value) }
}
foreach ($extra in 'close','menu') { [void]$names.Add($extra) }
$list = ($names | Sort-Object { $_ } -Culture 'en-US' -CaseSensitive) -join ','
$sorted = [string[]]($names | ForEach-Object { $_ }); [Array]::Sort($sorted, [StringComparer]::Ordinal); $list = $sorted -join ','
$count = 0
foreach ($p in $pages) {
  $t = [IO.File]::ReadAllText($p.FullName, $utf8)
  $new = [regex]::Replace($t, 'icon_names=[^&"]*', "icon_names=$list")
  if ($new -ne $t) { [IO.File]::WriteAllText($p.FullName, $new, $utf8); $count++ }
}
"pages=$($pages.Count) updated=$count icons=$($sorted.Count)`n$list" | Set-Content "$root\.kilo\icons-log.txt"
