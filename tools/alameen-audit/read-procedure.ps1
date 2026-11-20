# read-procedure.ps1 (ASCII only in source)
# Read-only. Prints the full SQL text of one stored procedure (default:
# prcGuid_Find) so it can be reviewed before anyone runs it.

$ErrorActionPreference = "Stop"
$cs = "Server=localhost;Database=AmnMwh26;Integrated Security=True;TrustServerCertificate=True"
$outDir = "$env:USERPROFILE\Desktop\AmnAudit"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$outFile = "$outDir\procedure-definition.txt"
$procName = "prcGuid_Find"

$conn = New-Object System.Data.SqlClient.SqlConnection($cs)
$conn.Open()
$cmd = $conn.CreateCommand()
$cmd.CommandTimeout = 60
$cmd.CommandText = "SELECT OBJECT_DEFINITION(OBJECT_ID(@p)) AS Def"
[void]$cmd.Parameters.AddWithValue("@p", $procName)
$result = $cmd.ExecuteScalar()
$conn.Close()

$result | Out-File -FilePath $outFile -Encoding UTF8
Write-Host ("Done. Written to: " + $outFile)
Write-Host ("Length: " + $result.Length + " characters")
