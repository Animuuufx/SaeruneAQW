# Saerune Emulator Control Panel
# Windows PowerShell 5.1 / WPF. This talks only to 127.0.0.1:5593.

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$script:ControlPort = 5593
$script:GamePort = 5588
$script:ServerDir = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\Server'))
$script:KeyPath = Join-Path $script:ServerDir 'conf\admin-control.key'
$script:LogPath = ''
$script:LogCharOffset = 0
$script:Timer = $null
$script:LaunchedByPanel = $false
$script:Ui = @{}

function Add-PanelLog {
    param([string]$Message)
    if (-not $script:Ui.ContainsKey('LogBox')) { return }
    $stamp = (Get-Date).ToString('HH:mm:ss')
    $script:Ui.LogBox.AppendText("[$stamp] $Message" + [Environment]::NewLine)
    if ($script:Ui.AutoScrollCheck.IsChecked) { $script:Ui.LogBox.ScrollToEnd() }
}

function Get-ControlKey {
    if (-not (Test-Path -LiteralPath $script:KeyPath)) {
        throw 'The local admin key has not been created yet. Start the emulator with the updated extension once, then reopen the panel.'
    }
    $key = (Get-Content -LiteralPath $script:KeyPath -Raw -ErrorAction Stop).Trim()
    if ($key.Length -lt 48) { throw 'The local admin key file is invalid.' }
    return $key
}

function Invoke-EmulatorCommand {
    param([Parameter(Mandatory=$true)][string]$Command, [string]$Payload = '')
    $key = Get-ControlKey
    $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($Payload))
    $client = New-Object System.Net.Sockets.TcpClient
    $client.SendTimeout = 3000
    $client.ReceiveTimeout = 60000
    try {
        $client.Connect([System.Net.IPAddress]::Parse('127.0.0.1'), $script:ControlPort)
        $stream = $client.GetStream()
        $writer = [System.IO.StreamWriter]::new($stream, [Text.Encoding]::ASCII)
        $reader = [System.IO.StreamReader]::new($stream, [Text.Encoding]::ASCII)
        $writer.AutoFlush = $true
        $writer.WriteLine("$key|$Command|$encoded")
        $response = $reader.ReadLine()
        $reader.Dispose()
        $writer.Dispose()
        if ([string]::IsNullOrWhiteSpace($response)) { throw 'The emulator closed the control connection without replying.' }
        return $response
    }
    finally {
        $client.Close()
    }
}

function Test-LocalPort {
    param([int]$Port)
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
        if (-not $async.AsyncWaitHandle.WaitOne(250)) { return $false }
        $client.EndConnect($async)
        return $true
    }
    catch { return $false }
    finally { $client.Close() }
}

function Update-ServerStatus {
    try {
        $response = Invoke-EmulatorCommand -Command 'PING'
        $parts = $response.Split('|')
        if ($parts.Length -ge 3 -and $parts[0] -eq 'OK') {
            $script:Ui.StatusText.Text = 'ONLINE'
            $script:Ui.StatusBadge.Background = [System.Windows.Media.Brushes]::SeaGreen
            $script:Ui.PlayerCountText.Text = $parts[2]
            $script:Ui.EndpointText.Text = "127.0.0.1:$script:GamePort  |  Admin 127.0.0.1:$script:ControlPort"
            $script:Ui.StartButton.IsEnabled = $false
            $script:Ui.RestartButton.IsEnabled = $true
            $script:Ui.ShutdownButton.IsEnabled = $true
            $script:Ui.BroadcastButton.IsEnabled = $true
            $script:Ui.RefreshButton.IsEnabled = $true
            return
        }
    }
    catch { }

    if (Test-LocalPort -Port $script:GamePort) {
        $script:Ui.StatusText.Text = 'RUNNING · CONTROL UPDATE NEEDED'
        $script:Ui.StatusBadge.Background = [System.Windows.Media.Brushes]::DarkOrange
        $script:Ui.PlayerCountText.Text = '—'
        $script:Ui.EndpointText.Text = 'Game port is open, but the local control service is not responding.'
        $script:Ui.StartButton.IsEnabled = $false
        $script:Ui.RestartButton.IsEnabled = $false
        $script:Ui.ShutdownButton.IsEnabled = $false
        $script:Ui.BroadcastButton.IsEnabled = $false
        $script:Ui.RefreshButton.IsEnabled = $false
    }
    else {
        $script:Ui.StatusText.Text = 'OFFLINE'
        $script:Ui.StatusBadge.Background = [System.Windows.Media.Brushes]::Firebrick
        $script:Ui.PlayerCountText.Text = '0'
        $script:Ui.EndpointText.Text = '127.0.0.1:5588  |  Control service 127.0.0.1:5593'
        $script:Ui.StartButton.IsEnabled = $true
        $script:Ui.RestartButton.IsEnabled = $false
        $script:Ui.ShutdownButton.IsEnabled = $false
        $script:Ui.BroadcastButton.IsEnabled = $false
        $script:Ui.RefreshButton.IsEnabled = $false
    }
}

