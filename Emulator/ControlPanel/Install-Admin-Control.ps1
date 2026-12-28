$ErrorActionPreference = 'Stop'
$repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$sourcePath = Join-Path $repoRoot 'Sources\Emulator\src\aqworlds\Suck_MElator.java'
$serverBatch = Join-Path $repoRoot 'Emulator\Server\start.bat'
$buildBatch = Join-Path $repoRoot 'Sources\Emulator\build-admin-extension.bat'
$backupPath = "${sourcePath}.controlpanel.bak"

Write-Host ''
Write-Host 'SAERUNE EMULATOR CONTROL PANEL INSTALLER' -ForegroundColor Cyan
Write-Host 'This installer will:'
Write-Host '  1. Back up Suck_MElator.java before patching it.'
Write-Host '  2. Connect the emulator extension to a local-only admin control service.'
Write-Host '  3. Change Server\start.bat so the hidden panel launch does not wait at PAUSE.'
Write-Host '  4. Compile the two updated Java classes into Server\javaExtensions.'
Write-Host ''
Write-Host 'It does NOT change MySQL data, passwords, game settings, or player records.'
Write-Host ''

$answer = Read-Host 'Continue? Type Y to proceed'
if ($answer -notin @('Y','y','YES','yes')) {
    Write-Host 'Installation cancelled. No files were changed.' -ForegroundColor Yellow
    exit 0
}

if (-not (Test-Path -LiteralPath $sourcePath)) { throw "Could not find emulator source: $sourcePath" }
if (-not (Test-Path -LiteralPath $buildBatch)) { throw "Could not find build script: $buildBatch" }

$source = [System.IO.File]::ReadAllText($sourcePath)
$changed = $false

if ($source -notmatch 'import aqworlds\.admin\.AdminControlServer;') {
    if ($source -notmatch '(?m)^package aqworlds;\s*$') {
        throw 'Could not locate the package declaration in Suck_MElator.java. No patch was applied.'
    }
    $source = [regex]::Replace($source, '(?m)^(package aqworlds;\s*)$', '$1' + [Environment]::NewLine + 'import aqworlds.admin.AdminControlServer;', 1)
    $changed = $true
}

if ($source -notmatch 'private AdminControlServer adminControlServer;') {
    if ($source -notmatch '(?m)^\s*private World world;\s*$') {
        throw 'Could not locate the World field in Suck_MElator.java. No patch was applied.'
    }
    $source = [regex]::Replace($source, '(?m)^(\s*private World world;\s*)$', '$1' + [Environment]::NewLine + '    private AdminControlServer adminControlServer;', 1)
    $changed = $true
}

if ($source -notmatch 'adminControlServer\s*=\s*new AdminControlServer') {
    $anchor = 'world = new World(this, helper.getZone(getOwnerZone()));'
    if (-not $source.Contains($anchor)) { throw 'Could not locate the World initialization line. No patch was applied.' }
    $replacement = $anchor + [Environment]::NewLine + '        adminControlServer = new AdminControlServer(world, helper);' + [Environment]::NewLine + '        adminControlServer.start();'
    $source = $source.Replace($anchor, $replacement)
    $changed = $true
}

if ($source -notmatch 'adminControlServer\.stop\(\);') {
    $anchor = '    public void destroy() {'
    if (-not $source.Contains($anchor)) { throw 'Could not locate the extension destroy() method. No patch was applied.' }
    $replacement = $anchor + [Environment]::NewLine + '        if (adminControlServer != null) {' + [Environment]::NewLine + '            adminControlServer.stop();' + [Environment]::NewLine + '        }'
    $source = $source.Replace($anchor, $replacement)
    $changed = $true
}

if ($changed) {
    if (-not (Test-Path -LiteralPath $backupPath)) {
        Copy-Item -LiteralPath $sourcePath -Destination $backupPath
        Write-Host "Backup created: $backupPath" -ForegroundColor Green
    }
    [System.IO.File]::WriteAllText($sourcePath, $source, [System.Text.UTF8Encoding]::new($false))
    Write-Host 'Suck_MElator.java was patched.' -ForegroundColor Green
}
else {
    Write-Host 'Suck_MElator.java already contains the control-panel integration.' -ForegroundColor Green
}

if (Test-Path -LiteralPath $serverBatch) {
    $batchText = [System.IO.File]::ReadAllText($serverBatch)
    if ($batchText -notmatch 'SAERUNE_CONTROL_PANEL') {
        $batchText = [regex]::Replace($batchText, '(?m)^@pause\s*$', 'if /I not "%SAERUNE_CONTROL_PANEL%"=="1" pause', 1)
        $serverBatchBackup = "${serverBatch}.controlpanel.bak"
        if (-not (Test-Path -LiteralPath $serverBatchBackup)) { Copy-Item -LiteralPath $serverBatch -Destination $serverBatchBackup }
        [System.IO.File]::WriteAllText($serverBatch, $batchText, [System.Text.UTF8Encoding]::new($false))
        Write-Host 'Server\start.bat updated for hidden panel launches.' -ForegroundColor Green
    }
}

Write-Host ''
$javac = Get-Command 'javac.exe' -ErrorAction SilentlyContinue
if ($null -ne $javac) {
    Write-Host 'The source integration is ready. Starting the Java build script...' -ForegroundColor Cyan
    $buildArguments = '/c "' + $buildBatch + '"'
    $buildProcess = Start-Process -FilePath $env:ComSpec -ArgumentList $buildArguments -WorkingDirectory (Split-Path -Parent $buildBatch) -Wait -PassThru
    if ($buildProcess.ExitCode -ne 0) { throw 'The Java build failed. Review the javac output and correct the errors before starting the panel.' }
    Write-Host ''
    Write-Host 'When the build succeeds, start the control panel with Start-Control-Panel.bat.' -ForegroundColor Green
}
else {
    Write-Host 'No JDK compiler was found. The Java source is patched, but the emulator classes still need to be compiled.' -ForegroundColor Yellow
    Write-Host 'Commit and push the new source files to main. The included GitHub Actions workflow can compile the two classes for you.' -ForegroundColor Yellow
    Write-Host 'After the workflow succeeds and commits the class files, run git pull origin main and start the control panel.' -ForegroundColor Yellow
}
