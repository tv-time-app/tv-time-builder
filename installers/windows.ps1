$ErrorActionPreference = 'Stop'
$compiler = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
if (!(Test-Path $compiler)) { $compiler = (Get-Command ISCC.exe).Source }
Expand-Archive tv-time-windows-x86_64.zip -DestinationPath payload
if ((Get-Content payload/SOURCE -First 1) -ne (git -C app rev-parse HEAD)) { throw "Unexpected revision" }
& $compiler "/DVersion=$env:VERSION" builder/installers/tv-time.iss
if ($LASTEXITCODE) { throw "Inno Setup failed" }
$exe = (Get-ChildItem dist/*.exe).FullName
$dest = Join-Path $env:LOCALAPPDATA 'Programs\TV Time'
if (Test-Path $dest) { throw "Requires a clean runner" }
function Run-Silent([string]$path) {
    $proc = Start-Process -FilePath $path -ArgumentList '/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART' -PassThru -Wait
    if ($proc.ExitCode) { throw "Exit code $($proc.ExitCode)" }
}
Run-Silent $exe
if ((Get-FileHash "$dest\tv-time.exe").Hash -ne (Get-FileHash payload/tv-time.exe).Hash) { throw "Binary mismatch" }
$shortcut = Join-Path ([Environment]::GetFolderPath("Programs")) 'TV Time.lnk'
if (!(Test-Path $shortcut)) { throw "Missing shortcut" }
Run-Silent "$dest\unins000.exe"
if ((Test-Path "$dest\tv-time.exe") -or (Test-Path $shortcut)) { throw "Uninstall incomplete" }
