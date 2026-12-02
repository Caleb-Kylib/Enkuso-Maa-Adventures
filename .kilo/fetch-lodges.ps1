$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$out = "$root\assets\img"
$files = @(
  @('stay-angama-deck.jpg', 'Angama Mara 2018 086.jpg', 1500),
  @('stay-angama.jpg', 'Dook 0359.jpg', 1200),
  @('stay-keekorok.jpg', 'Keekorok 2013 - panoramio (10).jpg', 1200),
  @('stay-keekorok-pool.jpg', 'Keekorok 2013 - panoramio (9).jpg', 1200),
  @('stay-ilmoran-tent.jpg', 'Il Moran Camp, Masai Mara (52448186518).jpg', 1200),
  @('stay-little-governors.jpg', 'Little Governors Camp (Masai Mara) - 52504271731.jpg', 1200),
  @('stay-governors-deck.jpg', 'Little Governors Camp (Masai Mara) - 52504746065.jpg', 1200),
  @('stay-hilltop-lodge.jpg', 'Masai Mara National Reserve - 52493638700.jpg', 1200)
)
$log = @()
foreach ($f in $files) {
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($f[1].Replace(' ', '_')) + '?width=' + $f[2]
  $r = ''
  for ($i = 1; $i -le 4; $i++) { $r = curl.exe -s -L -A $ua -o "$out\$($f[0])" -w '%{http_code} %{content_type}' $url; if ($r -like '200 image*') { break }; Start-Sleep -Seconds (6 * $i) }
  $log += "$($f[0]) $r $((Get-Item "$out\$($f[0])").Length)"
  Start-Sleep -Seconds 2
}
$log | Set-Content "$root\.kilo\lodge-log.txt"
