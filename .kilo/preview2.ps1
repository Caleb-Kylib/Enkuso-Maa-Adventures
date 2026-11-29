$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$d = "$root\.kilo\prev"
$files = [ordered]@{
  'magadi2'   = 'Lake Magadi Horizon.jpg'
  'magadi3'   = 'Lake magadi hot sunlight.jpg'
  'longonot2' = 'Mount Longonot in Kenya 05.jpg'
  'longonot3' = 'Mount Longonot in Kenya 07.jpg'
  'longonot4' = 'Mount Longonot crater.jpg'
  'samburu2'  = 'Reticulated giraffe bending over to eat in Samburu National Reserve, Kenya.jpg'
  'hells2'    = "Hell's Gate Gorge (2293412387).jpg"
  'hells3'    = 'Gorge, Hell''s Gate National Park - panoramio.jpg'
}
$log = @()
foreach ($k in $files.Keys) {
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($files[$k].Replace(' ', '_')) + '?width=480'
  $r = ''
  for ($i = 1; $i -le 3; $i++) { $r = curl.exe -s -L -A $ua -o "$d\$k.jpg" -w '%{http_code} %{content_type}' $url; if ($r -like '200 image*') { break }; Start-Sleep -Seconds (5 * $i) }
  $log += "$k $r"
  Start-Sleep -Seconds 2
}
$log | Set-Content "$d\log2.txt"
