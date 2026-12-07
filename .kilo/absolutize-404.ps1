# Vercel serves 404.html at any missing path (e.g. /a/b/c), so its links must be root-absolute.
$root = 'c:\Users\HP\Downloads\maa adventures'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$f = "$root\404.html"
$t = [IO.File]::ReadAllText($f, $utf8)
$t = [regex]::Replace($t, '(href|src)="(?!https?:|mailto:|tel:|#|/|data:)([^"]+)"', '$1="/$2"')
[IO.File]::WriteAllText($f, $t, $utf8)
