$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$head = [IO.File]::ReadAllText("$root\.kilo\partials\head.html", $utf8)
$foot = [IO.File]::ReadAllText("$root\.kilo\partials\footer.html", $utf8)
$log = @()
foreach ($src in Get-ChildItem "$root\.kilo\pages\*.html") {
  $body = [IO.File]::ReadAllText($src.FullName, $utf8)
  $m = [regex]::Match($body, '<!--meta\s+title="([^"]*)"\s+desc="([^"]*)"\s+nav="([^"]*)"\s*-->')
  if (-not $m.Success) { $log += "SKIP $($src.Name): no meta"; continue }
  $page = $head.Replace('{{TITLE}}', $m.Groups[1].Value).Replace('{{DESC}}', $m.Groups[2].Value)
  $nav = $m.Groups[3].Value
  $page = [regex]::Replace($page, '\{\{NAV:(\w+)\}\}', { param($x) if ($x.Groups[1].Value -eq $nav) { ' aria-current="page"' } else { '' } })
  $content = $body.Substring($m.Index + $m.Length).TrimStart("`r", "`n")
  [IO.File]::WriteAllText("$root\$($src.Name)", $page + $content + $foot, $utf8)
  $log += "OK $($src.Name)"
}
$log | Set-Content "$root\.kilo\build-log.txt"
