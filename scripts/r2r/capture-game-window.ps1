param([int]$ProcessId, [string]$Target, [switch]$LeaveForeground)
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinScreen {
 [StructLayout(LayoutKind.Sequential)]
 public struct RECT {public int Left;public int Top;public int Right;public int Bottom;}
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
 [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
 [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint from, uint to, bool attach);
 [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
 [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h,int cmd);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h,out RECT r);
}
"@
[WinScreen]::SetProcessDPIAware()|Out-Null
$p=Get-Process -Id $ProcessId -ErrorAction Stop
$h=$p.MainWindowHandle
if($h -eq [IntPtr]::Zero){throw "No native window"}
$originalProcessStart=$p.StartTime
function Test-ExpectedGameWindow {
 $ownerProcessId=[uint32]0
 [WinScreen]::GetWindowThreadProcessId($h,[ref]$ownerProcessId)|Out-Null
 $currentProcess=Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
 return $null -ne $currentProcess -and $ownerProcessId -eq $ProcessId -and $currentProcess.StartTime -eq $originalProcessStart -and $currentProcess.MainWindowHandle -eq $h
}
if(-not (Test-ExpectedGameWindow)){throw "Game process/window identity changed before focus"}
$previous=[WinScreen]::GetForegroundWindow()
[WinScreen]::ShowWindow($h,9)|Out-Null
Start-Sleep -Milliseconds 300
$focused=[WinScreen]::SetForegroundWindow($h)
Start-Sleep -Seconds 2
if([WinScreen]::GetForegroundWindow() -ne $h){
 # A background PowerShell process may be denied foreground activation by Windows.
 # Join the existing input queues only for this verified HWND activation; do not
 # send any synthetic keys or clicks, and always detach before capturing.
 $focusSourceThread=[WinScreen]::GetCurrentThreadId()
 $focusProcessId=[uint32]0
 $foregroundThread=[WinScreen]::GetWindowThreadProcessId([WinScreen]::GetForegroundWindow(),[ref]$focusProcessId)
 $gameThread=[WinScreen]::GetWindowThreadProcessId($h,[ref]$focusProcessId)
 $attachedThreads=[Collections.Generic.List[uint32]]::new()
 try {
  foreach($focusThread in @($foregroundThread,$gameThread) | Select-Object -Unique){
   if($focusThread -ne 0 -and $focusThread -ne $focusSourceThread -and [WinScreen]::AttachThreadInput($focusSourceThread,$focusThread,$true)){
    $attachedThreads.Add($focusThread)
   }
  }
  [WinScreen]::ShowWindow($h,9)|Out-Null
  [WinScreen]::BringWindowToTop($h)|Out-Null
  $focused=[WinScreen]::SetForegroundWindow($h)
 } finally {
  foreach($focusThread in $attachedThreads){[WinScreen]::AttachThreadInput($focusSourceThread,$focusThread,$false)|Out-Null}
 }
 Start-Sleep -Milliseconds 300
}
if([WinScreen]::GetForegroundWindow() -ne $h -or -not (Test-ExpectedGameWindow)){
 throw "Game window is not foreground; refusing to save unverified screenshot"
}
$rect=New-Object WinScreen+RECT
[WinScreen]::GetWindowRect($h,[ref]$rect)|Out-Null
$w=[Math]::Min([Math]::Max($rect.Right-$rect.Left,1),1920)
$hgt=[Math]::Min([Math]::Max($rect.Bottom-$rect.Top,1),1080)
$bitmap=New-Object System.Drawing.Bitmap($w,$hgt)
$g=[System.Drawing.Graphics]::FromImage($bitmap)
try {
 $g.CopyFromScreen($rect.Left,$rect.Top,0,0,$bitmap.Size)
 if([WinScreen]::GetForegroundWindow() -ne $h -or -not (Test-ExpectedGameWindow)){
  throw "Game focus/process changed while capturing; refusing to save screenshot"
 }
 $bitmap.Save($Target,[System.Drawing.Imaging.ImageFormat]::Png)
} finally {
 $g.Dispose()
 $bitmap.Dispose()
}
if(-not $LeaveForeground -and $previous -ne [IntPtr]::Zero){[WinScreen]::SetForegroundWindow($previous)|Out-Null}
Write-Output ("WINDOW_TITLE="+$p.MainWindowTitle+" FOCUSED="+$focused+" RECT="+$rect.Left+","+$rect.Top+","+$w+","+$hgt)
Get-Item $Target|Select-Object Length,FullName
