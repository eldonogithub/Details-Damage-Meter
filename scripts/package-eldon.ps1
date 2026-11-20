param(
    [Parameter(Mandatory=$true)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (Test-Path -LiteralPath $OutputPath) { throw 'Output path already exists' }
New-Item -ItemType Directory -Path $OutputPath | Out-Null
$archive = Join-Path $OutputPath 'source.zip'
git -C $repo archive --format=zip --prefix=DetailsEldon/ -o $archive HEAD
if ($LASTEXITCODE) { throw 'Source archive failed' }
Expand-Archive -LiteralPath $archive -DestinationPath $OutputPath
Remove-Item -LiteralPath $archive
$main = Join-Path $OutputPath 'DetailsEldon'
$plugins = Get-ChildItem -LiteralPath (Join-Path $main 'plugins') -Directory | Where-Object Name -like 'Details_*'
$names = [ordered]@{}
foreach ($plugin in $plugins) {
    $names[$plugin.Name] = $plugin.Name.Replace('Details_', 'DetailsEldon_')
}
foreach ($file in (Get-ChildItem -LiteralPath $main -Recurse -File | Where-Object Extension -in '.lua','.xml','.toc')) {
    $text = [IO.File]::ReadAllText($file.FullName)
    foreach ($old in $names.Keys) { $text = $text.Replace($old, $names[$old]) }
    $text = [regex]::Replace($text, '(?i)(Interface[\\/]+AddOns[\\/]+)Details(?=[\\/])', '${1}DetailsEldon')
    $text = $text.Replace('GetAddOnMetadata("Details",', 'GetAddOnMetadata("DetailsEldon",')
    $text = $text.Replace('addonName == "Details"', 'addonName == "DetailsEldon"')
    if ($file.Extension -eq '.toc') {
        $text = [regex]::Replace($text, '(?m)^## X-(Curse-Project-ID|Wago-ID):[^\r\n]*\r?\n', '')
        $text = [regex]::Replace($text, '(?m)^(## (?:RequiredDeps|Dependencies|OptionalDeps):.*)\bDetails\b', '${1}DetailsEldon')
        $text = $text.Replace('## Title: Details!', '## Title: Details! Eldon')
        $text = $text.Replace('@project-version@', 'Eldon-1.0.0')
    }
    [IO.File]::WriteAllText($file.FullName, $text, [Text.UTF8Encoding]::new($false))
}
foreach ($plugin in $plugins) {
    $newName = $names[$plugin.Name]
    foreach ($file in (Get-ChildItem -LiteralPath $plugin.FullName -File)) {
        if ($file.Name.Contains($plugin.Name)) {
            Rename-Item -LiteralPath $file.FullName -NewName $file.Name.Replace($plugin.Name,$newName)
        }
    }
    if (!(Resolve-Path -LiteralPath $plugin.FullName).Path.StartsWith("$main\plugins\",[StringComparison]::OrdinalIgnoreCase)) { throw 'Unexpected plugin path' }
    Move-Item -LiteralPath $plugin.FullName -Destination (Join-Path $OutputPath $newName)
}
Get-ChildItem -LiteralPath $main -File -Filter 'Details*.toc' | ForEach-Object {
    Rename-Item -LiteralPath $_.FullName -NewName $_.Name.Replace('Details','DetailsEldon')
}
foreach ($folder in (Get-ChildItem -LiteralPath $OutputPath -Directory)) {
    foreach ($toc in (Get-ChildItem -LiteralPath $folder.FullName -File -Filter '*.toc')) {
        foreach ($line in (Get-Content -LiteralPath $toc.FullName)) {
            $entry = $line.Trim()
            if ($entry -match '^[^#].*\.(lua|xml)$' -and !(Test-Path -LiteralPath (Join-Path $folder.FullName $entry))) { throw "Missing TOC entry: $entry" }
        }
    }
}
