#Requires -RunAsAdministrator
# Removes everything Install-GameBlock.ps1 set up.
$ErrorActionPreference = 'SilentlyContinue'
$TaskName   = 'GameBlock Watchdog'
$InstallDir = Join-Path $env:ProgramData 'GameBlock'

Stop-ScheduledTask -TaskName $TaskName
Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*GameBlock\watchdog.ps1*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

$Debuggers = @("$env:windir\System32\systray.exe", "$env:windir\System32\cmd.exe /c exit")
foreach ($root in @(
  'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options')) {
  Get-ChildItem $root | ForEach-Object {
    $d = (Get-ItemProperty -Path $_.PSPath -Name Debugger).Debugger
    if ($Debuggers -contains $d) { Remove-ItemProperty -Path $_.PSPath -Name Debugger }
  }
}

$HostsFile = "$env:windir\System32\drivers\etc\hosts"
(Get-Content $HostsFile) | Where-Object { $_ -notmatch '# GameBlock$' } |
  Set-Content -Path $HostsFile -Encoding ASCII
ipconfig /flushdns | Out-Null

Remove-Item -Path $InstallDir -Recurse -Force
Write-Host 'GameBlock removed.' -ForegroundColor Green
