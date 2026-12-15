# Run this yourself. Saves the Google OAuth client ID and secret (hidden input) into server/.env.
param([string]$JsonPath)
$path = Join-Path $PSScriptRoot '..\server\.env'

if ($JsonPath) {
    $web = (Get-Content -Raw -LiteralPath $JsonPath -ErrorAction Stop | ConvertFrom-Json).web
    $id = "$($web.client_id)".Trim()
} else {
    # The client ID is public, so it is filled in; only the hidden secret is asked for.
    $id = '697851362821-c5gn7gct0d7d19q5mh06jcfkjpb6rr1j.apps.googleusercontent.com'
}
if ($id -notmatch '^[A-Za-z0-9_-]+\.apps\.googleusercontent\.com$') {
    Write-Host 'A client ID ends with .apps.googleusercontent.com. Nothing was changed.'
    exit 1
}

if ($JsonPath) {
    $secret = "$($web.client_secret)".Trim()
} else {
    $secure = Read-Host 'Google client secret (hidden)' -AsSecureString
    $secret = (New-Object System.Net.NetworkCredential('', $secure)).Password.Trim()
}
if (-not $secret) {
    Write-Host 'The secret was empty. Nothing was changed.'
    exit 1
}

$text = [IO.File]::ReadAllText($path)
$values = @{ GOOGLE_CLIENT_ID = $id; GOOGLE_CLIENT_SECRET = $secret }
foreach ($name in $values.Keys) {
    $line = [regex]"(?m)^$name=[^\r\n]*"
    if (-not $line.IsMatch($text)) {
        Write-Host "No $name line found in server\.env. Nothing was changed."
        exit 1
    }
    $new = "$name=$($values[$name])"
    $text = $line.Replace($text, [Text.RegularExpressions.MatchEvaluator]{ $new })
}

[IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding($false)))
Write-Host 'Google settings saved to server\.env'
