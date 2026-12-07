$root = 'c:\Users\HP\Downloads\maa adventures'
$base = 'http://localhost:4173'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$urls = New-Object System.Collections.Generic.HashSet[string]
foreach ($p in Get-ChildItem "$root\*.html") {
  [void]$urls.Add("/$($p.Name)")
  $t = [IO.File]::ReadAllText($p.FullName, $utf8)
  foreach ($m in [regex]::Matches($t, '(?:href|src)="/?((?:assets/[^"]+)|[a-z0-9-]+\.(?:css|js|txt|json))"')) { [void]$urls.Add('/' + $m.Groups[1].Value) }
}
$bad = @(); $ok = 0
foreach ($u in $urls) {
  $code = curl.exe -s -o NUL -w '%{http_code}' "$base$u"
  if ($code -eq '200' -or $code -eq '304') { $ok++ } else { $bad += "$code $u" }
}
$out = @("checked=$($urls.Count) ok=$ok") + $bad
$out | Set-Content "$root\.kilo\http-log.txt"
