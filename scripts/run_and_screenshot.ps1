# Builds the app without Visual Studio, sets up a demo database and saves a screenshot of every form.
# Run in Windows PowerShell from the repository root:
#   powershell -ExecutionPolicy Bypass -STA -File .\scripts\run_and_screenshot.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

$root  = Split-Path $PSScriptRoot -Parent
$src   = Join-Path $root 'src\AirlineManagementSystem'
$build = Join-Path $env:TEMP 'airline_build'
$shots = Join-Path $root 'docs\screenshots'
$demoDb = 'AirlineDemoDb'   # separate database, your AirlineDb is not touched

$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { throw 'C# compiler not found (.NET Framework 4.x is required).' }
if (-not (Get-Command sqllocaldb -ErrorAction SilentlyContinue)) {
    throw 'SQL Server LocalDB is not installed. Install "SQL Server Express LocalDB", reopen PowerShell and run again.'
}

# 1. Database
sqllocaldb create MSSQLLocalDB 2>$null | Out-Null
sqllocaldb start MSSQLLocalDB | Out-Null
function Invoke-Sql($db, $sql) {
    $con = New-Object System.Data.SqlClient.SqlConnection "Data Source=(LocalDB)\MSSQLLocalDB;Initial Catalog=$db;Integrated Security=True;Connect Timeout=60"
    $con.Open()
    try { $cmd = $con.CreateCommand(); $cmd.CommandText = $sql; [void]$cmd.ExecuteNonQuery() }
    finally { $con.Close() }
}
Invoke-Sql 'master' "IF DB_ID('$demoDb') IS NULL CREATE DATABASE $demoDb"
foreach ($file in 'schema.sql', 'demo_data.sql') {
    $text = Get-Content (Join-Path $root "database\$file") -Raw
    foreach ($batch in ($text -split '(?m)^\s*GO\s*$')) {
        if ($batch.Trim()) { Invoke-Sql $demoDb $batch }
    }
}

# 2. Build a temporary copy that points to the demo database
Remove-Item $build -Recurse -Force -ErrorAction SilentlyContinue
New-Item $build -ItemType Directory | Out-Null
Copy-Item "$src\*" $build -Recurse
foreach ($f in Get-ChildItem $build -Filter *.cs) {
    $code = [IO.File]::ReadAllText($f.FullName)
    $code = $code.Replace('Initial Catalog=AirlineDb;', "Initial Catalog=$demoDb;")
    [IO.File]::WriteAllText($f.FullName, $code)
}

$resArgs = @()
foreach ($resx in Get-ChildItem $build -Filter *.resx -Recurse) {
    if ($resx.DirectoryName -like '*Properties') { $name = "AirlineManagementSystem.Properties.$($resx.BaseName)" }
    else { $name = "AirlineManagementSystem.$($resx.BaseName)" }
    $out = Join-Path $build "$name.resources"
    $reader = New-Object System.Resources.ResXResourceReader $resx.FullName
    $reader.BasePath = $resx.DirectoryName
    $writer = New-Object System.Resources.ResourceWriter $out
    foreach ($entry in $reader.GetEnumerator()) { $writer.AddResource($entry.Key, $entry.Value) }
    $writer.Close(); $reader.Close()
    $resArgs += "/resource:$out"
}

$exe = Join-Path $build 'AirlineManagementSystem.exe'
$sources = Get-ChildItem $build -Filter *.cs -Recurse | ForEach-Object { $_.FullName }
$refs = 'System.dll','System.Core.dll','System.Data.dll','System.Drawing.dll','System.Windows.Forms.dll',
        'System.Xml.dll','System.Configuration.dll','Microsoft.CSharp.dll' | ForEach-Object { "/reference:$_" }
& $csc /nologo /target:winexe "/out:$exe" $refs $resArgs $sources
if ($LASTEXITCODE -ne 0) { throw 'Build failed. Copy the messages above.' }

# 3. Screenshots
New-Item $shots -ItemType Directory -Force | Out-Null
[System.Windows.Forms.Application]::EnableVisualStyles()
$asm = [Reflection.Assembly]::LoadFile($exe)
$forms = 'Login','AdminDashboard','EmployeeDashboard','AddPassenger','ViewPassenger','FlightTbl','ViewFlights','Ticket','CancellationTbl'
foreach ($n in $forms) {
    try {
        $form = [Activator]::CreateInstance($asm.GetType("AirlineManagementSystem.$n", $true))
        $form.StartPosition = 'CenterScreen'
        $form.Show()
        for ($i = 0; $i -lt 15; $i++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 100 }
        $bmp = New-Object System.Drawing.Bitmap $form.Width, $form.Height
        $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle 0, 0, $form.Width, $form.Height))
        $bmp.Save((Join-Path $shots "$n.png"), [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose(); $form.Close(); $form.Dispose()
        Write-Host "Saved $n.png"
    } catch { Write-Warning "$n : $($_.Exception.Message)" }
}

# 4. Open the app for manual testing
Write-Host 'Demo logins: admin / admin123 (Admin), emp1 / 1234 (Employee)'
Start-Process $exe
