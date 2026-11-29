param([Parameter(Mandatory=$true)][string]$GameRoot)
$ErrorActionPreference='Stop'
$GameRoot=(Resolve-Path -LiteralPath $GameRoot).Path
$managed=Join-Path $GameRoot 'EscapeFromTarkov_Data\Managed'
$bep=Join-Path $GameRoot 'BepInEx'
$runtime=Join-Path $GameRoot 'SPT_Runtime'
if (!(Test-Path (Join-Path $managed 'UnityEngine.CoreModule.dll'))) {throw 'Invalid game root (Managed folder not found)'}
if (!(Get-Command dotnet -ErrorAction SilentlyContinue)) {throw 'Install .NET 10 SDK first (not just runtime).'}
$common=@(Get-ChildItem -LiteralPath (Join-Path $bep 'plugins') -Recurse -Filter 'spt-common.dll' -File)
if ($common.Count -ne 1) {throw 'Expected exactly one spt-common.dll'}
$core=@(Get-ChildItem -LiteralPath $runtime -Recurse -Filter 'SPTarkov.Server.Core.dll' -File | Where-Object {$_.FullName -notmatch '[\\/]user[\\/]mods[\\/]'})
if ($core.Count -ne 1) {throw 'Expected exactly one server core DLL in SPT_Runtime'}
$server=$core[0].DirectoryName
foreach($name in @('SPTarkov.Common.dll','SPTarkov.DI.dll','SemanticVersioning.dll')) {if (!(Test-Path (Join-Path $server $name))) {throw "Missing server dependency: $name"}}
$clientProj=Join-Path $PSScriptRoot 'Client\Client.csproj'
$serverProj=Join-Path $PSScriptRoot 'Server\Server.csproj'
& dotnet build $clientProj -c Release "-p:ManagedPath=$managed" "-p:BepInExPath=$bep" "-p:CommonDll=$($common[0].FullName)"
if ($LASTEXITCODE -ne 0) {throw 'Client build failed; no installation package produced.'}
& dotnet build $serverProj -c Release "-p:ServerPath=$server"
if ($LASTEXITCODE -ne 0) {throw 'Server build failed; no installation package produced.'}
$stage=Join-Path $PSScriptRoot ('stage-'+[guid]::NewGuid().ToString('N'))
$clientDir=Join-Path $stage 'BepInEx\plugins\StashFireSelector'
$serverDir=Join-Path $stage 'SPT_Runtime\user\mods\StashFireSelector'
New-Item -ItemType Directory -Path $clientDir,$serverDir -Force | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'Client\bin\Release\netstandard2.1\StashFireSelector.Client.dll') $clientDir
Copy-Item (Join-Path $PSScriptRoot 'Server\bin\Release\net10.0\StashFireSelector.Server.dll') $serverDir
$zip=Join-Path $PSScriptRoot 'StashFireSelector-0.1.0-local.zip'
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -Force
Remove-Item -LiteralPath $stage -Recurse -Force
Write-Host "Build complete (not game-tested): $zip"
