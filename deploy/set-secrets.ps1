# Run this yourself. Asks for the two secrets (hidden input) and writes them into server/.env.
$path = Join-Path $PSScriptRoot '..\server\.env'

function Read-Secret($prompt) {
    $secure = Read-Host $prompt -AsSecureString
    (New-Object System.Net.NetworkCredential('', $secure)).Password.Trim()
}

$text = [IO.File]::ReadAllText($path)

$password = Read-Secret 'Database password (Enter to skip)'
if ($password) {
    if (-not $text.Contains('[YOUR-DATABASE-PASSWORD]')) {
        Write-Host 'No password placeholder found; database lines left unchanged.'
    } else {
        $text = $text.Replace('[YOUR-DATABASE-PASSWORD]', [Uri]::EscapeDataString($password))
        Write-Host 'Database password added.'
    }
}

$key = Read-Secret 'Supabase secret / service_role key (Enter to skip)'
if ($key) {
    $line = [regex]'(?m)^SUPABASE_SERVICE_ROLE_KEY=[^\r\n]*'
    $text = $line.Replace($text, [Text.RegularExpressions.MatchEvaluator]{ "SUPABASE_SERVICE_ROLE_KEY=$key" })
    Write-Host 'Secret key added.'
}

[IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding($false)))
Write-Host 'Saved server\.env'
