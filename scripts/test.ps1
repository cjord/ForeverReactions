$ErrorActionPreference='Stop'
$root=Join-Path ([IO.Path]::GetTempPath()) ("fr-"+[guid]::NewGuid()+"\_forever_")
$base=Join-Path $root 'Interface\AddOns'
New-Item -ItemType Directory -Path $base -Force | Out-Null
$dest=Join-Path $base 'ForeverReactions'
$deploy=Join-Path $PSScriptRoot 'deploy-local.ps1'
& $deploy -GameRoot $root -WhatIf
if(Test-Path $dest){throw 'Dry run wrote files'}
& $deploy -GameRoot $root
Set-Content (Join-Path $dest 'old.txt') 'old'
& $deploy -GameRoot $root
if((Test-Path "$dest\old.txt") -or !(Test-Path "$root\FR-backup-*\old.txt") -or !(Test-Path "$dest\UI.lua")){throw 'Replacement or backup failed'}
Rename-Item "$dest\ForeverReactions.toc" 'unknown.txt'
$blocked=$false
try { & $deploy -GameRoot $root } catch { $blocked=$_.Exception.Message -like 'Unrecognized existing*' }
if(!$blocked){throw 'Unknown destination protection failed'}
Write-Host "Passed clean install, dry run, upgrade and unknown destination protection. Fixture: $root"
