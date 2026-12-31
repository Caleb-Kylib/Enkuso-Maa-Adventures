$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$map = [ordered]@{
  'beadwork.html' = @('culture.html#beads-of-hope', 'Culture & Beadwork')
  'beads.html' = @('culture.html#beads-of-hope', 'Culture & Beadwork')
  'services.html' = @('safaris.html', 'Safaris')
  'service-cultural-experiences.html' = @('culture.html', 'Culture Experiences')
  'service-private-safari.html' = @('safaris.html', 'Safaris')
}
foreach ($old in $map.Keys) {
  $to = $map[$old][0]; $name = $map[$old][1]
  $html = @"
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>This page has moved | Enkuso Maa Adventures</title>
  <meta name="robots" content="noindex">
  <link rel="canonical" href="$to">
  <meta http-equiv="refresh" content="0; url=$to">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <main class="section"><div class="container stack-sm">
    <h1 class="t-headline-lg">This page has moved</h1>
    <p class="muted">It is now part of <a class="inline-link" href="$to">$name</a>.</p>
  </div></main>
</body>
</html>
"@
  [IO.File]::WriteAllText("$root\$old", $html, $utf8)
}
