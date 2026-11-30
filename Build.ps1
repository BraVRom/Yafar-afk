# Build a standalone YAFAR executable on Windows PowerShell 5.1.
[CmdletBinding()]
param([string]$Version = '1.2.0')
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw 'Expected a semantic version such as 1.2.0.' }
if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Run with Windows PowerShell 5.1.' }
$root = $PSScriptRoot
$source = [IO.File]::ReadAllText((Join-Path $root 'Yafar.ps1'))
$marker = '$embeddedAssets = @{} # EMBEDDED_ASSETS'
if ([regex]::Matches($source, [regex]::Escape($marker)).Count -ne 1) { throw 'Missing or duplicate embedded asset marker.' }
$entries = foreach ($name in @('background.png','xp.png','logo.ico','reminder.wav')) {
    $path = Join-Path (Join-Path $root 'Assets') $name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing asset: $path" }
    $data = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
    "    '$name' = '$data'"
}
$source = $source.Replace($marker, ('$embeddedAssets = @{' + "`r`n" + ($entries -join "`r`n") + "`r`n}"))
Import-Module ps2exe -ErrorAction Stop
$dist = Join-Path $root 'dist'
[void](New-Item -ItemType Directory -Path $dist -Force)
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('Yafar-build-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $tmp)
try {
    $embeddedScript = Join-Path $tmp 'Yafar-embedded.ps1'
    [IO.File]::WriteAllText($embeddedScript,$source,[Text.UTF8Encoding]::new($true))
    $tokens = $null; $parseErrors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($embeddedScript,[ref]$tokens,[ref]$parseErrors)
    if ($parseErrors.Count -gt 0) { throw ($parseErrors | Out-String) }
    $exe = Join-Path $tmp 'Yafar.exe'
    Invoke-PS2EXE -InputFile $embeddedScript -OutputFile $exe -IconFile (Join-Path $root 'Assets\logo.ico') -NoConsole -STA -Title 'YAFAR' -Product 'YAFAR' -Version "$Version.0" -Company 'Br4hx'
    if (-not (Test-Path -LiteralPath $exe -PathType Leaf) -or (Get-Item -LiteralPath $exe).Length -lt 1024) { throw 'Compilation failed.' }
    $target = Join-Path $dist "Yafar-v$Version.exe"
    Copy-Item -LiteralPath $exe -Destination $target -Force
    Copy-Item -LiteralPath $exe -Destination (Join-Path $root 'Yafar.exe') -Force
    $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $(Split-Path $target -Leaf)" | Set-Content -LiteralPath "$target.sha256" -Encoding ASCII
    Write-Host "Built: $target" -ForegroundColor Green
    Write-Host "SHA256: $hash"
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
