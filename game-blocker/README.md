# GameBlock (Windows)

Blocks Steam, Epic Games, GOG, Battle.net, EA, Ubisoft, Rockstar, Riot, Xbox app,
Minecraft, Roblox and other launchers, plus any game they installed.

## Install
Double-click `install.bat` and accept the Administrator prompt
(or run `Install-GameBlock.ps1` from an Administrator PowerShell).

## What it does
1. **Stops launchers from starting** (Image File Execution Options redirect).
2. **Watchdog running as SYSTEM** from every boot: every 3 seconds it kills known
   launcher/game processes and anything running from a game folder
   (`steamapps`, `Epic Games`, `XboxGames`, `Riot Games`, `...\Games\`, etc.).
3. **Blocks store and download sites** in the hosts file.
4. Re-applies 1 and 3 every minute if someone removes them.

Kills are logged to `C:\ProgramData\GameBlock\blocked.log`.

## Making it stick
Any Administrator account can undo this. To make it truly permanent:
- Use a **standard (non-admin) account** for daily use.
- Let someone else set and keep the Administrator password.
- Delete `Uninstall-GameBlock.ps1` from your copy.

## Remove
Run `Uninstall-GameBlock.ps1` as Administrator.
