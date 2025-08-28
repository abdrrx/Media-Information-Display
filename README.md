# Arduino LCD Now Playing Display

This project shows the **currently playing song** on a 16x2 LCD using an Arduino Uno.  
A companion PowerShell script runs on Windows, grabs the track info, and streams it to the Arduino over USB.

---

## 📂 Files
- **NowPlaying.ino** — Arduino sketch for the LCD  
- **nowplaying.ps1** — PowerShell script that sends `Title|Artist|pos|dur` data over serial  

---

## ⚙️ Requirements
- Arduino Uno (or compatible)  
- 16x2 LCD (HD44780-compatible)  
- Breadboard + jumper wires  
- Potentiometer (≈10kΩ) for contrast  
- PowerShell 7 on Windows  

---

## 🚀 Usage
1. Upload `NowPlaying.ino` to the Arduino.  
2. Edit `nowplaying.ps1` → set `$comPort` to your Arduino port.  
3. Run the script in PowerShell 7 while playing music (Spotify, YouTube, etc.):  
   ```powershell
   pwsh -ExecutionPolicy Bypass -File .\nowplaying.ps1
