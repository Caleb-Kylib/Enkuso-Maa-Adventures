$ErrorActionPreference = 'Continue'
$d = Join-Path $PSScriptRoot 'c'
New-Item -ItemType Directory -Force -Path $d | Out-Null
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$commons = [ordered]@{
  'w1'   = 'Western_white-bearded_wildebeest_(Connochaetes_taurinus_mearnsi)_Mara_River_crossing_2f_jumping.jpg'
  'w2'   = 'Western_white-bearded_wildebeest_(Connochaetes_taurinus_mearnsi)_Mara_River_crossing_2d.jpg'
  'l1'   = 'Lions_Family_Portrait_Masai_Mara.jpg'
  'l2'   = 'Pride_of_Lions_on_a_rock.jpg'
  'belt' = "Old_maasai_woman_making_a_beaded_leather_belt_on_a_bowed_stick_'frame'.jpg"
}
foreach ($k in $commons.Keys) {
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($commons[$k]) + '?width=640'
  curl.exe -s -L -A $ua -o (Join-Path $d "$k.jpg") $url
  Start-Sleep -Seconds 2
}
$unsplash = 'photo-1516426122078-c23e76319801','photo-1547970810-dc1eac37d174','photo-1516026672322-bc52d61a55d5','photo-1557050543-4d5f4e07ef46','photo-1547471080-7cc2caa01a7e'
foreach ($id in $unsplash) {
  curl.exe -s -L -o (Join-Path $d "$id.jpg") "https://images.unsplash.com/$id`?auto=format&fit=crop&w=640&q=60"
}
Get-ChildItem $d -Filter *.jpg | ForEach-Object { "$($_.Name)=$($_.Length)" } | Set-Content (Join-Path $d 'list.txt')
