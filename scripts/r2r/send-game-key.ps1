param(
    [Parameter(Mandatory = $true)][int]$WindowHandle,
    [Parameter(Mandatory = $true)][ValidateSet('Left','Right','Up','Down','A','E','Q','W','R','F','V','Escape','Enter','Space','UpRight','UpLeft','DownRight','DownLeft')][string]$Key,
    [int]$HoldMilliseconds = 100
)

$ErrorActionPreference = 'Stop'
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class GameKeyInput {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
'@
$codes = @{
    Left   = @(0x25, 0x4B, 0x01)
    Right  = @(0x27, 0x4D, 0x01)
    Up     = @(0x26, 0x48, 0x01)
    Down   = @(0x28, 0x50, 0x01)
    A      = @(0x41, 0x1E, 0x00)
    E      = @(0x45, 0x12, 0x00)
    Q      = @(0x51, 0x10, 0x00)
    W      = @(0x57, 0x11, 0x00)
    R      = @(0x52, 0x13, 0x00)
    F      = @(0x46, 0x21, 0x00)
    V      = @(0x56, 0x2F, 0x00)
    Escape = @(0x1B, 0x01, 0x00)
    Enter  = @(0x0D, 0x1C, 0x00)
    Space  = @(0x20, 0x39, 0x00)
}
if ([GameKeyInput]::GetForegroundWindow().ToInt64() -ne $WindowHandle) {
    throw "Game window is not foreground: $WindowHandle"
}
$combination = switch ($Key) {
    'UpRight' { @('Up','Right') }
    'UpLeft' { @('Up','Left') }
    'DownRight' { @('Down','Right') }
    'DownLeft' { @('Down','Left') }
    default { @($Key) }
}
$pressed = [Collections.Generic.List[object]]::new()
try {
    foreach ($keyName in $combination) {
        if ([GameKeyInput]::GetForegroundWindow().ToInt64() -ne $WindowHandle) {
            throw "Game lost foreground before keydown: $WindowHandle"
        }
        $code = $codes[$keyName]
        [GameKeyInput]::keybd_event([byte]$code[0], [byte]$code[1], [uint32]$code[2], [UIntPtr]::Zero)
        $pressed.Add($code)
    }
    $inputClock = [Diagnostics.Stopwatch]::StartNew()
    $boundedDuration = [Math]::Max(40, $HoldMilliseconds)
    while ($inputClock.ElapsedMilliseconds -lt $boundedDuration) {
        if ([GameKeyInput]::GetForegroundWindow().ToInt64() -ne $WindowHandle) {
            throw "Game lost foreground; releasing $Key after $($inputClock.ElapsedMilliseconds) ms"
        }
        $remainingDuration = $boundedDuration - $inputClock.ElapsedMilliseconds
        Start-Sleep -Milliseconds ([Math]::Min(20, [Math]::Max(1, $remainingDuration)))
    }
} finally {
    foreach ($code in $pressed) {
        [GameKeyInput]::keybd_event([byte]$code[0], [byte]$code[1], [uint32]($code[2] -bor 0x02), [UIntPtr]::Zero)
    }
}
"sent=$Key duration=$HoldMilliseconds"
