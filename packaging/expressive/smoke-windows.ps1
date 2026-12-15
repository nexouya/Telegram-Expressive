$ErrorActionPreference = 'Stop'
$evidence = (New-Item -ItemType Directory 'windows-x64-startup').FullName
$binary = (Resolve-Path 'windows-x64-artifact/Telegram.exe').Path
$profile = (New-Item -ItemType Directory (Join-Path $env:RUNNER_TEMP ("expressive-smoke-" + [Guid]::NewGuid().ToString('N')))).FullName
$rules = [Collections.Generic.List[object]]::new()
$process = $null
$status = [ordered]@{ started = $false; windowObserved = $false; network = 'not started'; startupOK = $false; architecture = 'Windows x64'; sha256 = (Get-FileHash $binary).Hash.ToLowerInvariant() }
try {
  if ((Get-NetFirewallProfile | Where-Object { -not $_.Enabled }).Count -gt 0) {
    throw 'Firewall not enabled for every profile: do not launch the test app'
  }
  foreach ($program in @($binary, (Resolve-Path 'windows-x64-artifact/Updater.exe').Path, (Resolve-Path 'windows-x64-artifact/modules/x64/TelegramWidgetHelper.exe').Path)) {
    foreach ($direction in @('Inbound', 'Outbound')) {
      $name = 'Expressive CI ' + [Guid]::NewGuid().ToString('N')
      $rules.Add((New-NetFirewallRule -DisplayName $name -Direction $direction -Action Block -Program $program -Profile Any -Enabled True -ErrorAction Stop))
    }
  }
  $status.network = 'blocked via disposable runner firewall'
  $info = [Diagnostics.ProcessStartInfo]::new($binary)
  $info.WorkingDirectory = $profile
  $info.UseShellExecute = $false
  foreach ($arg in @('-noupdate','-workdir',$profile)) { $info.ArgumentList.Add($arg) }
  $process = [Diagnostics.Process]::Start($info)
  $status.started = $true
  $deadline = [DateTime]::UtcNow.AddSeconds(65)
  while ([DateTime]::UtcNow -lt $deadline) {
    $process.Refresh()
    if ($process.HasExited) { throw "Telegram exited before opening a window (code $($process.ExitCode))" }
    if ($process.MainWindowHandle -ne 0) {
      $status.windowObserved = $true
      $status.windowTitle = $process.MainWindowTitle
      break
    }
    Start-Sleep -Seconds 1
  }
  if (-not $status.windowObserved) { throw 'No top-level window was observed on this runner desktop' }
  Start-Sleep -Seconds 8
  $process.Refresh()
  if ($process.HasExited -or $process.MainWindowHandle -eq 0) { throw 'Window did not remain up' }
  $status.startupOK = $true
} catch {
  $status.failure = $_.Exception.Message
  throw
} finally {
  if ($null -ne $process -and -not $process.HasExited) { $process.Kill($true); $process.WaitForExit(10000) | Out-Null }
  foreach ($rule in $rules) { Remove-NetFirewallRule -Name $rule.Name -ErrorAction SilentlyContinue }
  $status | ConvertTo-Json | Set-Content (Join-Path $evidence 'startup.json') -Encoding utf8
}
