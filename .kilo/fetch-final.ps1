$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$out = "$root\assets\img"
$files = @(
  @('park-amboseli.jpg', 'Amboseli National Park and Mt. Kilimanjaro.jpg', 1800),
  @('park-tsavo.jpg', 'Majestic red elephant of Tsavo East (5232098119).jpg', 1200),
  @('park-samburu.jpg', 'Reticulated giraffe bending over to eat in Samburu National Reserve, Kenya.jpg', 1200),
  @('park-nakuru.jpg', 'Rhinos on the move in Lake Nakuru National Park, Kenya.jpg', 1200),
  @('park-olpejeta.jpg', 'Ceratotherium simum cottoni -Ol Pejeta Conservancy, Kenya.jpg', 1200),
  @('park-hellsgate.jpg', "Gorge, Hell's Gate National Park - panoramio.jpg", 1200),
  @('park-nairobi.jpg', 'A giraffe with a beautiful background of Nairobi City Skyline.jpg', 1200),
  @('park-aberdare.jpg', 'Gura Giant Falls view from the top of Karuru Falls.jpg', 1200),
  @('park-meru.jpg', 'Meru National Park, Kenya (31661036705).jpg', 1200),
  @('gem-ngarendare.jpg', 'NgarendareWaterfall.jpg', 1200),
  @('gem-thomson.jpg', 'Thomsons Falls.jpg', 1200),
  @('gem-fourteen.jpg', 'Fourteen Falls. 01.jpg', 1200),
  @('gem-bogoria.jpg', 'Flickr - Rainbirder - Born of Fire.jpg', 900),
  @('gem-magadi.jpg', 'Lake Magadi Horizon.jpg', 1200),
  @('gem-mtkenya.jpg', 'Mount Kenya Lenana Nelion Batian.jpg', 1200),
  @('gem-longonot.jpg', 'Mount Longonot crater.jpg', 811),
  @('gem-suswa.jpg', 'Mount Suswa, Kenya (31407364742).jpg', 1200),
  @('gem-marafa.jpg', 'Marafa. Hells Kitchen - panoramio.jpg', 1800),
  @('gem-kakamega.jpg', 'Kakamega Forest (2293443551).jpg', 1024)
)
$log = @()
foreach ($f in $files) {
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($f[1].Replace(' ', '_')) + '?width=' + $f[2]
  $r = ''
  for ($i = 1; $i -le 4; $i++) { $r = curl.exe -s -L -A $ua -o "$out\$($f[0])" -w '%{http_code} %{content_type}' $url; if ($r -like '200 image*') { break }; Start-Sleep -Seconds (6 * $i) }
  $log += "$($f[0]) $r $((Get-Item "$out\$($f[0])").Length)"
  Start-Sleep -Seconds 2
}
$log | Set-Content "$root\.kilo\final-log.txt"
