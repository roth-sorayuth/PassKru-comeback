# Run this yourself. Saves the Brevo sender and API key (hidden input) into server/.env.
$path = Join-Path $PSScriptRoot '..\server\.env'

$sender = "$(Read-Host 'Sender email verified in Brevo (Enter for passkruofficial@gmail.com)')".Trim()
if (-not $sender) { $sender = 'passkruofficial@gmail.com' }
if ($sender -notmatch '^[^@\s"<>$]+@[^@\s"<>$]+\.[^@\s"<>$]+$') {
    Write-Host 'That is not a plain email address. Nothing was changed.'
    exit 1
}

$secure = Read-Host 'Brevo API key' -AsSecureString
$key = (New-Object System.Net.NetworkCredential('', $secure)).Password.Trim()
if (-not $key.StartsWith('xkeysib-')) {
    Write-Host 'A Brevo API key starts with xkeysib- (an SMTP key will not work). Nothing was changed.'
    exit 1
}

$text = [IO.File]::ReadAllText($path)
$values = @{ EMAIL_FROM = "PassKru <$sender>"; BREVO_API_KEY = $key }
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
Write-Host 'Email settings saved to server\.env'
