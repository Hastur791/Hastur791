<#
.SYNOPSIS
  Blocks Steam, Epic Games and other game launchers/games from running on Windows.

.DESCRIPTION
  Run once as Administrator. It sets up four layers of blocking:
    1. Image File Execution Options: launcher .exe files are redirected so they never start.
    2. A SYSTEM watchdog (scheduled task, runs at boot and stays running) that every few
       seconds kills any known launcher/game process and anything running from a game
       library folder (steamapps\common, Epic Games, GOG, XboxGames, Riot Games, ...).
    3. Hosts-file entries that block the game stores/download servers.
    4. The watchdog re-applies layers 1 and 3 every minute if they are removed.

  Everything lives in C:\ProgramData\GameBlock (only SYSTEM and Administrators can change it).
  To remove it, run Uninstall-GameBlock.ps1 as Administrator.
#>

#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'

$InstallDir = Join-Path $env:ProgramData 'GameBlock'
$Watchdog   = Join-Path $InstallDir 'watchdog.ps1'
$TaskName   = 'GameBlock Watchdog'

New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

# ---------------------------------------------------------------------------
# Watchdog script (runs forever as SYSTEM)
# ---------------------------------------------------------------------------
$watchdogContent = @'
$ErrorActionPreference = 'SilentlyContinue'
$LogFile = Join-Path $env:ProgramData 'GameBlock\blocked.log'

# Process names (without .exe) that are always killed.
$BlockedNames = @(
  # Steam
  'steam','steamwebhelper','steamservice','steamerrorreporter','gameoverlayui',
  # Epic Games
  'EpicGamesLauncher','EpicWebHelper','EpicOnlineServicesUserHelper','FortniteLauncher',
  'FortniteClient-Win64-Shipping','UnrealCEFSubProcess',
  # GOG
  'GalaxyClient','GalaxyClientService','GOG Galaxy Notifications Renderer',
  # Battle.net / Blizzard
  'Battle.net','Battle.net Launcher','BlizzardError',
  # EA
  'EADesktop','EABackgroundService','EALauncher','Origin','OriginWebHelperService',
  # Ubisoft
  'upc','UbisoftConnect','UplayWebCore','UbisoftGameLauncher','UbisoftGameLauncher64',
  # Rockstar
  'RockstarService','LauncherPatcher','SocialClubHelper',
  # Riot
  'RiotClientServices','RiotClientUx','RiotClientUxRender','LeagueClient','LeagueClientUx',
  'League of Legends','VALORANT','VALORANT-Win64-Shipping',
  # Xbox app / Minecraft / Roblox / others
  'XboxPcApp','XboxApp','MinecraftLauncher','Minecraft.Windows','Minecraft',
  'RobloxPlayerBeta','RobloxPlayerLauncher','RobloxPlayerInstaller','Windows10Universal',
  'Amazon Games','Amazon Games UI','itch','Playnite.DesktopApp','Playnite.FullscreenApp',
  'heroic','Prism Launcher','PolyMC','TLauncher','LunarClient','CurseForge','Overwolf',
  'GeForceNOW','Shadow','Parsec'
)

# Anything whose executable lives under one of these folders is killed.
$BlockedPathFragments = @(
  '\steamapps\','\Steam\','\Epic Games\','\EpicGames\','\GOG Galaxy\','\GOG Games\',
  '\XboxGames\','\Riot Games\','\Battle.net\','\Blizzard Entertainment\','\EA Games\',
  '\Electronic Arts\','\Origin Games\','\Ubisoft\','\Rockstar Games\','\Amazon Games\',
  '\Roblox\','\itch\apps\','\Minecraft','\.minecraft\','\Heroic\','\Games\'
)

$IfeoTargets = @(
  'steam.exe','steamwebhelper.exe','EpicGamesLauncher.exe','EpicWebHelper.exe',
  'GalaxyClient.exe','Battle.net.exe','Battle.net Launcher.exe','EADesktop.exe',
  'EALauncher.exe','Origin.exe','upc.exe','UbisoftConnect.exe','RockstarService.exe',
  'RiotClientServices.exe','LeagueClient.exe','MinecraftLauncher.exe',
  'RobloxPlayerBeta.exe','RobloxPlayerLauncher.exe','XboxPcApp.exe','itch.exe',
  'Playnite.DesktopApp.exe','FortniteLauncher.exe','FortniteClient-Win64-Shipping.exe'
)