function Update-ServerLog {
    try {
        $latest = $null
        $consoleLog = Join-Path $script:ServerDir 'control-panel-console.log'
        if ($script:LaunchedByPanel -and (Test-Path -LiteralPath $consoleLog)) {
            $latest = Get-Item -LiteralPath $consoleLog -ErrorAction SilentlyContinue
        }

        if ($null -eq $latest) {
            $candidates = @()
            if (Test-Path -LiteralPath $script:ServerDir) {
                $candidates += Get-ChildItem -LiteralPath $script:ServerDir -File -Filter 'smartfox_log_*.txt' -ErrorAction SilentlyContinue
                $logFolder = Join-Path $script:ServerDir 'logs'
                if (Test-Path -LiteralPath $logFolder) {
                    $candidates += Get-ChildItem -LiteralPath $logFolder -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in @('.log', '.txt') }
                }
            }
            $latest = $candidates | Sort-Object LastWriteTime -Descending | Select-Object -First 1
        }
        if ($null -eq $latest) { return }

        $path = $latest.FullName
        $logStream = [System.IO.FileStream]::new($path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
        $logReader = [System.IO.StreamReader]::new($logStream, [Text.Encoding]::UTF8, $true)
        try { $content = $logReader.ReadToEnd() } finally { $logReader.Dispose() }
        if ($path -ne $script:LogPath) {
            $script:LogPath = $path
            $lines = $content -split '\r?\n'
            $tail = $lines | Select-Object -Last 250
            if ($script:Ui.LogBox.Text.Length -eq 0) {
                $script:Ui.LogBox.AppendText("--- Reading $([System.IO.Path]::GetFileName($path)) ---" + [Environment]::NewLine)
            }
            foreach ($line in $tail) {
                if ($line.Length -gt 0) { $script:Ui.LogBox.AppendText($line + [Environment]::NewLine) }
            }
            $script:LogCharOffset = $content.Length
            if ($script:Ui.AutoScrollCheck.IsChecked) { $script:Ui.LogBox.ScrollToEnd() }
            return
        }

        if ($content.Length -lt $script:LogCharOffset) { $script:LogCharOffset = 0 }
        if ($content.Length -gt $script:LogCharOffset) {
            $newText = $content.Substring($script:LogCharOffset)
            $script:LogCharOffset = $content.Length
            $script:Ui.LogBox.AppendText($newText)
            if ($script:Ui.AutoScrollCheck.IsChecked) { $script:Ui.LogBox.ScrollToEnd() }
        }
    }
    catch {
        # File sharing/rotation can briefly prevent a read; the next poll retries.
    }
}

