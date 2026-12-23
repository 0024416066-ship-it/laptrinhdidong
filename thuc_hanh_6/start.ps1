$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$argsList=@('emulators:start','--project','demo-thuchanh6','--only','auth,database','--export-on-exit=./local-data')
if(Test-Path local-data/firebase-export-metadata.json){$argsList+='--import=./local-data'}
firebase @argsList
