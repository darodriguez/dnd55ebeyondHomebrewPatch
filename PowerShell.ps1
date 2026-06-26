$ErrorActionPreference = "Stop"

$gameRoot = "C:\SteamLibrary\steamapps\common\Baldurs Gate 3"
$module = "DnD55ePatch_2f27f083-3db2-48ac-b7bc-55b8fb32f4fd"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function New-OrReplaceDirectorySymlink {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Target
    )

    if (-not (Test-Path -LiteralPath $Target)) {
        throw "Symlink target does not exist: $Target"
    }

    if (Test-Path -LiteralPath $Path) {
        $item = Get-Item -LiteralPath $Path -Force
        if ($item.LinkType -eq "SymbolicLink" -or $item.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
            if ($item.Target -eq $Target) {
                return
            }
            Remove-Item -LiteralPath $Path -Force
        }
        else {
            throw "Refusing to replace non-symlink path: $Path"
        }
    }

    $parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    New-Item -ItemType SymbolicLink -Path $Path -Target $Target | Out-Null
}

New-OrReplaceDirectorySymlink `
    -Path (Join-Path $gameRoot "Data\Mods\$module") `
    -Target (Join-Path $repoRoot "Mods\$module")

New-OrReplaceDirectorySymlink `
    -Path (Join-Path $gameRoot "Data\Public\$module") `
    -Target (Join-Path $repoRoot "Public\$module")

New-OrReplaceDirectorySymlink `
    -Path (Join-Path $gameRoot "Data\Projects\$module") `
    -Target (Join-Path $repoRoot "Projects\$module")

New-OrReplaceDirectorySymlink `
    -Path (Join-Path $gameRoot "Data\Editor\Mods\$module") `
    -Target (Join-Path $repoRoot "Editor\Mods\$module")

Write-Host "Linked $module into $gameRoot\Data"
