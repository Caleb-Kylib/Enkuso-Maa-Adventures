$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$files = @(
  "$root\index.html",
  "$root\safaris.html",
  "$root\.kilo\partials\head.html",
  "$root\.kilo\partials\footer.html"
) + (Get-ChildItem "$root\.kilo\pages\*.html" | ForEach-Object FullName)

foreach ($file in $files | Select-Object -Unique) {
  $t = [IO.File]::ReadAllText($file, $utf8)
  # Longest links first so section anchors are retained.
  $t = $t.Replace('beadwork.html#sign-language', 'culture.html#sign-language')
  $t = $t.Replace('beadwork.html#workshops', 'culture.html#workshops')
  $t = $t.Replace('beadwork.html#training', 'culture.html#training')
  $t = $t.Replace('beadwork.html#shop', 'culture.html#shop')
  $t = $t.Replace('beadwork.html', 'culture.html#beads-of-hope')
  [IO.File]::WriteAllText($file, $t, $utf8)
}

# Shared main navigation: six destinations, with culture and beadwork together.
$headPath = "$root\.kilo\partials\head.html"
$head = [IO.File]::ReadAllText($headPath, $utf8)
$head = $head.Replace('        <a href="culture.html"{{NAV:culture}}>Culture</a>' + "`r`n" + '        <a href="culture.html#beads-of-hope"{{NAV:beadwork}}>Beadwork</a>' + "`r`n" + '        <a href="team.html"{{NAV:team}}>Team</a>', '        <a href="culture.html"{{NAV:culture}}>Culture &amp; Beadwork</a>')
$head = $head.Replace('        <a href="culture.html"{{NAV:culture}}>Culture</a>' + "`n" + '        <a href="culture.html#beads-of-hope"{{NAV:beadwork}}>Beadwork</a>' + "`n" + '        <a href="team.html"{{NAV:team}}>Team</a>', '        <a href="culture.html"{{NAV:culture}}>Culture &amp; Beadwork</a>')
[IO.File]::WriteAllText($headPath, $head, $utf8)

# Standalone pages have their own header copies.
foreach ($file in @("$root\index.html", "$root\safaris.html")) {
  $t = [IO.File]::ReadAllText($file, $utf8)
  $t = [regex]::Replace($t, '        <a href="culture\.html"[^>]*>Culture</a>\r?\n        <a href="culture\.html#beads-of-hope"[^>]*>Beadwork</a>\r?\n        <a href="team\.html"[^>]*>Team</a>', '        <a href="culture.html">Culture &amp; Beadwork</a>')
  [IO.File]::WriteAllText($file, $t, $utf8)
}

# The culture page is generated from the shared header and keeps its active state.
# Team stays available from About and the footer, but is no longer a top-level nav item.

# Consolidated footer destinations.
$footerPath = "$root\.kilo\partials\footer.html"
$footer = [IO.File]::ReadAllText($footerPath, $utf8)
$old = @'
          <li><a href="culture.html">Culture Experiences</a></li>
          <li><a href="culture.html#beads-of-hope">Beadwork Institute</a></li>
          <li><a href="culture.html#shop">Shop Beadwork</a></li>
'@
$new = @'
          <li><a href="culture.html">Culture &amp; Beadwork</a></li>
          <li><a href="culture.html#training">Training &amp; Sign Language</a></li>
          <li><a href="culture.html#workshops">Visitor Workshops</a></li>
          <li><a href="culture.html#shop">Shop Beadwork</a></li>
'@
$footer = $footer.Replace($old.Trim(), $new.Trim())
[IO.File]::WriteAllText($footerPath, $footer, $utf8)

# Standalone footer copies receive the same wording.
foreach ($file in @("$root\index.html", "$root\safaris.html")) {
  $t = [IO.File]::ReadAllText($file, $utf8)
  $t = $t.Replace('<li><a href="culture.html">Culture Experiences</a></li>' + "`r`n" + '          <li><a href="culture.html#beads-of-hope">Beadwork Institute</a></li>' + "`r`n" + '          <li><a href="culture.html#shop">Shop Beadwork</a></li>', '<li><a href="culture.html">Culture &amp; Beadwork</a></li>' + "`r`n" + '          <li><a href="culture.html#training">Training &amp; Sign Language</a></li>' + "`r`n" + '          <li><a href="culture.html#workshops">Visitor Workshops</a></li>' + "`r`n" + '          <li><a href="culture.html#shop">Shop Beadwork</a></li>')
  $t = $t.Replace('<li><a href="culture.html">Culture Experiences</a></li>' + "`n" + '          <li><a href="culture.html#beads-of-hope">Beadwork Institute</a></li>' + "`n" + '          <li><a href="culture.html#shop">Shop Beadwork</a></li>', '<li><a href="culture.html">Culture &amp; Beadwork</a></li>' + "`n" + '          <li><a href="culture.html#training">Training &amp; Sign Language</a></li>' + "`n" + '          <li><a href="culture.html#workshops">Visitor Workshops</a></li>' + "`n" + '          <li><a href="culture.html#shop">Shop Beadwork</a></li>')
  [IO.File]::WriteAllText($file, $t, $utf8)
}

'Updated ' + ($files | Select-Object -Unique).Count + ' source/shared files.'
