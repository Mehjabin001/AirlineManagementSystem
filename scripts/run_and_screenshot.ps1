$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'screenshot_log.txt'
function Say($m) { $m | Tee-Object -FilePath $log -Append | Write-Host }
Set-Content $log "Run started $(Get-Date)"

try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $root = Join-Path $PSScriptRoot 'AirlineManagementSystem'
    $zip  = Join-Path $PSScriptRoot 'AirlineManagementSystem.zip'
    if (Test-Path $zip) {
        Say "Extracting $zip"
        Remove-Item $root -Recurse -Force -ErrorAction SilentlyContinue
        Expand-Archive $zip -DestinationPath $PSScriptRoot -Force
    }
    $src    = Join-Path $root 'src\AirlineManagementSystem'
    $shots  = Join-Path $root 'docs\screenshots'
    $build  = Join-Path $env:TEMP 'airline_build'
    $demoDb = 'AirlineDemoDb'

    $csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    if (-not (Test-Path $csc)) { throw "csc.exe not found at $csc" }

    # ---------- 1. database ----------
    Say 'Starting LocalDB...'
    & sqllocaldb create MSSQLLocalDB 2>$null | Out-Null
    & sqllocaldb start  MSSQLLocalDB | Out-Null

    function Invoke-Sql($db, $sql) {
        $con = New-Object System.Data.SqlClient.SqlConnection `
            "Data Source=(LocalDB)\MSSQLLocalDB;Initial Catalog=$db;Integrated Security=True;Connect Timeout=60"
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
        Say "Applied $file"
    }

    # ---------- 2. build a temporary copy pointed at the demo database ----------
    Remove-Item $build -Recurse -Force -ErrorAction SilentlyContinue
    New-Item $build -ItemType Directory | Out-Null
    Copy-Item "$src\*" $build -Recurse
    foreach ($f in Get-ChildItem $build -Filter *.cs) {
        $code = [IO.File]::ReadAllText($f.FullName)
        [IO.File]::WriteAllText($f.FullName, $code.Replace('Initial Catalog=AirlineDb;', "Initial Catalog=$demoDb;"))
    }

    $resArgs = @()
    foreach ($resx in Get-ChildItem $build -Filter *.resx -Recurse) {
        if ($resx.DirectoryName -like '*Properties') { $name = "AirlineManagementSystem.Properties.$($resx.BaseName)" }
        else { $name = "AirlineManagementSystem.$($resx.BaseName)" }
        $out    = Join-Path $build "$name.resources"
        $reader = New-Object System.Resources.ResXResourceReader $resx.FullName
        $reader.BasePath = $resx.DirectoryName
        $writer = New-Object System.Resources.ResourceWriter $out
        foreach ($entry in $reader.GetEnumerator()) { $writer.AddResource($entry.Key, $entry.Value) }
        $writer.Close(); $reader.Close()
        $resArgs += "/resource:$out"
    }

    $exe     = Join-Path $build 'AirlineManagementSystem.exe'
    $sources = Get-ChildItem $build -Filter *.cs -Recurse | ForEach-Object { $_.FullName }
    $refs    = 'System.dll','System.Core.dll','System.Data.dll','System.Drawing.dll','System.Windows.Forms.dll',
               'System.Xml.dll','System.Configuration.dll','Microsoft.CSharp.dll' | ForEach-Object { "/reference:$_" }
    $out = & $csc /nologo /target:winexe "/out:$exe" $refs $resArgs $sources 2>&1
    $out | Tee-Object -FilePath $log -Append | Out-Null
    if ($LASTEXITCODE -ne 0) { $out | Write-Host; throw "Build failed with exit code $LASTEXITCODE" }
    Say 'Build succeeded'

    # ---------- 3. screenshots ----------
    # The forms are rendered straight into a bitmap, so display scaling cannot crop them
    # and nothing flashes over whatever you are doing.
    New-Item $shots -ItemType Directory -Force | Out-Null
    Get-ChildItem $shots -Filter *.png -ErrorAction SilentlyContinue | Remove-Item -Force
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $asm = [Reflection.Assembly]::LoadFile($exe)

    $forms = 'Login','AdminDashboard','EmployeeDashboard','AddPassenger','ViewPassenger',
             'FlightTbl','ViewFlights','Ticket','CancellationTbl'
    foreach ($n in $forms) {
        try {
            $form = [Activator]::CreateInstance($asm.GetType("AirlineManagementSystem.$n", $true))
            $form.StartPosition = 'Manual'
            $form.Location = New-Object System.Drawing.Point -3000, -3000
            $form.ShowInTaskbar = $false
            $form.Show()
            for ($i = 0; $i -lt 20; $i++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 100 }

            $w = $form.ClientSize.Width
            $h = $form.ClientSize.Height
            $bmp = New-Object System.Drawing.Bitmap $w, $h
            $form.DrawToBitmap($bmp, (New-Object System.Drawing.Rectangle 0, 0, $w, $h))
            $bmp.Save((Join-Path $shots "$n.png"), [System.Drawing.Imaging.ImageFormat]::Png)
            $bmp.Dispose()

            $form.Close(); $form.Dispose()
            [System.Windows.Forms.Application]::DoEvents()
            Say "Saved $n.png  ($w x $h)"
        } catch {
            Say "FAILED $n : $($_.Exception.Message)"
        }
    }

    Say "Done. Screenshots are in $shots"
    Say "Application built at $exe"
}
catch {
    Say "ERROR: $($_.Exception.Message)"
    Say $_.ScriptStackTrace
}
Write-Host ''
Write-Host 'Finished. You can close this window.'
