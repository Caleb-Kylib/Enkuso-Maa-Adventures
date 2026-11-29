$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$d = "$root\.kilo\prev"; New-Item -ItemType Directory -Force -Path $d | Out-Null
$files = [ordered]@{
  'amboseli'   = 'Amboseli National Park and Mt. Kilimanjaro.jpg'
  'amboseli2'  = 'Elephants and mt kilimanjaro.jpg'
  'tsavo'      = 'Majestic red elephant of Tsavo East (5232098119).jpg'
  'samburu'    = 'The Reticulated Giraffe from Samburu.jpg'
  'nakuru'     = 'Rhinos on the move in Lake Nakuru National Park, Kenya.jpg'
  'olpejeta'   = 'Ceratotherium simum cottoni -Ol Pejeta Conservancy, Kenya.jpg'
  'hellsgate'  = "Hell's Gate Gorge 03.jpg"
  'nairobinp'  = 'A giraffe with a beautiful background of Nairobi City Skyline.jpg'
  'aberdare'   = 'Gura Giant Falls view from the top of Karuru Falls.jpg'
  'meru'       = 'Meru National Park, Kenya (31661036705).jpg'
  'ngare1'     = 'NgarendareWaterfall.jpg'
  'ngare2'     = 'Ngare Ndare Natural Waters.jpg'
  'thomson'    = 'Thomsons Falls.jpg'
  'fourteen'   = 'Fourteen Falls. 01.jpg'
  'bogoria'    = 'Flickr - Rainbirder - Born of Fire.jpg'
  'bogoria2'   = '200812 kenya-107 (3213939312).jpg'
  'magadi'     = 'Lake Magadi Kenya.jpg'
  'mtkenya'    = 'Mount Kenya Lenana Nelion Batian.jpg'
  'longonot'   = 'Mount Longonot in Kenya 01.jpg'
  'suswa'      = 'Mount Suswa, Kenya (31407364742).jpg'
  'marafa'     = 'Marafa. Hells Kitchen - panoramio.jpg'
  'kakamega'   = 'Kakamega Forest (2293443551).jpg'
}
$log = @()
foreach ($k in $files.Keys) {
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($files[$k].Replace(' ', '_')) + '?width=480'
  $r = ''
  for ($i = 1; $i -le 3; $i++) { $r = curl.exe -s -L -A $ua -o "$d\$k.jpg" -w '%{http_code} %{content_type}' $url; if ($r -like '200 image*') { break }; Start-Sleep -Seconds (5 * $i) }
  $log += "$k $r"
  Start-Sleep -Seconds 2
}
$log | Set-Content "$d\log.txt"
