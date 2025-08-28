# nowplaying.ps1 — Window-title bridge (no WinRT needed)
# Sends: Title|Artist|0|0 over serial

$comPort = "COM6"
$baud    = 9600

# Open serial
$sp = New-Object System.IO.Ports.SerialPort($comPort, $baud, 'None', 8, 'One')
$sp.NewLine = "`n"
$sp.Open()

# Win32 to read active window title
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class WinTitles {
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", SetLastError=true, CharSet=CharSet.Auto)]
  static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);
  public static string ActiveTitle() {
    var sb = new StringBuilder(512);
    IntPtr h = GetForegroundWindow();
    if (h == IntPtr.Zero) return "";
    GetWindowText(h, sb, sb.Capacity);
    return sb.ToString();
  }
}
"@

function Sanitize([string]$s){ if(-not $s){return ""}; ($s -replace '[^\x20-\x7E]','') }

function Split-TitleArtist([string]$t){
  if ($t -match " - ") {
    $parts = $t -split " - ", 2
    return @{ Title = $parts[0]; Artist = $parts[1] }
  } else {
    return @{ Title = $t; Artist = "" }
  }
}

try {
  while ($true) {
    $title = ""; $artist = ""

    # Prefer Spotify desktop window (updates with song)
    $spProc = Get-Process -Name spotify -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($spProc -and $spProc.MainWindowTitle) {
      $ti = $spProc.MainWindowTitle
      $pair = Split-TitleArtist $ti
      $title = $pair.Title; $artist = $pair.Artist
    } else {
      # Fallback to active window title (e.g., YouTube tab)
      $ti = [WinTitles]::ActiveTitle()
      $pair = Split-TitleArtist $ti
      $title = $pair.Title; $artist = $pair.Artist
    }

    $title  = Sanitize $title
    $artist = Sanitize $artist
    if ([string]::IsNullOrWhiteSpace($title)) { $title="(no media)" }

    $line = "{0}|{1}|0|0" -f $title, $artist
    if ($sp.IsOpen) { $sp.WriteLine($line) }

    Start-Sleep -Milliseconds 500
  }
}
finally {
  if($sp -and $sp.IsOpen){ $sp.Close() }
}
