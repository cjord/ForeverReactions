$ErrorActionPreference='Stop'
$root=Join-Path ([IO.Path]::GetTempPath()) ("fr-"+[guid]::NewGuid()+"\_forever_")
$base=Join-Path $root 'Interface\AddOns'
New-Item -ItemType Directory -Path $base -Force | Out-Null
$dest=Join-Path $base 'ForeverReactions'
$deploy=Join-Path $PSScriptRoot 'deploy-local.ps1'
& $deploy -GameRoot $root -WhatIf
if(Test-Path $dest){throw 'Dry run wrote files'}
& $deploy -GameRoot $root
foreach($asset in 'Reactions.tga','Launcher.tga'){
  $src=Join-Path (Split-Path $PSScriptRoot -Parent) "addon\$asset"
  $target=Join-Path $dest $asset
  if((Get-FileHash -LiteralPath $src).Hash -ne (Get-FileHash -LiteralPath $target).Hash){throw "Asset copy failed: $asset"}
  $bytes=[IO.File]::ReadAllBytes($target)
  if($bytes[2] -ne 2 -or $bytes[16] -ne 32 -or $bytes[17] -ne 8){throw "Invalid TGA header: $asset"}
  $w=[BitConverter]::ToUInt16($bytes,12); $h=[BitConverter]::ToUInt16($bytes,14)
  if($bytes.Length -ne (18+$w*$h*4)){throw "Invalid TGA size: $asset"}
}
Set-Content (Join-Path $dest 'old.txt') 'old'
& $deploy -GameRoot $root
if((Test-Path "$dest\old.txt") -or !(Test-Path "$root\FR-backup-*\old.txt") -or !(Test-Path "$dest\UI.lua")){throw 'Replacement or backup failed'}
Rename-Item "$dest\ForeverReactions.toc" 'unknown.txt'
$blocked=$false
try { & $deploy -GameRoot $root } catch { $blocked=$_.Exception.Message -like 'Unrecognized existing*' }
if(!$blocked){throw 'Unknown destination protection failed'}
Write-Host "Passed clean install, dry run, upgrade and unknown destination protection. Fixture: $root"