$BlockedHosts = @(
  'steampowered.com','store.steampowered.com','api.steampowered.com','help.steampowered.com',
  'steamcommunity.com','www.steamcommunity.com','cdn.steamstatic.com','steamcdn-a.akamaihd.net',
  'client-download.steampowered.com','media.steampowered.com',
  'epicgames.com','www.epicgames.com','store.epicgames.com','launcher.store.epicgames.com',
  'launcher-public-service-prod06.ol.epicgames.com','account-public-service-prod.ol.epicgames.com',
  'download.epicgames.com','epicgames-download1.akamaized.net','fastly-download.epicgames.com',
  'gog.com','www.gog.com','content-system.gog.com','cdn.gog.com',
  'battle.net','www.battle.net','us.battle.net','eu.battle.net','blizzard.com','www.blizzard.com',
  'ea.com','www.ea.com','origin.com','www.origin.com',
  'ubisoft.com','www.ubisoft.com','store.ubisoft.com','ubisoftconnect.com',
  'rockstargames.com','www.rockstargames.com','socialclub.rockstargames.com',
  'riotgames.com','www.riotgames.com','playvalorant.com','leagueoflegends.com',
  'roblox.com','www.roblox.com','web.roblox.com','setup.rbxcdn.com',
  'minecraft.net','www.minecraft.net','itch.io','www.itch.io',
  'gaming.amazon.com','crazygames.com','www.crazygames.com','poki.com','www.poki.com',
  'miniclip.com','www.miniclip.com','coolmathgames.com','www.coolmathgames.com'
)

$Ifeo = @(
  'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options',
  'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
)
$Debugger = "$env:windir\System32\systray.exe"
if (-not (Test-Path $Debugger)) { $Debugger = "$env:windir\System32\cmd.exe /c exit" }

$HostsFile = "$env:windir\System32\drivers\etc\hosts"
$Marker    = '# GameBlock'

function Write-Log($msg) {
  try { Add-Content -Path $LogFile -Value ("{0}  {1}" -f (Get-Date -Format s), $msg) } catch {}
}

function Set-Ifeo {
  foreach ($root in $Ifeo) {
    if (-not (Test-Path $root)) { continue }
    foreach ($exe in $IfeoTargets) {
      $key = Join-Path $root $exe
      if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
      if ((Get-ItemProperty -Path $key -Name Debugger).Debugger -ne $Debugger) {
        Set-ItemProperty -Path $key -Name Debugger -Value $Debugger
      }
    }
  }
}

function Set-Hosts {
  $current = @()
  if (Test-Path $HostsFile) { $current = Get-Content $HostsFile }
  $missing = $BlockedHosts | Where-Object { -not ($current -match ("^0\.0\.0\.0\s+" + [regex]::Escape($_) + "\s")) }
  if ($missing) {
    $lines = $missing | ForEach-Object { "0.0.0.0 $_ $Marker" }
    Add-Content -Path $HostsFile -Value $lines -Encoding ASCII
    ipconfig /flushdns | Out-Null
  }
}

$nameSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
$BlockedNames | ForEach-Object { [void]$nameSet.Add($_) }

$lastEnforce = [datetime]::MinValue
while ($true) {
  if (((Get-Date) - $lastEnforce).TotalSeconds -ge 60) {
    Set-Ifeo; Set-Hosts
    $lastEnforce = Get-Date
  }

  foreach ($p in Get-Process) {
    $kill = $nameSet.Contains($p.ProcessName)
    if (-not $kill -and $p.Path) {
      foreach ($frag in $BlockedPathFragments) {
        if ($p.Path.IndexOf($frag, [StringComparison]::OrdinalIgnoreCase) -ge 0) { $kill = $true; break }
      }
    }
    if ($kill) {
      Stop-Process -Id $p.Id -Force
      Write-Log ("Killed {0} ({1})" -f $p.ProcessName, $p.Path)
    }
  }
  Start-Sleep -Seconds 3
}
'@

Set-Content -Path $Watchdog -Value $watchdogContent -Encoding UTF8

# Lock the folder down: only SYSTEM and Administrators may modify it.
icacls $InstallDir /inheritance:r /grant:r 'SYSTEM:(OI)(CI)F' 'Administrators:(OI)(CI)F' 'Users:(OI)(CI)RX' | Out-Null

# ---------------------------------------------------------------------------
# Scheduled task: start at boot as SYSTEM, re-check every 5 minutes, never stop.
# ---------------------------------------------------------------------------
$action    = New-ScheduledTaskAction -Execute 'powershell.exe' `
               -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Watchdog`""
$atBoot    = New-ScheduledTaskTrigger -AtStartup
$repeat    = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) `
               -RepetitionInterval (New-TimeSpan -Minutes 5)
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
               -StartWhenAvailable -MultipleInstances IgnoreNew `
               -ExecutionTimeLimit ([TimeSpan]::Zero) `
               -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1)

Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger @($atBoot, $repeat) `
  -Principal $principal -Settings $settings -Description 'Blocks game launchers and games.' | Out-Null
Start-ScheduledTask -TaskName $TaskName

Write-Host ''
Write-Host 'GameBlock installed.' -ForegroundColor Green
Write-Host "  Watchdog : $Watchdog (task '$TaskName', runs as SYSTEM at every boot)"
Write-Host "  Log      : $InstallDir\blocked.log"
Write-Host '  Launchers are blocked from starting, store sites are blocked in the hosts file,'
Write-Host '  and anything running from a game folder is killed within ~3 seconds.'
