$ErrorActionPreference = 'Stop'

$mysqladmin = 'C:\Program Files\MySQL\MySQL Server 8.4\bin\mysqladmin.exe'

if (-not (Test-Path -LiteralPath $mysqladmin)) {
  throw "mysqladmin.exe was not found at $mysqladmin"
}

try {
  & $mysqladmin -h 127.0.0.1 -P 3306 -u root shutdown
  Write-Output 'MySQL stopped'
} catch {
  Write-Output 'MySQL was not running or could not be stopped with mysqladmin'
}
