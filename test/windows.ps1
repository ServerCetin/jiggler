$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$env:JIGGLER_INTERVAL = '1'; $env:JIGGLER_IDLE = '2'
Add-Type -AssemblyName System.Windows.Forms
function Assert($ok, $message) { if (-not $ok) { & .\jiggler-off.cmd; throw "FAIL: $message" } }
function Idle { [double]::Parse((powershell -NoProfile -ExecutionPolicy Bypass -File windows\jiggler.ps1 idle), [Globalization.CultureInfo]::InvariantCulture) }

[Windows.Forms.Cursor]::Position = New-Object Drawing.Point 200, 150
Assert ((cmd /c jiggler-status) -match 'KAPALI') 'should start off'
Start-Sleep 5; $i = Idle; "off: idle $i"; Assert ($i -gt 4) 'idle time should grow while off'
$before = [Windows.Forms.Cursor]::Position
cmd /c jiggler-on
Assert ((.\jiggler-on.cmd) -match 'zaten acik') 'second start'
Assert ((.\jiggler-status.cmd) -match 'ACIK') 'status'
Start-Sleep 3
1..5 | ForEach-Object { Start-Sleep 1; $i = Idle; "on: idle $i"; Assert ($i -lt 3.5) 'idle time should stay low while on' }
powercfg /requests
$id = ((Get-Content "$env:LOCALAPPDATA\jiggler\pid") -split ' ')[0]
Assert ((.\jiggler-off.cmd) -match 'kapandi') 'off'
Assert ([Windows.Forms.Cursor]::Position -eq $before) 'cursor moved away'
Assert (-not (Get-Process -Id $id -ErrorAction SilentlyContinue)) 'process still running'
Assert ((.\jiggler-status.cmd) -match 'KAPALI') 'status after off'
Start-Sleep 5; $i = Idle; "off again: idle $i"; Assert ($i -gt 4) 'idle time should grow after off'
'PASS'
