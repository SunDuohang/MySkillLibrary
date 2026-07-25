# Batch math-OCR via Mathpix API: formula PNGs -> LaTeX data file (imageNN|||latex).
# Pure-script route, step 1 (option B). No Python required.
# Output feeds gen.ps1 -> pandoc, identical to the multimodal route.
#
# Keys come from environment variables (never hardcode / commit them):
#   $env:MATHPIX_APP_ID  = "<your_app_id>"
#   $env:MATHPIX_APP_KEY = "<your_app_key>"
#
# Examples:
#   .\ocr_mathpix.ps1 -Limit 3 -Out .\_build\formulas_sample.txt
#   .\ocr_mathpix.ps1 -Only image13,image31,image84
#
# NOTE: keep this file ASCII-only (PowerShell 5.1 mis-decodes BOM-less UTF-8).

param(
    [string]$ImgDir,
    [string]$Out,
    [int]$Limit = 0,
    [string]$Only = ""
)
$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$root = Split-Path -Parent $scriptDir
if (-not $ImgDir) { $ImgDir = $root }
if (-not $Out)    { $Out    = Join-Path $scriptDir 'formulas_data_ocr.txt' }

$appId  = $env:MATHPIX_APP_ID
$appKey = $env:MATHPIX_APP_KEY
if (-not $appId -or -not $appKey) {
    throw "Set MATHPIX_APP_ID / MATHPIX_APP_KEY environment variables first (do NOT hardcode keys)."
}
$headers = @{ app_id = $appId; app_key = $appKey }

$pngs = Get-ChildItem -LiteralPath $ImgDir -Filter *.png |
        Sort-Object { [int]($_.BaseName -replace '\D','') }
if ($Only) {
    $wanted = $Only -split ',' | ForEach-Object { $_.Trim() }
    $pngs = $pngs | Where-Object { $wanted -contains $_.BaseName }
}
if ($Limit -gt 0) { $pngs = $pngs | Select-Object -First $Limit }
if (-not $pngs)   { throw "No PNG matched in $ImgDir" }

$lines = New-Object System.Collections.Generic.List[string]
foreach ($p in $pngs) {
    $b64  = [Convert]::ToBase64String([IO.File]::ReadAllBytes($p.FullName))
    $body = @{ src = "data:image/png;base64,$b64"; formats = @('latex_styled') } | ConvertTo-Json
    $resp = Invoke-RestMethod -Uri 'https://api.mathpix.com/v3/text' -Method Post `
              -Headers $headers -ContentType 'application/json' -Body $body
    $latex = $resp.latex_styled
    $lines.Add("$($p.BaseName)|||$latex")
    Write-Host "[ok] $($p.BaseName) -> $latex"
}

if (-not [System.IO.Path]::IsPathRooted($Out)) { $Out = Join-Path (Get-Location).Path $Out }
$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Force $outDir | Out-Null
}
[IO.File]::WriteAllLines($Out, $lines, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "`nWrote $($lines.Count) entries -> $Out"
