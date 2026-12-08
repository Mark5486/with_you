$ErrorActionPreference = 'Stop'
Copy-Item -Force -Recurse .\files\lib\* .\lib\
Copy-Item -Force -Recurse .\files\test\* .\test\
Write-Host 'with_you applied'
