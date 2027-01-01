param($name, $first, $then, $wait)
$h = "$env:LOCALAPPDATA\Programs\Sloppyslop"; $o = "$PWD\result-$name"; New-Item -ItemType Directory -Force $o | Out-Null
function Shot($n) { try { Add-Type -AssemblyName System.Windows.Forms, System.Drawing; $s = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object System.Drawing.Bitmap $s.Width, $s.Height; [System.Drawing.Graphics]::FromImage($b).CopyFromScreen($s.Location, [System.Drawing.Point]::Empty, $s.Size); $b.Save("$o\$n.png") } catch { "no picture: $_" } }
function State($n) { "== $n $(Get-Date -Format T)"; Get-Process Sloppyslop* -ErrorAction SilentlyContinue | ForEach-Object { "$($_.ProcessName) $($_.MainModule.FileVersionInfo.FileVersion) $([int]($_.WorkingSet64/1MB)) MB" }; Get-ChildItem $h -ErrorAction SilentlyContinue | ForEach-Object { $v = if ($_.Extension -eq '.exe') { [Reflection.AssemblyName]::GetAssemblyName($_.FullName).Version }; "  $($_.Name) $($_.Length) $v" }; if (Test-Path "$h\bad.txt") { "  bad: $(Get-Content "$h\bad.txt")" } }
& {
  [Environment]::OSVersion.VersionString; Start-Process "$PWD\files\$first"; Start-Sleep 40; State "installed $first"; Shot 1
  Start-Sleep $wait; State "after waiting"; Shot 2
  if ($name -eq 'stuck') { Start-Process "$h\Sloppyslop.exe"; Start-Sleep 30; State 'double-clicked again' }
  if ($then) { Start-Process "$PWD\files\$then"; Start-Sleep 45; State "installed $then over it"; Shot 3 }
  "== log"; Get-Content "$h\log.txt" -Encoding UTF8
} *>&1 | Out-File "$o\out.txt" -Encoding utf8 -Width 300
