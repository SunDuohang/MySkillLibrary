param(
    [string[]]$DataFiles,
    [string]$OutFile,
    [string]$HeaderFile
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$dir   = Split-Path -Parent $PSScriptRoot
$build = $PSScriptRoot

# Default input: this project's vetted files if present, else any formulas_data*.txt.
# The vetted list is preferred so a bare run never mixes in an OCR-generated file.
if (-not $DataFiles -or $DataFiles.Count -eq 0) {
    $preferred = @('formulas_data.txt','formulas_data_b2.txt','formulas_data_b3.txt','formulas_data_b4.txt') |
                 ForEach-Object { Join-Path $build $_ } |
                 Where-Object { Test-Path -LiteralPath $_ }
    if ($preferred) {
        $DataFiles = $preferred
    } else {
        $DataFiles = Get-ChildItem -Path $build -Filter 'formulas_data*.txt' |
                     Sort-Object Name | ForEach-Object { $_.FullName }
    }
}
if (-not $OutFile)    { $OutFile    = Join-Path $dir 'formulas.md' }
if (-not $HeaderFile) { $HeaderFile = Join-Path $build 'header.md' }

# [System.IO.File] uses the process CWD, not PowerShell's location; make OutFile absolute.
if (-not [System.IO.Path]::IsPathRooted($OutFile)) {
    $OutFile = Join-Path (Get-Location).Path $OutFile
}

$entries = @()
foreach ($f in $DataFiles) {
    foreach ($line in (Get-Content -LiteralPath $f -Encoding UTF8)) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        $parts = $line -split '\|\|\|', 2
        if ($parts.Count -lt 2) { continue }
        $name  = $parts[0].Trim()
        $latex = $parts[1]
        $num   = [int]($name -replace '\D','')
        $entries += [PSCustomObject]@{ Name = $name; Num = $num; Latex = $latex }
    }
}
$entries = $entries | Sort-Object Num

$ci = [System.Globalization.CultureInfo]::InvariantCulture
$sb = New-Object System.Text.StringBuilder

if ($HeaderFile -and (Test-Path -LiteralPath $HeaderFile)) {
    foreach ($h in (Get-Content -LiteralPath $HeaderFile -Encoding UTF8)) { [void]$sb.AppendLine($h) }
    [void]$sb.AppendLine('')
}

foreach ($e in $entries) {
    $png = Join-Path $dir ($e.Name + '.png')
    $w = 3.00
    if (Test-Path -LiteralPath $png) {
        $img = [System.Drawing.Image]::FromFile($png)
        $pw  = $img.Width
        $img.Dispose()
        $win = [Math]::Round([Math]::Min($pw / 150.0, 6.0), 2)
        if ($win -lt 0.30) { $win = 0.30 }
        $w = $win
    }
    $pathFwd = $png -replace '\\','/'
    $wstr = $w.ToString('0.00', $ci)
    [void]$sb.AppendLine('**' + $e.Name + '.png**')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('![](' + $pathFwd + '){width=' + $wstr + 'in}')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('$$' + $e.Latex + '$$')
    [void]$sb.AppendLine('')
}

$enc = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($OutFile, $sb.ToString(), $enc)
Write-Output ('Entries: ' + $entries.Count)
Write-Output ('Markdown: ' + $OutFile)
