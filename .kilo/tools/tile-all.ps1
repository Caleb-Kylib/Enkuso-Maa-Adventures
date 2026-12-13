param([int]$Width = 390, [int]$Strip = 2000, [int]$Cols = 6)
$pages = '404','about','article-adumu','article-bead-colours','article-beadwork-stories','article-cattle','article-culture','article-guide-day','article-migration','beadwork','contact','credits','culture','hidden-gems','index','insights','safaris','stays','team'
foreach ($p in $pages) {
  $start = 0
  do {
    $line = node "$PSScriptRoot\tile.js" $p $Width $Strip $Cols $start 2>$null | Select-Object -Last 1
    $count = [int]([regex]::Match($line, 'strips (\d+)').Groups[1].Value)
    $start += $Cols
  } while ($start -lt $count)
}
Get-ChildItem "$PSScriptRoot\shots\*-$Width-*.png" | ForEach-Object { $_.Name }
