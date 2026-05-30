$ErrorActionPreference = 'Stop'

$mysqlHome = 'C:\Program Files\MySQL\MySQL Server 8.4'
$mysqld = Join-Path $mysqlHome 'bin\mysqld.exe'
$dataDir = 'D:\Hariseninbootcamp\educourse_mysql_data'

function Test-PortOpen {
  param(
    [string] $HostName,
    [int] $Port
  )

  try {
    $client = [System.Net.Sockets.TcpClient]::new()
    $asyncResult = $client.BeginConnect($HostName, $Port, $null, $null)
    $connected = $asyncResult.AsyncWaitHandle.WaitOne(1000)

    if ($connected) {
      $client.EndConnect($asyncResult)
    }

    $client.Close()
    return $connected
  } catch {
    return $false
  }
}

if (-not (Test-Path -LiteralPath $mysqld)) {
  throw "mysqld.exe was not found at $mysqld"
}

if (Test-PortOpen -HostName '127.0.0.1' -Port 3306) {
  Write-Output 'MySQL is already running on 127.0.0.1:3306'
  exit 0
}

if (-not (Test-Path -LiteralPath $dataDir)) {
  New-Item -ItemType Directory -Force -Path $dataDir | Out-Null
  & $mysqld --no-defaults --initialize-insecure --console --basedir=$mysqlHome --datadir=$dataDir
}

$argString = "--no-defaults --basedir=`"$mysqlHome`" --datadir=`"$dataDir`" --port=3306 --bind-address=127.0.0.1 --mysqlx=0 --console"
Start-Process -FilePath $mysqld -ArgumentList $argString -WindowStyle Hidden
Start-Sleep -Seconds 5

if (-not (Test-PortOpen -HostName '127.0.0.1' -Port 3306)) {
  throw 'MySQL failed to start on 127.0.0.1:3306'
}

Write-Output 'MySQL started on 127.0.0.1:3306'
