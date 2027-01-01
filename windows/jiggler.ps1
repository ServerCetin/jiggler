# jiggler for Windows: nudges the mouse by 1 px when the user is idle and blocks sleep.
# Works with the PowerShell that ships with Windows (5.1); nothing to install.
param([ValidateSet('on', 'off', 'status', 'run', 'idle')][string]$Command = 'status')
$ErrorActionPreference = 'Stop'

$state = Join-Path $env:LOCALAPPDATA 'jiggler'
$pidFile = Join-Path $state 'pid'

# PID plus start time, so a reused PID is never mistaken for jiggler.
function Get-Daemon {
    if (-not (Test-Path $pidFile)) { return $null }
    $id, $started = (Get-Content $pidFile -Raw).Trim() -split ' '
    $process = Get-Process -Id $id -ErrorAction SilentlyContinue
    if ($process -and $process.StartTime.Ticks -eq [long]$started) { return $process }
    return $null
}

function Import-Native {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Threading;

public static class Jiggler {
    [StructLayout(LayoutKind.Sequential)] struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
    [StructLayout(LayoutKind.Sequential)] struct POINT { public int X; public int Y; }
    [StructLayout(LayoutKind.Sequential)] struct MOUSEINPUT {
        public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo;
    }
    [StructLayout(LayoutKind.Sequential)] struct INPUT { public uint type; public MOUSEINPUT mi; }

    [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO info);
    [DllImport("user32.dll")] static extern bool GetCursorPos(out POINT point);
    [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll", SetLastError = true)] static extern uint SendInput(uint count, INPUT[] inputs, int size);
    [DllImport("kernel32.dll")] static extern uint SetThreadExecutionState(uint flags);

    public static double IdleSeconds() {
        LASTINPUTINFO info = new LASTINPUTINFO();
        info.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
        GetLastInputInfo(ref info);
        return unchecked((uint)Environment.TickCount - info.dwTime) / 1000.0;
    }

    static void Move(int dx) {
        INPUT[] inputs = new INPUT[1];
        inputs[0].mi.dx = dx;
        inputs[0].mi.dwFlags = 0x0001; // MOUSEEVENTF_MOVE
        SendInput(1, inputs, Marshal.SizeOf(typeof(INPUT)));
    }

    public static void Run(double interval, double idle) {
        // ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED, released when the process ends.
        SetThreadExecutionState(0x80000003);
        while (true) {
            if (IdleSeconds() >= idle) {
                POINT point;
                bool known = GetCursorPos(out point);
                Move(1);
                Thread.Sleep(30);
                Move(-1);
                if (known) SetCursorPos(point.X, point.Y);
            }
            Thread.Sleep((int)(interval * 1000));
        }
    }
}
'@
}

function Get-Seconds([string]$name, [double]$default) {
    $value = [Environment]::GetEnvironmentVariable($name)
    if ($value) { return [double]::Parse($value, [Globalization.CultureInfo]::InvariantCulture) }
    return $default
}

switch ($Command) {
    'on' {
        $daemon = Get-Daemon
        if ($daemon) { "jiggler zaten acik (PID $($daemon.Id))"; break }
        New-Item -ItemType Directory -Force $state | Out-Null
        $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" run"
        $daemon = Start-Process powershell.exe -ArgumentList $arguments -WindowStyle Hidden -PassThru
        Start-Sleep -Seconds 2
        if ($daemon.HasExited) { "jiggler baslamadi. Hatayi gormek icin: powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" run"; exit 1 }
        Set-Content $pidFile "$($daemon.Id) $($daemon.StartTime.Ticks)"
        "jiggler acik (PID $($daemon.Id)). Kapatmak icin: jiggler-off"
    }
    'off' {
        $daemon = Get-Daemon
        if ($daemon) { Stop-Process -Id $daemon.Id -Force; 'jiggler kapandi' } else { 'jiggler zaten kapali' }
        Remove-Item $pidFile -ErrorAction SilentlyContinue
    }
    'status' {
        $daemon = Get-Daemon
        if ($daemon) { "jiggler ACIK (PID $($daemon.Id))" } else { 'jiggler KAPALI' }
    }
    'run' { Import-Native; [Jiggler]::Run((Get-Seconds 'JIGGLER_INTERVAL' 30), (Get-Seconds 'JIGGLER_IDLE' 25)) }
    'idle' { Import-Native; [Jiggler]::IdleSeconds().ToString([Globalization.CultureInfo]::InvariantCulture) }
}
