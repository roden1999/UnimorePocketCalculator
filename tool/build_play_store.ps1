[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$legacyProject = Join-Path $projectRoot 'Blazor Legacy\UnimorePocketCalculator\UnimorePocketCalculator.csproj'
$legacyKeystore = Join-Path $projectRoot 'Blazor Legacy\UnimorePocketCalculator\upc.keystore'

if (-not (Test-Path -LiteralPath $legacyProject)) {
    throw "Legacy release configuration was not found at $legacyProject"
}
if (-not (Test-Path -LiteralPath $legacyKeystore)) {
    throw "Legacy upload keystore was not found at $legacyKeystore"
}

$flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterCommand) {
    $siblingFlutter = Join-Path (Split-Path -Parent $projectRoot) 'flutter\bin\flutter.bat'
    if (Test-Path -LiteralPath $siblingFlutter) {
        $flutterExecutable = $siblingFlutter
    }
    else {
        throw 'Flutter is not on PATH and the sibling Flutter SDK was not found.'
    }
}
else {
    $flutterExecutable = $flutterCommand.Source
}

$projectXml = [xml](Get-Content -LiteralPath $legacyProject -Raw)
$readProperty = {
    param([string]$name)
    $match = Select-Xml -Xml $projectXml -XPath "//*[local-name()='$name']" | Select-Object -First 1
    if (-not $match) { throw "Missing $name in the legacy project." }
    $match.Node.InnerText
}

$env:UPC_KEYSTORE_PATH = $legacyKeystore
$env:UPC_KEY_ALIAS = & $readProperty 'AndroidSigningKeyAlias'

if ([string]::IsNullOrWhiteSpace($env:UPC_STORE_PASSWORD) -or
    [string]::IsNullOrWhiteSpace($env:UPC_KEY_PASSWORD)) {
    throw 'Set UPC_STORE_PASSWORD and UPC_KEY_PASSWORD in the current environment before building a signed release.'
}

Push-Location $projectRoot
try {
    & $flutterExecutable pub get
    if ($LASTEXITCODE -ne 0) {
        $packageConfig = Join-Path $projectRoot '.dart_tool\package_config.json'
        $pluginConfig = Join-Path $projectRoot '.flutter-plugins-dependencies'
        $pubspec = Join-Path $projectRoot 'pubspec.yaml'
        $resolvedRecently =
            (Test-Path -LiteralPath $packageConfig) -and
            (Test-Path -LiteralPath $pluginConfig) -and
            ((Get-Item -LiteralPath $packageConfig).LastWriteTimeUtc -ge (Get-Item -LiteralPath $pubspec).LastWriteTimeUtc)

        if (-not $resolvedRecently) { throw 'flutter pub get failed before resolving the Android dependencies.' }
        Write-Warning 'Flutter could not create optional Windows plugin symlinks. Continuing the Android-only build with the resolved packages.'
    }
    & $flutterExecutable build appbundle --release --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'Flutter release build failed.' }
    Write-Host 'Play Store bundle created at build\app\outputs\bundle\release\app-release.aab'
}
finally {
    Pop-Location
    Remove-Item Env:UPC_KEYSTORE_PATH -ErrorAction SilentlyContinue
    Remove-Item Env:UPC_KEY_ALIAS -ErrorAction SilentlyContinue
}
