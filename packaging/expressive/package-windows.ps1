$ErrorActionPreference = 'Stop'
function Assert-Pe64([string] $Path) {
  $stream = [IO.File]::OpenRead($Path)
  try {
    $reader = [IO.BinaryReader]::new($stream)
    if ($reader.ReadUInt16() -ne 0x5a4d) { throw "Invalid DOS header: $Path" }
    $stream.Position = 0x3c
    $offset = $reader.ReadUInt32()
    if ($offset -gt ($stream.Length - 6)) { throw "Invalid PE offset: $Path" }
    $stream.Position = $offset
    if ($reader.ReadUInt32() -ne 0x00004550 -or $reader.ReadUInt16() -ne 0x8664) { throw "Not an AMD64 PE: $Path" }
  } finally { $stream.Dispose() }
}
$root = (Resolve-Path 'out/Debug').Path
$out = (New-Item -ItemType Directory 'windows-x64-artifact').FullName
$paths = @('Telegram.exe','Updater.exe','modules/x64/TelegramWidgetHelper.exe')
foreach ($rel in $paths) {
  $src = Join-Path $root $rel
  Assert-Pe64 $src
  $dst = Join-Path $out $rel
  New-Item -Force -ItemType Directory (Split-Path $dst) | Out-Null
  Copy-Item -LiteralPath $src -Destination $dst
}
Copy-Item -LiteralPath 'LICENSE' -Destination $out
Copy-Item -LiteralPath 'LEGAL' -Destination $out
$paths | ForEach-Object { "{0}  {1}" -f (Get-FileHash (Join-Path $out $_) -Algorithm SHA256).Hash.ToLowerInvariant(), $_ } |
   Set-Content (Join-Path $out 'SHA256SUMS.txt') -Encoding ascii
"Windows x64 debug/test-API build. Not an official or signed release." | Set-Content (Join-Path $out 'BUILD.txt')
"Source: $env:GITHUB_SHA" | Add-Content (Join-Path $out 'BUILD.txt')
