$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$out = @()
$pages = Get-ChildItem "$root\*.html"
foreach ($p in $pages) {
  $t = [IO.File]::ReadAllText($p.FullName, $utf8)
  $ids = @([regex]::Matches($t, '\sid="([^"]+)"') | ForEach-Object { $_.Groups[1].Value })
  foreach ($m in [regex]::Matches($t, '(?:href|src)="([^"#?:]+\.(?:html|jpg|jpeg|png|css|js))(?:\?[^"#]*)?(#[^"]*)?"')) {
    $f = $m.Groups[1].Value
    if (-not (Test-Path (Join-Path $root $f))) { $out += "MISSING $($p.Name) -> $f" }
    elseif ($m.Groups[2].Success -and $f -like '*.html') {
      $frag = $m.Groups[2].Value.Substring(1)
      $tt = [IO.File]::ReadAllText((Join-Path $root $f), $utf8)
      if ($tt -notmatch "\sid=""$([regex]::Escape($frag))""") { $out += "BADANCHOR $($p.Name) -> $f#$frag" }
    }
  }
  foreach ($m in [regex]::Matches($t, 'href="#([^"]+)"')) {
    if ($ids -notcontains $m.Groups[1].Value) { $out += "BADLOCAL $($p.Name) -> #$($m.Groups[1].Value)" }
  }
  $dup = $ids | Group-Object | Where-Object Count -gt 1
  foreach ($d in $dup) { $out += "DUPID $($p.Name) $($d.Name)" }
  if ($t -match '\u00C2|\u00E2\u20AC') { $out += "MOJIBAKE $($p.Name)" }
  if ($t -match '__ICONS__|\{\{') { $out += "PLACEHOLDER $($p.Name)" }
  foreach ($m in [regex]::Matches($t, '<img(?![^>]*\salt=)[^>]*>')) { $out += "NOALT $($p.Name)" }
  $opens = ([regex]::Matches($t, '<(section|div|article|main|ul|ol|li|a|details|table|form)[\s>]')).Count
  $closes = ([regex]::Matches($t, '</(section|div|article|main|ul|ol|li|a|details|table|form)>')).Count
  if ($opens -ne $closes -and $t -match 'site-header') { $out += "BALANCE $($p.Name) open=$opens close=$closes" }
}
if (-not $out) { $out = @('ALL CLEAN') }
$out | Set-Content "$root\.kilo\verify-log.txt"
