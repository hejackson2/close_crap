# Run as Administrator if you want to ensure it can kill processes owned by other users
# This script closes only the desktop clients, not browser-based Webex

Write-Host "Closing Webex and Microsoft Teams desktop applications..." -ForegroundColor Cyan

# --- Cisco Webex Desktop Client ---
# Main Webex processes (these are the actual desktop app, not the browser)
$WebexProcesses = @(
    "WebexApp"      # Newer Webex app (2023+)
    "ciscowebex"    # Older naming
    "Webexmta"      # Webex Meetings desktop app
    "ptx"           # Webex Productivity Tools
    "atmgr"         # Webex App Hub / launcher
    "Webex"
    "Cisco Webex Meetings (32 bit)"
    "Webex ML Host"
    "CiscoCollabHost"
    "WebexHost"
    "wmlhost"
)

foreach ($proc in $WebexProcesses) {
    Get-Process -Name $proc -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "Stopping Webex process: $($_.Name) (ID: $($_.Id))"
        Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
    }
}

# --- Microsoft Teams (classic/desktop) ---
# The classic Teams (not the new "Teams for work/school" web-app version)
$TeamsProcesses = @(
    "Teams"         # Main Teams executable (both old and new Teams use this)
    "ms-teams"      # Sometimes appears as this
)

foreach ($proc in $TeamsProcesses) {
    Get-Process -Name $proc -ErrorAction SilentlyContinue | ForEach-Object {
        # Double-check it's not a browser tab pretending to be Teams (very rare, but safe)
        if ($_.Path -like "*Microsoft\Teams\*" -or $_.Path -like "*ms-teams*") {
            Write-Host "Stopping Microsoft Teams process: $($_.Name) (ID: $($_.Id))"
            Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
        }
    }
}

# --- New Microsoft Teams (Teams 2.0 / Teams for Windows) ---
# The new Teams client (2023+) uses a different executable
Get-Process -Name "ms-teams" -ErrorAction SilentlyContinue | Where-Object {
    $_.Path -like "*Microsoft\Teams\current\Teams.exe*" -or $_.Path -like "*ms-teams*"
} | ForEach-Object {
    Write-Host "Stopping New Microsoft Teams: $($_.Name) (ID: $($_.Id))"
    Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
}

Write-Host "Done. Webex and Teams desktop clients have been closed." -ForegroundColor Green
Write-Host "Any Webex meetings running in Chrome, Edge, Firefox, etc. remain open." -ForegroundColor Yellow
