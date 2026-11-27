$ErrorActionPreference = 'Continue'
$out = 'c:\Users\HP\Downloads\maa adventures\assets\img'
$logFile = 'c:\Users\HP\Downloads\maa adventures\.kilo\fetch-log.txt'
$ua = 'EnkusoSite/1.0 (Enkusomaaadventures@gmail.com)'
$commons = @(
  @('vehicle-acacia.jpg', 'Safari_vehicle_parked_under_acacia_tree_on_savanna,_Maasai_Mara,_Kenya.jpg', 1280),
  @('vehicle-kenya.jpg', 'Safari_vehicle_in_Kenya_(cropped).jpg', 1280),
  @('vehicle-lioness.jpg', 'Lioness_and_safari_vehicle_in_Maasai_Mara_National_Reserve,_Kenya.jpg', 1280),
  @('vehicle-elephant.jpg', 'Elephant_curling_trunk_just_outside_safari_vehicle,_Northern_Mara,_Kenya.jpg', 1280),
  @('vehicles-reserve.jpg', 'Safari_vehicles_in_Maasai_Mara_National_Reserve,_Kenya.jpg', 1280),
  @('mara-safari.jpg', 'Masai_Mara_National_Reserve,_Kenya_-_52514661802.jpg', 1280),
  @('migration-crossing.jpg', 'Western_white-bearded_wildebeest_(Connochaetes_taurinus_mearnsi)_Mara_River_crossing_2f_jumping.jpg', 1280),
  @('migration-river.jpg', 'Western_white-bearded_wildebeest_(Connochaetes_taurinus_mearnsi)_Mara_River_crossing_2d.jpg', 1280),
  @('lions-family.jpg', 'Lions_Family_Portrait_Masai_Mara.jpg', 1280),
  @('lions-rock.jpg', 'Pride_of_Lions_on_a_rock.jpg', 960),
  @('beads-collars.jpg', 'Maasai_jewelry.jpg', 960),
  @('beads-necklaces.jpg', 'Traditional_Maasai_Jewelry._Triangle_Curio_Market,_Nairobi,_Kenya_(2).jpg', 960),
  @('beads-earrings.jpg', 'Traditional_Maasai_Jewelry._Triangle_Curio_Market,_Nairobi,_Kenya_(3).jpg', 960),
  @('beads-market.jpg', 'The_Maasai_Market_Jewelry.jpg', 960),
  @('bracelet-kenya.jpg', 'Kenya_most_popular_beaded_bracelet.jpg', 960),
  @('hand-beads.jpg', 'Masaai_Hand_Beads.jpg', 960),
  @('beading-women.jpg', 'Masai_women_making_beaded_bracelets_01.jpg', 1280),
  @('beading-hands.jpg', 'Masai_woman_making_beaded_bracelets_02.jpg', 960),
  @('belt-making.jpg', "Old_maasai_woman_making_a_beaded_leather_belt_on_a_bowed_stick_'frame'.jpg", 960),
  @('beadwork-kajiado.jpg', 'Traditional_Maasai_beadwork_and_cultural_identity_in_Kajiado_County.jpg', 960),
  @('beadwork-seller.jpg', "Nariobi's_Masai_Mara_Market.jpg", 960),
  @('adumu-jump.jpg', 'Maasai-Adumu.jpg', 1280),
  @('adumu-kenya.jpg', 'Adumu_-_Masai_traditional_jumping_dance_ritual_Kenya_(22254423185).jpg', 1280),
  @('maasai-dance.jpg', 'Maasai_Dance.jpg', 1280),
  @('women-attire.jpg', 'Maasai_women_in_traditional_attire.jpg', 960),
  @('maasai-girls.jpg', 'Maasai_Girls.jpg', 1280),
  @('boy-herding.jpg', 'Maasai_boy_herding_cattle.jpg', 1280),
  @('pastoralist.jpg', 'The_Maasai_pastoralist_lifestyle.jpg', 1280),
  @('man-portrait.jpg', 'Portrait_of_a_Masai_man_(48061160658).jpg', 960),
  @('man-kenya.jpg', 'Maasai_Man,_Kenya_(23661389564).jpg', 960),
  @('men-ceremonial.jpg', 'Maasai_men_wearing_ceremonial_beadwork_in_Ngorongoro.jpg', 1280),
  @('women-ceremonial.jpg', 'Maasai_women_wearing_ceremonial_beadwork_in_Ngorongoro.jpg', 1280),
  @('women-gathering.jpg', 'Maasai_women_walking_together_during_community_gathering_in_Kajiado_County.jpg', 1280)
)
$unsplash = @(
  @('mara-hero.jpg', 'photo-1516426122078-c23e76319801', 2000),
  @('un-safari.jpg', 'photo-1547970810-dc1eac37d174', 1200),
  @('un-migration.jpg', 'photo-1516026672322-bc52d61a55d5', 1200),
  @('un-migration-wide.jpg', 'photo-1557050543-4d5f4e07ef46', 1800),
  @('un-culture.jpg', 'photo-1547471080-7cc2caa01a7e', 1200),
  @('un-about.jpg', 'photo-1535083783855-76ae62b2914e', 1800),
  @('un-founder.jpg', 'photo-1594708767771-a7502209ff51', 1200),
  @('un-beads.jpg', 'photo-1598520106830-8c45c2035460', 1200),
  @('un-beads-wide.jpg', 'photo-1544450285-120b0842f663', 1600),
  @('un-team.jpg', 'photo-1535338454770-8be927b5a00b', 1800)
)
$log = @()
foreach ($c in $commons) {
  $dest = Join-Path $out $c[0]
  $url = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($c[1]) + '?width=' + $c[2]
  $result = ''
  for ($try = 1; $try -le 4; $try++) {
    $result = curl.exe -s -L -A $ua -o $dest -w '%{http_code} %{content_type}' $url
    if ($result -like '200 image*') { break }
    Start-Sleep -Seconds (6 * $try)
  }
  $log += "$($c[0]) $result $((Get-Item $dest -ErrorAction SilentlyContinue).Length)"
  Start-Sleep -Seconds 3
}
foreach ($u in $unsplash) {
  $dest = Join-Path $out $u[0]
  $url = "https://images.unsplash.com/$($u[1])?auto=format&fit=crop&w=$($u[2])&q=72"
  $result = curl.exe -s -L -o $dest -w '%{http_code} %{content_type}' $url
  $log += "$($u[0]) $result $((Get-Item $dest -ErrorAction SilentlyContinue).Length)"
}
$log | Set-Content $logFile
