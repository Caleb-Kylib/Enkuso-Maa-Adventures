$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$queries = [ordered]@{
  'amboseli'   = 'Amboseli elephants Kilimanjaro'
  'tsavo'      = 'Tsavo red elephants'
  'samburu'    = 'Samburu National Reserve reticulated giraffe'
  'nakuru'     = 'Lake Nakuru National Park rhino'
  'olpejeta'   = 'Ol Pejeta Conservancy rhino'
  'hellsgate'  = 'Hells Gate National Park Kenya gorge'
  'nairobinp'  = 'Nairobi National Park skyline giraffe'
  'aberdare'   = 'Aberdare National Park waterfall'
  'meru'       = 'Meru National Park Kenya'
  'ngarendare' = 'Ngare Ndare'
  'thomson'    = 'Thomson Falls Nyahururu'
  'fourteen'   = 'Fourteen Falls Thika'
  'bogoria'    = 'Lake Bogoria geyser'
  'magadi'     = 'Lake Magadi'
  'mtkenya'    = 'Mount Kenya Batian Nelion'
  'longonot'   = 'Mount Longonot crater'
  'suswa'      = 'Mount Suswa'
  'marafa'     = 'Marafa Depression'
  'kakamega'   = 'Kakamega Forest'
}
$lines = @()
foreach ($k in $queries.Keys) {
  $q = [uri]::EscapeDataString($queries[$k])
  $url = "https://commons.wikimedia.org/w/api.php?action=query&generator=search&gsrsearch=$q&gsrnamespace=6&gsrlimit=6&prop=imageinfo&iiprop=size|extmetadata&iiextmetadatafilter=Artist|LicenseShortName&format=json"
  $json = curl.exe -s -A $ua $url | ConvertFrom-Json
  $lines += "## $k ($($queries[$k]))"
  if ($json.query.pages) {
    foreach ($p in $json.query.pages.PSObject.Properties.Value) {
      $ii = $p.imageinfo[0]
      $artist = ($ii.extmetadata.Artist.value -replace '<[^>]+>', '').Trim()
      $lines += "  $($p.title) | $($ii.width)x$($ii.height) | $($ii.extmetadata.LicenseShortName.value) | $artist"
    }
  }
  Start-Sleep -Milliseconds 800
}
$lines | Set-Content "$root\.kilo\commons-results.txt" -Encoding UTF8