function Start-Emulator {
    if (Test-LocalPort -Port $script:GamePort) {
        [System.Windows.MessageBox]::Show('The game port is already open. The emulator may already be running.','Saerune Emulator','OK','Information') | Out-Null
        return
    }

    $batch = Join-Path $script:ServerDir 'start.bat'
    if (-not (Test-Path -LiteralPath $batch)) {
        [System.Windows.MessageBox]::Show(("Could not find:" + [Environment]::NewLine + $batch),'Start failed','OK','Error') | Out-Null
        return
    }

    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $env:ComSpec
        $consoleLog = Join-Path $script:ServerDir 'control-panel-console.log'
        $psi.Arguments = '/c start.bat >> "' + $consoleLog + '" 2>&1'
        $psi.WorkingDirectory = $script:ServerDir
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
        $psi.EnvironmentVariables['SAERUNE_CONTROL_PANEL'] = '1'
        [void][System.Diagnostics.Process]::Start($psi)
        $script:LaunchedByPanel = $true
        Add-PanelLog 'Start command launched; stdout and stderr are being captured.'
        $script:Ui.StatusText.Text = 'STARTING…'
        $script:Ui.StatusBadge.Background = [System.Windows.Media.Brushes]::Goldenrod
    }
    catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message,'Could not start emulator','OK','Error') | Out-Null
    }
}

function Send-Broadcast {
    $message = $script:Ui.BroadcastBox.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($message)) { return }
    try {
        $response = Invoke-EmulatorCommand -Command 'BROADCAST' -Payload $message
        if ($response.StartsWith('OK|')) {
            Add-PanelLog "Broadcast sent: $message"
            $script:Ui.BroadcastBox.Clear()
        }
        else {
            [System.Windows.MessageBox]::Show($response,'Broadcast failed','OK','Warning') | Out-Null
        }
    }
    catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message,'Broadcast failed','OK','Error') | Out-Null
    }
}

function Refresh-GameData {
    $selected = $script:Ui.RefreshTypeBox.SelectedItem
    if ($null -eq $selected) { return }
    $type = [string]$selected.Tag
    $label = [string]$selected.Content

    if ($type -eq 'all') {
        $confirm = [System.Windows.MessageBox]::Show(
            'Refresh all in-memory game data from MySQL? This does not delete database records, but may briefly affect gameplay.',
            'Refresh all game data','YesNo','Warning')
        if ($confirm -ne 'Yes') { return }
    }

    try {
        $response = Invoke-EmulatorCommand -Command 'REFRESH' -Payload $type
        if ($response.StartsWith('OK|')) {
            Add-PanelLog "Refreshed cache: $label"
        }
        else {
            [System.Windows.MessageBox]::Show($response,'Refresh failed','OK','Warning') | Out-Null
        }
    }
    catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message,'Refresh failed','OK','Error') | Out-Null
    }
}

