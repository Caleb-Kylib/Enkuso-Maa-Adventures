$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$culturePath = "$root\.kilo\pages\culture.html"
$beadPath = "$root\.kilo\pages\beadwork.html"
$culture = [IO.File]::ReadAllText($culturePath, $utf8)
$bead = [IO.File]::ReadAllText($beadPath, $utf8)

# Take every substantive Beads of Hope section, excluding its separate hero and closing main.
$start = $bead.IndexOf('    <!-- About the institute -->')
$end = $bead.LastIndexOf('  </main>')
if ($start -lt 0 -or $end -le $start) { throw 'Could not find the Beadwork content boundaries.' }
$beadSections = $bead.Substring($start, $end - $start).TrimEnd()
$beadSections = [regex]::Replace($beadSections, '<section class="section">', '<section class="section" id="beads-of-hope">', 1)

# Combined metadata and hero.
$culture = [regex]::Replace($culture, '^<!--meta[^\r\n]*-->', '<!--meta title="Maasai Culture &amp; Beads of Hope | Enkuso Maa Adventures" desc="Experience Maasai culture in the Mara and explore Beads of Hope: homestead visits, herding, song, beadwork training, Kenyan Sign Language, visitor workshops and a shop of handmade jewellery." nav="culture"-->')
$culture = $culture.Replace('<span aria-current="page">Culture Experiences</span>', '<span aria-current="page">Culture &amp; Beadwork</span>')
$culture = $culture.Replace('<h1 class="t-display-lg balance">Culture experiences, hosted by Maasai families</h1>', '<span class="hero-badge"><span class="dot" aria-hidden="true"></span>Living culture · Beads of Hope · Community learning</span>`n          <h1 class="t-display-lg balance">Maasai culture &amp; Beads of Hope</h1>')
$culture = $culture.Replace('<p class="t-body-lg pretty">Spend a morning or a whole day with the people of the Mara: their homes, their herds, their songs and their craft. No script and no stage, just time together.</p>', '<p class="t-body-lg pretty">Spend time with Maasai families, then go deeper into the craft, training and community work of Beads of Hope. Culture days, Kenyan Sign Language, hands-on workshops and handmade jewellery now live in one complete experience.</p>')
$culture = $culture.Replace('<a class="btn btn-outline-light" href="#schedule">See the Day</a>', '<a class="btn btn-outline-light" href="#beads-of-hope">Explore Beads of Hope</a>')

# Add a compact page guide immediately after the signature divider.
$guide = @'

    <section class="section section--md band-container page-guide" aria-labelledby="page-guide-title">
      <div class="container">
        <div class="section-head">
          <div class="section-head-text">
            <span class="eyebrow">Explore This Page</span>
            <h2 class="t-headline-md" id="page-guide-title">Culture, training, workshops and shop</h2>
          </div>
        </div>
        <nav class="filter-bar page-jump-bar" aria-label="Culture and beadwork sections">
          <a class="filter-chip" href="#experiences"><span class="icon" aria-hidden="true">diversity_3</span>Culture experiences</a>
          <a class="filter-chip" href="#schedule"><span class="icon" aria-hidden="true">schedule</span>Events of the day</a>
          <a class="filter-chip" href="#training"><span class="icon" aria-hidden="true">school</span>Training programme</a>
          <a class="filter-chip" href="#sign-language"><span class="icon" aria-hidden="true">sign_language</span>Sign language</a>
          <a class="filter-chip" href="#workshops"><span class="icon" aria-hidden="true">palette</span>Visitor workshops</a>
          <a class="filter-chip" href="#shop"><span class="icon" aria-hidden="true">shopping_bag</span>Shop beadwork</a>
        </nav>
      </div>
    </section>
'@
$divider = '    <div class="bead-border" aria-hidden="true"></div>'
$culture = $culture.Replace($divider, $divider + $guide)

# The culture experience card now points within the combined page.
$culture = $culture.Replace('href="beadwork.html#workshops"', 'href="#workshops"')

# Insert the complete institute page before the Journal section.
$marker = '    <!-- Journal -->'
if (-not $culture.Contains($marker)) { throw 'Could not find the Culture Journal insertion point.' }
$culture = $culture.Replace($marker, $beadSections + "`r`n`r`n" + $marker)

[IO.File]::WriteAllText($culturePath, $culture, $utf8)
"Merged Culture source: $($culture.Length) characters; Beadwork content retained: $($beadSections.Length) characters."
