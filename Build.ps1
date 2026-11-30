# Build YAFAR on Windows PowerShell 5.1.
[CmdletBinding()]
param([string]$Version = '1.1.0')
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw 'Expected a semantic version such as 1.1.0.' }
if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Run this script with Windows PowerShell 5.1 (powershell.exe).' }
$root = $PSScriptRoot
foreach ($file in @('Yafar.ps1','Assets\logo.ico','Assets\background.png','Assets\xp.png','Assets\reminder.wav')) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) { throw "Missing required file: $file" }
}
$tokens = $null; $parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $root 'Yafar.ps1'), [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) { throw ($parseErrors | Out-String) }
Import-Module ps2exe -ErrorAction Stop
$dist = Join-Path $root 'dist'
[void](New-Item -ItemType Directory -Path $dist -Force)
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('Yafar-build-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $tmp)
try {
    $exe = Join-Path $tmp 'Yafar.exe'
    Invoke-PS2EXE -InputFile (Join-Path $root 'Yafar.ps1') -OutputFile $exe -IconFile (Join-Path $root 'Assets\logo.ico') -NoConsole -STA -Title 'YAFAR' -Product 'YAFAR' -Version "$Version.0" -Company 'Br4hx'
    if (-not (Test-Path -LiteralPath $exe -PathType Leaf) -or (Get-Item -LiteralPath $exe).Length -lt 1024) { throw 'Compilation did not produce a valid-sized executable.' }
    Copy-Item -LiteralPath (Join-Path $root 'Assets') -Destination $tmp -Recurse
    $zip = Join-Path $tmp "Yafar-v$Version-portable.zip"
    Compress-Archive -LiteralPath @($exe,(Join-Path $tmp 'Assets')) -DestinationPath $zip -Force
    Copy-Item -LiteralPath $exe -Destination (Join-Path $root 'Yafar.exe') -Force
    $target = Join-Path $dist "Yafar-v$Version-portable.zip"
    Copy-Item -LiteralPath $zip -Destination $target -Force
    $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $(Split-Path $target -Leaf)" | Set-Content -LiteralPath "$target.sha256" -Encoding ASCII
    Write-Host "Built: $target" -ForegroundColor Green
    Write-Host "SHA256: $hash"
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
