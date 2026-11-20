# find-procedures.ps1 (ASCII only in source)
# Read-only. Lists stored procedures in AmnMwh26, especially recently
# created/modified ones, to locate a script the Al-Ameen programmer may
# have added (e.g. containing "ma" in its name). No changes are made.

$ErrorActionPreference = "Stop"
$cs = "Server=localhost;Database=AmnMwh26;Integrated Security=True;TrustServerCertificate=True"
$outDir = "$env:USERPROFILE\Desktop\AmnAudit"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$outFile = "$outDir\find-procedures.txt"

$conn = New-Object System.Data.SqlClient.SqlConnection($cs)
$conn.Open()
$cmd = $conn.CreateCommand()
$cmd.CommandTimeout = 60
$cmd.CommandText = "SELECT name, create_date, modify_date FROM sys.procedures ORDER BY modify_date DESC"
$ad = New-Object System.Data.SqlClient.SqlDataAdapter($cmd)
$dt = New-Object System.Data.DataTable
[void]$ad.Fill($dt)
$conn.Close()

$lines = @()
$lines += "ALL STORED PROCEDURES (newest modified first) - total: " + $dt.Rows.Count
foreach ($r in $dt.Rows) { $lines += ($r.name + "`t" + $r.create_date + "`t" + $r.modify_date) }

$lines | Out-File -FilePath $outFile -Encoding UTF8
Write-Host ("Done. Written to: " + $outFile)
Write-Host ("Total procedures: " + $dt.Rows.Count)
if ($dt.Rows.Count -gt 0) {
    Write-Host "Most recently modified:"
    $dt.Rows[0..([Math]::Min(9, $dt.Rows.Count-1))] | Format-Table -AutoSize
}
