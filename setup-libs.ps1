$ErrorActionPreference = 'Stop'
$lib = Join-Path $PSScriptRoot 'web\WEB-INF\lib'
New-Item -ItemType Directory -Force -Path $lib | Out-Null
$packages = @{
    'com/google/zxing/core/3.5.3/core-3.5.3.jar' = '8D8064C1636FDAEF7189DD9055C7D59950A8940A12F2293956446EC3C109FD82'
    'com/google/zxing/javase/3.5.3/javase-3.5.3.jar' = 'D65795B789EFAC8A2156CB2A4B648D20E58BFE03613165BB5DCE6870ECEF798E'
    'com/microsoft/sqlserver/mssql-jdbc/13.4.0.jre11/mssql-jdbc-13.4.0.jre11.jar' = 'E36F5237C1267983E5B88DC2169F6B9D7E50ECEEC6DC1CA31018E3877E14AF66'
}
foreach ($path in $packages.Keys) {
    $file = Join-Path $lib (Split-Path $path -Leaf)
    if ((Test-Path $file) -and (Get-FileHash $file).Hash -eq $packages[$path]) { continue }
    $temp = "$file.download"
    Invoke-WebRequest "https://repo.maven.apache.org/maven2/$path" -OutFile $temp -UseBasicParsing
    if ((Get-FileHash $temp).Hash -ne $packages[$path]) { throw "SHA256 mismatch: $path" }
    Move-Item -LiteralPath $temp -Destination $file -Force
}
Write-Output 'JDBC and ZXing are ready.'
