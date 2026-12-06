param(
    [string]$GameRoot = 'D:\Funkin',
    [string]$Lib = "$PSScriptRoot\..\BetterAlphabet"
)
$ErrorActionPreference = 'Stop'

# Make a classes.info file for this mod too.
$source = "$PSScriptRoot\cppia-src"
$declaration = '^\s*(@:\S+\s+)*(private\s+)?((final|extern|abstract)\s+)*(enum\s+abstract|class|interface|abstract|enum)\s+([A-Z]\w*)'
$classes = foreach ($file in Get-ChildItem $source -Recurse -Filter '*.hx') {
    $module = $file.BaseName
    $package = ''
    foreach ($line in Get-Content $file.FullName) {
        if ($line -match '^\s*package\s+([\w.]+)\s*;') {
            $package = $Matches[1] + '.'
        }
        elseif ($line -match $declaration) {
            $hidden = $Matches[2]
            $kind = $Matches[5]
            $name = $Matches[6]
            if ($kind -like '*abstract') { "class ${package}_${module}.${name}_Impl_" }
            elseif ($hidden) { "$kind ${package}_${module}.$name" }
            else { "$kind $package$name" }
        }
    }
}
[IO.File]::WriteAllText("$PSScriptRoot\funkbucks_classes.info", (($classes | Sort-Object -Unique) -join "`n") + "`n")

$sdk = "$GameRoot\sdk\windows\release"
$staged = "$env:TEMP\funkbucks-sdk"
New-Item -ItemType Directory -Force $staged | Out-Null

# 1. the game's class list, plus the library's
$classes = (Get-Content "$sdk\export_classes.info") + (Get-Content "$Lib\ba_classes.info")
[IO.File]::WriteAllText("$staged\export_classes.info", (($classes | Select-Object -Unique) -join "`n") + "`n")

# 2. the game's compiler settings, plus the library's source
$hxml = (Get-Content "$sdk\cppia.hxml") + "-cp $Lib\cppia-src"
[IO.File]::WriteAllText("$staged\cppia.hxml", ($hxml -join "`n") + "`n")

# 3. build against the copied sdk
& "$GameRoot\scripts\cppia\build_cppia.ps1" --sdk $staged $GameRoot $source "$PSScriptRoot\scripts\FunkBucks.cppia"