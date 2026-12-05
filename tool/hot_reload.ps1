param(
  [string]$HotKey = 'r',
  [int]$WaitSeconds = 45,
  [string]$AppId = 'vn.phenikaa.bilingual_quiz_app'
)

# Script hot reload/restart cho app Flutter đang chạy.
#   -HotKey 'r'  -> hot reload  (giữ nguyên state)
#   -HotKey 'R'  -> hot restart (reset state, áp dụng đổi theme)
#
# Cách hoạt động: spawn `flutter attach` với stdin/stdout nối ống, đọc stdout
# theo thời gian thực để dò lệnh "Flutter run key commands" (báo đã kết nối),
# rồi ghi ký tự hot reload vào stdin.

$logFile = Join-Path $env:TEMP 'flutter_attach_out.log'
if (Test-Path $logFile) { Remove-Item $logFile -Force }

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = 'C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe'
$psi.Arguments = '--packages="C:\src\flutter\packages\flutter_tools\.dart_tool\package_config.json" "C:\src\flutter\bin\cache\flutter_tools.snapshot" attach --app-id ' + $AppId + ' --device-id emulator-5554'
$psi.WorkingDirectory = 'C:\Users\ADMIN\Desktop\FinalAPP'
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.RedirectStandardError = $true

$proc = New-Object System.Diagnostics.Process
$proc.StartInfo = $psi
$null = $proc.Start()

$writer = New-Object System.IO.StreamWriter($logFile, $false)
$writer.AutoFlush = $true

# Dùng event để dò stdout + stderr liên tục (không nghẽn buffer).
$onOut = Register-ObjectEvent -InputObject $proc -EventName OutputDataReceived -MessageData $writer -Action {
  if ($null -ne $EventArgs.Data) { $Event.MessageData.WriteLine($EventArgs.Data) }
}
$onErr = Register-ObjectEvent -InputObject $proc -EventName ErrorDataReceived -MessageData $writer -Action {
  if ($null -ne $EventArgs.Data) { $Event.MessageData.WriteLine($EventArgs.Data) }
}
$proc.BeginOutputReadLine()
$proc.BeginErrorReadLine()

# Chờ tới khi attach kết nối được (dò "Flutter run key commands").
$connected = $false
$deadline = (Get-Date).AddSeconds(60)
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Milliseconds 1000
  if ($proc.HasExited) { break }
  $txt = ''
  if (Test-Path $logFile) { $txt = Get-Content $logFile -Raw -ErrorAction SilentlyContinue }
  if ($txt -and ($txt -match 'Flutter run key commands' -or $txt -match 'Syncing files to device')) {
    $connected = $true
    break
  }
}

if (-not $connected) {
  Write-Output 'ATTACH_NOT_CONNECTED'
  if (Test-Path $logFile) { Write-Output (Get-Content $logFile -Raw) }
  try { $proc.Kill() } catch {}
  Unregister-Event -SourceIdentifier $onOut.Name -ErrorAction SilentlyContinue
  Unregister-Event -SourceIdentifier $onErr.Name -ErrorAction SilentlyContinue
  exit 1
}

Write-Output 'ATTACH_CONNECTED'
Start-Sleep -Seconds 2

# Gửi phím tắt hot reload / hot restart.
$proc.StandardInput.WriteLine($HotKey)
$proc.StandardInput.Flush()

Start-Sleep -Seconds $WaitSeconds

Write-Output '--- ATTACH LOG ---'
if (Test-Path $logFile) { Get-Content $logFile -Tail 40 }

try { $proc.Kill() } catch {}
Unregister-Event -SourceIdentifier $onOut.Name -ErrorAction SilentlyContinue
Unregister-Event -SourceIdentifier $onErr.Name -ErrorAction SilentlyContinue
