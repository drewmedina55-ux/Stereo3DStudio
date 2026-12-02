# Stereo3D Studio setup - Fresh install helper: offers to move models from older Stereo3D Studio folders.
#
# Looks next to the new install folder (and one level deeper, e.g. "...\Stereo3DStudio_v1.4.1_Setup_Wizard\Stereo3D
# Studio") for older installs that have a models folder, asks before moving anything, never replaces a file that is
# already in the new install and never deletes anything (files it doesn't move stay where they are).
param([Parameter(Mandatory = $true)][string]$Target)

$ErrorActionPreference = "Continue"
Add-Type -AssemblyName System.Windows.Forms

$Target = [IO.Path]::GetFullPath($Target).TrimEnd('\')
$TargetModels = Join-Path $Target "models"
$Parent = Split-Path -Parent $Target
if (-not $Parent -or -not (Test-Path -LiteralPath $Parent)) { exit 0 }

function Is-Install($dir) {
    (Test-Path -LiteralPath (Join-Path $dir "models")) -and (
        (Test-Path -LiteralPath (Join-Path $dir "Stereo3DStudio.exe")) -or
        (Test-Path -LiteralPath (Join-Path $dir "installer\install.ps1")) -or
        (Test-Path -LiteralPath (Join-Path $dir "app\stereo3dstudio")))
}

$candidates = @()
foreach ($d in Get-ChildItem -LiteralPath $Parent -Directory -ErrorAction SilentlyContinue) {
    foreach ($c in @($d.FullName) + @(Get-ChildItem -LiteralPath $d.FullName -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })) {
        if ($c.TrimEnd('\') -ieq $Target) { continue }
        if (Is-Install $c) { $candidates += $c }
    }
}

foreach ($c in ($candidates | Select-Object -Unique)) {
    $src = Join-Path $c "models"
    $todo = @(Get-ChildItem -LiteralPath $src -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
        -not (Test-Path -LiteralPath (Join-Path $TargetModels $_.FullName.Substring($src.Length).TrimStart('\')))
    })
    if ($todo.Count -eq 0) { continue }
    $gb = [math]::Round((($todo | Measure-Object Length -Sum).Sum) / 1GB, 2)
    $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
    $ans = [System.Windows.Forms.MessageBox]::Show($owner,
        "An older Stereo3D Studio folder has $($todo.Count) model file(s) ($gb GB):`r`n`r`n$c`r`n`r`n" +
        "Move them into the new install?`r`n(Files already in the new folder are not replaced. Nothing is deleted.)",
        "Stereo3D Studio setup", [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question)
    $owner.Dispose()
    if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { Write-Host "Kept the models in $c"; continue }
    foreach ($f in $todo) {
        $dest = Join-Path $TargetModels $f.FullName.Substring($src.Length).TrimStart('\')
        if (Test-Path -LiteralPath $dest) { continue }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
        try { Move-Item -LiteralPath $f.FullName -Destination $dest -ErrorAction Stop; Write-Host "Moved model: $dest" }
        catch { Write-Host "Could not move $($f.FullName): $($_.Exception.Message)" }
    }
}
exit 0
