$root = 'c:\Users\HP\Downloads\maa adventures'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$queries = [ordered]@{
  'serena'    = 'Mara Serena Safari Lodge'
  'keekorok'  = 'Keekorok Lodge'
  'governors' = 'Governors Camp Masai Mara'
  'figtree'   = 'Fig Tree Camp Masai Mara'
  'basecamp'  = 'Basecamp Masai Mara'
  'sopa'      = 'Mara Sopa Lodge'
  'sarova'    = 'Sarova Mara'
  'angama'    = 'Angama Mara'
  'mahali'    = 'Mahali Mzuri'
  'enchoro'   = 'Enchoro'
  'tented'    = 'tented camp Masai Mara'
  'tent'      = 'safari tent Maasai Mara camp'
  'lodge'     = 'safari lodge Masai Mara'
}
$lines = @()
foreach ($k in $queries.Keys) {
  $q = [uri]::EscapeDataString($queries[$k])
  $url = "https://commons.wikimedia.org/w/api.php?action=query&generator=search&gsrsearch=$q&gsrnamespace=6&gsrlimit=8&prop=imageinfo&iiprop=size|extmetadata&iiextmetadatafilter=Artist|LicenseShortName&format=json"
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
$lines | Set-Content "$root\.kilo\lodge-results.txt" -Encoding UTF8
