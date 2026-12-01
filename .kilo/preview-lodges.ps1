$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$d = "$root\.kilo\prev"; New-Item -ItemType Directory -Force -Path $d | Out-Null
$files = [ordered]@{
  'kee9'    = 'Keekorok 2013 - panoramio (9).jpg'
  'kee10'   = 'Keekorok 2013 - panoramio (10).jpg'
  'kee13'   = 'Keekorok 2013 - panoramio (13).jpg'
  'kee15'   = 'Keekorok 2013 - panoramio (15).jpg'
  'gov1'    = 'Little Governors Camp (Masai Mara) - 52503778842.jpg'
  'gov2'    = 'Little Governors Camp (Masai Mara) - 52504271731.jpg'
  'gov3'    = 'Little Governors Camp (Masai Mara) - 52504746065.jpg'
  'gov4'    = 'Little Governors Camp (Masai Mara) - 52504826953.jpg'
  'ilmoran' = 'Il Moran Camp, Masai Mara (52448186518).jpg'
  'angama'  = 'Angama Mara 2018 086.jpg'
  'dook'    = 'Dook 0359.jpg'
  'olmoran' = 'Ol Moran Tented Camp (7512978230).jpg'
  'serena?' = 'Masai Mara National Reserve - 52493638700.jpg'
  'mara1'   = 'Mara June 2019 -3 (48298706326).jpg'
}
$log = @()
foreach ($k in $files.Keys) {
  $name = $k.Replace('?','')
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($files[$k].Replace(' ', '_')) + '?width=480'
  $r = ''
  for ($i = 1; $i -le 3; $i++) { $r = curl.exe -s -L -A $ua -o "$d\l-$name.jpg" -w '%{http_code} %{content_type}' $url; if ($r -like '200 image*') { break }; Start-Sleep -Seconds (5 * $i) }
  $log += "$name $r"
  Start-Sleep -Seconds 2
}
$log | Set-Content "$d\log-lodges.txt"
