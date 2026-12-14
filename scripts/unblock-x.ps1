# unblock-x.ps1 - Remove X.com / Twitter blocks from the Windows hosts file and flush DNS.
# Run from an Administrator PowerShell:
#   powershell -ExecutionPolicy Bypass -File .\unblock-x.ps1

$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).
    IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Run this script from PowerShell opened with 'Run as administrator'."
    exit 1
}

$hostsFile = "$env:SystemRoot\System32\drivers\etc\hosts"
$domains = @(
    'x.com','www.x.com','api.x.com','mobile.x.com',
    'twitter.com','www.twitter.com','mobile.twitter.com','api.twitter.com',
    't.co','twimg.com','abs.twimg.com','pbs.twimg.com','video.twimg.com'
)

$backup = "$hostsFile.bak.$(Get-Date -Format yyyyMMddHHmmss)"
Copy-Item $hostsFile $backup
Write-Host "Backed up hosts file to $backup"

# Clear the read-only attribute some blockers set.
Set-ItemProperty -Path $hostsFile -Name IsReadOnly -Value $false

$removed = 0
$kept = foreach ($line in Get-Content $hostsFile) {
    $body = ($line -split '#', 2)[0].Trim()
    if ($body -eq '') { $line; continue }
    $names = ($body -split '\s+') | Select-Object -Skip 1
    if ($names | Where-Object { $domains -contains $_.ToLower() }) {
        Write-Host "Removed: $line"
        $removed++
    } else {
        $line
    }
}
if ($removed -eq 0) { Write-Host "No X/Twitter entries found in hosts file." }

Set-Content -Path $hostsFile -Value $kept -Encoding ASCII

Write-Host "Flushing DNS cache..."
ipconfig /flushdns | Out-Null

Write-Host "Done. Restart your browser (or clear its DNS cache at chrome://net-internals/#dns)."