function Request-ServerAction {
    param([ValidateSet('RESTART','SHUTDOWN')][string]$Action)
    if ($Action -eq 'RESTART') {
        $confirm = [System.Windows.MessageBox]::Show('Restart the emulator? Players will be disconnected after a short warning.','Confirm restart','YesNo','Warning')
    }
    else {
        $confirm = [System.Windows.MessageBox]::Show('Shut down the emulator? Players will be disconnected after a short warning.','Confirm shutdown','YesNo','Warning')
    }
    if ($confirm -ne 'Yes') { return }

    try {
        $response = Invoke-EmulatorCommand -Command $Action
        if ($response.StartsWith('OK|')) {
            $script:LaunchedByPanel = $false
            Add-PanelLog ($Action.ToLower() + ' command accepted by emulator.')
            $script:Ui.RestartButton.IsEnabled = $false
            $script:Ui.ShutdownButton.IsEnabled = $false
        }
        else {
            [System.Windows.MessageBox]::Show($response,'Server action failed','OK','Warning') | Out-Null
        }
    }
    catch {
        [System.Windows.MessageBox]::Show($_.Exception.Message,'Server action failed','OK','Error') | Out-Null
    }
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Saerune Emulator Control Panel" Height="820" Width="1280"
        MinHeight="700" MinWidth="1050" WindowStartupLocation="CenterScreen"
        Background="#0B1020" Foreground="#E8EEF7" FontFamily="Segoe UI">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Background" Value="#24324B" />
            <Setter Property="Foreground" Value="#F1F5FB" />
            <Setter Property="BorderBrush" Value="#354866" />
            <Setter Property="BorderThickness" Value="1" />
            <Setter Property="Padding" Value="12,8" />
            <Setter Property="Margin" Value="3" />
            <Setter Property="FontWeight" Value="SemiBold" />
            <Setter Property="Cursor" Value="Hand" />
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#0C1424" />
            <Setter Property="Foreground" Value="#E8EEF7" />
            <Setter Property="BorderBrush" Value="#31435F" />
            <Setter Property="BorderThickness" Value="1" />
            <Setter Property="Padding" Value="9,7" />
            <Setter Property="CaretBrush" Value="#60D9E8" />
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="#17243A" />
            <Setter Property="Foreground" Value="#E8EEF7" />
            <Setter Property="Padding" Value="7,5" />
            <Setter Property="Margin" Value="3" />
        </Style>
    </Window.Resources>
    <Grid Margin="20">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto" />
            <RowDefinition Height="Auto" />
            <RowDefinition Height="*" />
        </Grid.RowDefinitions>
        <DockPanel Grid.Row="0" Margin="0,0,0,16">
            <StackPanel>
                <TextBlock Text="SAERUNE" FontSize="27" FontWeight="Bold" Foreground="#67D9E7" />
                <TextBlock Text="EMULATOR CONTROL PANEL" FontSize="12" FontWeight="SemiBold" Foreground="#8FA2BD" />
            </StackPanel>
            <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                <TextBlock Text="SERVER STATUS" Foreground="#8294AD" FontSize="11" FontWeight="Bold" VerticalAlignment="Center" Margin="0,0,10,0" />
                <Border x:Name="StatusBadge" Background="#7F1D1D" CornerRadius="7" Padding="13,7" MinWidth="100">
                    <TextBlock x:Name="StatusText" Text="OFFLINE" FontSize="12" FontWeight="Bold" HorizontalAlignment="Center" />
                </Border>
            </StackPanel>
        </DockPanel>
        <UniformGrid Grid.Row="1" Columns="3" Margin="0,0,0,16">
            <Border Background="#121B2D" BorderBrush="#263650" BorderThickness="1" CornerRadius="9" Padding="15" Margin="0,0,8,0">
                <StackPanel>
                    <TextBlock Text="PLAYERS ONLINE" FontSize="10" Foreground="#8294AD" FontWeight="Bold" />
                    <TextBlock x:Name="PlayerCountText" Text="0" FontSize="26" FontWeight="Bold" Foreground="#EAF2FA" Margin="0,4,0,0" />
                </StackPanel>
            </Border>
            <Border Background="#121B2D" BorderBrush="#263650" BorderThickness="1" CornerRadius="9" Padding="15" Margin="4,0">
                <StackPanel>
                    <TextBlock Text="GAME ADDRESS" FontSize="10" Foreground="#8294AD" FontWeight="Bold" />
                    <TextBlock Text="127.0.0.1 : 5588" FontSize="19" FontWeight="SemiBold" Foreground="#EAF2FA" Margin="0,7,0,0" />
                </StackPanel>
            </Border>
            <Border Background="#121B2D" BorderBrush="#263650" BorderThickness="1" CornerRadius="9" Padding="15" Margin="8,0,0,0">
                <StackPanel>
                    <TextBlock Text="CONTROL CONNECTION" FontSize="10" Foreground="#8294AD" FontWeight="Bold" />
                    <TextBlock x:Name="EndpointText" Text="127.0.0.1:5593" FontSize="13" FontWeight="SemiBold" Foreground="#EAF2FA" Margin="0,9,0,0" />
                </StackPanel>
            </Border>
        </UniformGrid>
        <Grid Grid.Row="2">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="3.1*" />
                <ColumnDefinition Width="390" />
            </Grid.ColumnDefinitions>
            <Border Grid.Column="0" Background="#111A2B" BorderBrush="#263650" BorderThickness="1" CornerRadius="10" Padding="13" Margin="0,0,12,0">
                <DockPanel>
                    <Grid DockPanel.Dock="Top" Margin="2,0,2,10">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*" />
                            <ColumnDefinition Width="Auto" />
                        </Grid.ColumnDefinitions>
                        <StackPanel>
                            <TextBlock Text="LIVE SERVER LOG" FontSize="13" FontWeight="Bold" Foreground="#DCE8F6" />
                            <TextBlock Text="Live tail of SmartFoxServer log files" FontSize="11" Foreground="#8294AD" Margin="0,3,0,0" />
                        </StackPanel>
                        <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                            <CheckBox x:Name="AutoScrollCheck" Content="Auto-scroll" IsChecked="True" Foreground="#AFC0D5" VerticalAlignment="Center" Margin="4,0,10,0" />
                            <Button x:Name="ClearLogButton" Content="Clear view" />
                            <Button x:Name="ExportLogButton" Content="Export" />
                        </StackPanel>
                    </Grid>
                    <TextBox x:Name="LogBox" AcceptsReturn="True" IsReadOnly="True" TextWrapping="NoWrap"
                             VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto"
                             FontFamily="Consolas" FontSize="12" Background="#080E19" BorderBrush="#263650"
                             Padding="12" />
                </DockPanel>
            </Border>
            <ScrollViewer Grid.Column="1" VerticalScrollBarVisibility="Auto">
                <StackPanel>
                    <Border Background="#111A2B" BorderBrush="#263650" BorderThickness="1" CornerRadius="10" Padding="13" Margin="0,0,0,12">
                        <StackPanel>
                            <TextBlock Text="SERVER CONTROL" FontSize="13" FontWeight="Bold" Foreground="#DCE8F6" Margin="2,0,0,8" />
                            <Button x:Name="StartButton" Content="START SERVER" Background="#176B57" BorderBrush="#258D72" Height="42" />
                            <Grid Margin="0,5,0,0">
                                <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                                <Button x:Name="RestartButton" Grid.Column="0" Content="RESTART" IsEnabled="False" />
                                <Button x:Name="ShutdownButton" Grid.Column="1" Content="SHUTDOWN" IsEnabled="False" Background="#6D2630" BorderBrush="#9C3E4A" />
                            </Grid>
                            <TextBlock Text="Restart and shutdown notify players before disconnecting them." FontSize="10" Foreground="#8294AD" TextWrapping="Wrap" Margin="4,7,4,0" />
                        </StackPanel>
                    </Border>
                    <Border Background="#111A2B" BorderBrush="#263650" BorderThickness="1" CornerRadius="10" Padding="13" Margin="0,0,0,12">
                        <StackPanel>
                            <TextBlock Text="IN-GAME BROADCAST" FontSize="13" FontWeight="Bold" Foreground="#DCE8F6" Margin="2,0,0,8" />
                            <TextBox x:Name="BroadcastBox" Height="74" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" />
                            <Button x:Name="BroadcastButton" Content="SEND BROADCAST" Background="#174A70" BorderBrush="#2875A8" Margin="3,8,3,0" IsEnabled="False" />
                            <TextBlock Text="Sent to everyone currently connected to the game server." FontSize="10" Foreground="#8294AD" TextWrapping="Wrap" Margin="4,7,4,0" />
                        </StackPanel>
                    </Border>
                    <Border Background="#111A2B" BorderBrush="#263650" BorderThickness="1" CornerRadius="10" Padding="13" Margin="0,0,0,12">
                        <StackPanel>
                            <TextBlock Text="GAME DATA CACHE" FontSize="13" FontWeight="Bold" Foreground="#DCE8F6" Margin="2,0,0,8" />
                            <ComboBox x:Name="RefreshTypeBox" SelectedIndex="0" Height="36">
                                <ComboBoxItem Content="All cached data" Tag="all" IsSelected="True" />
                                <ComboBoxItem Content="Items / classes / enhancements" Tag="item" />
                                <ComboBoxItem Content="Maps / monsters" Tag="map" />
                                <ComboBoxItem Content="Quests" Tag="quest" />
                                <ComboBoxItem Content="Shops" Tag="shop" />
                                <ComboBoxItem Content="Enhancements" Tag="enhshop" />
                                <ComboBoxItem Content="Achievements" Tag="achievement" />
                                <ComboBoxItem Content="Server settings / rates" Tag="setting" />
                            </ComboBox>
                            <Button x:Name="RefreshButton" Content="CLEAR / REFRESH SELECTED CACHE" IsEnabled="False" />
                            <TextBlock Text="Reloads the emulator's in-memory objects from MySQL. It does not delete database records." FontSize="10" Foreground="#8294AD" TextWrapping="Wrap" Margin="4,7,4,0" />
                        </StackPanel>
                    </Border>
                    <Border Background="#111A2B" BorderBrush="#263650" BorderThickness="1" CornerRadius="10" Padding="13">
                        <StackPanel>
                            <TextBlock Text="UTILITIES" FontSize="13" FontWeight="Bold" Foreground="#DCE8F6" Margin="2,0,0,8" />
                            <Button x:Name="OpenFolderButton" Content="OPEN SERVER FOLDER" />
                            <TextBlock Text="Clear view only clears this panel. Original server log files remain untouched." FontSize="10" Foreground="#8294AD" TextWrapping="Wrap" Margin="4,7,4,0" />
                        </StackPanel>
                    </Border>
                </StackPanel>
            </ScrollViewer>
        </Grid>
    </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [System.Windows.Markup.XamlReader]::Load($reader)

$controlNames = @(
    'StatusBadge','StatusText','PlayerCountText','EndpointText','StartButton','RestartButton','ShutdownButton',
    'BroadcastBox','BroadcastButton','RefreshTypeBox','RefreshButton','LogBox','AutoScrollCheck',
    'ClearLogButton','ExportLogButton','OpenFolderButton'
)
foreach ($name in $controlNames) { $script:Ui[$name] = $window.FindName($name) }

$script:Ui.StartButton.Add_Click({ Start-Emulator })
$script:Ui.RestartButton.Add_Click({ Request-ServerAction -Action 'RESTART' })
$script:Ui.ShutdownButton.Add_Click({ Request-ServerAction -Action 'SHUTDOWN' })
$script:Ui.BroadcastButton.Add_Click({ Send-Broadcast })
$script:Ui.RefreshButton.Add_Click({ Refresh-GameData })
$script:Ui.BroadcastBox.Add_KeyDown({
    if ($_.Key -eq [System.Windows.Input.Key]::Enter -and [System.Windows.Input.Keyboard]::Modifiers -eq [System.Windows.Input.ModifierKeys]::Control) {
        Send-Broadcast
        $_.Handled = $true
    }
})
$script:Ui.ClearLogButton.Add_Click({
    $script:Ui.LogBox.Clear()
    Add-PanelLog 'Display cleared. Log files on disk were not modified.'
})
$script:Ui.ExportLogButton.Add_Click({
    $dialog = New-Object Microsoft.Win32.SaveFileDialog
    $dialog.Filter = 'Text files (*.txt)|*.txt|All files (*.*)|*.*'
    $dialog.FileName = 'Saerune-Emulator-Log.txt'
    if ($dialog.ShowDialog()) {
        [System.IO.File]::WriteAllText($dialog.FileName, $script:Ui.LogBox.Text, [Text.Encoding]::UTF8)
        Add-PanelLog "Exported visible log to $($dialog.FileName)"
    }
})
$script:Ui.OpenFolderButton.Add_Click({ Start-Process explorer.exe -ArgumentList ('"' + $script:ServerDir + '"') })

$script:Timer = New-Object System.Windows.Threading.DispatcherTimer
$script:Timer.Interval = [TimeSpan]::FromSeconds(2)
$script:Timer.Add_Tick({ Update-ServerStatus; Update-ServerLog })

$window.Add_Loaded({
    Add-PanelLog 'Saerune control panel loaded.'
    Add-PanelLog "Server folder: $script:ServerDir"
    Update-ServerStatus
    Update-ServerLog
    $script:Timer.Start()
})
$window.Add_Closed({ if ($null -ne $script:Timer) { $script:Timer.Stop() } })

[void]$window.ShowDialog()
