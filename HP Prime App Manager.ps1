
# Enforce the script to run in Single Threaded Apartment mode (STA Mode) for WPF UI
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Sta -File `"$PSCommandPath`""
    Exit
}

# Import essential system components for presentation framework
[void][System.Reflection.Assembly]::LoadWithPartialName("PresentationFramework")
[void][System.Reflection.Assembly]::LoadWithPartialName("PresentationCore")
[void][System.Reflection.Assembly]::LoadWithPartialName("WindowsBase")
[void][System.Reflection.Assembly]::LoadWithPartialName("System.Xaml")

# Default global path for the HP Prime emulator/connectivity kit
$userProfile = $env:USERPROFILE
$targetBase = "$userProfile\Documents\HP Prime\Calculators\Prime"

# UI Design in XAML with programmatically rendered vector paths for icons
$xamlText = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="HP Prime App Manager" Height="440" Width="530" 
        WindowStartupLocation="CenterScreen" ResizeMode="NoResize" Background="#F5F6F7">
    <Grid Margin="15">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
        </Grid.RowDefinitions>

        <GroupBox Header=" Install Apps (Supports Multiple) " Grid.Row="0" Padding="10" Margin="0,0,0,15" Background="White">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <TextBox Name="txtPath" Grid.Row="0" Grid.Column="0" IsReadOnly="True" Height="26" VerticalContentAlignment="Center" Padding="5,0" Text="Select a folder containing .hpappdir apps..." Background="#F9F9F9"/>
                <Button Name="btnBrowse" Content="Browse..." Grid.Row="0" Grid.Column="1" Width="95" Margin="10,0,0,0" Height="26"/>
                <Button Name="btnInstall" Content="Install All Found Apps" Grid.Row="1" Grid.Column="0" Grid.ColumnSpan="2" Margin="0,10,0,0" Height="35" Background="#2ECC71" Foreground="White" FontWeight="Bold" Cursor="Hand"/>
            </Grid>
        </GroupBox>

        <GroupBox Header=" Installed Applications (Manage &amp; Delete) " Grid.Row="1" Padding="10" Margin="0,0,0,15" Background="White">
            <StackPanel>
                <TextBlock Text="Select an installed app to remove:" Margin="0,0,0,5" Foreground="#555555"/>
                <ComboBox Name="cmbApps" Height="26" VerticalContentAlignment="Center"/>
                <Button Name="btnDelete" Content="Delete Selected App From Calculator" Margin="0,10,0,0" Height="35" Background="#E74C3C" Foreground="White" FontWeight="Bold" Cursor="Hand"/>
            </StackPanel>
        </GroupBox>

        <Grid Grid.Row="2" Margin="0,0,0,10">
            <Grid.ColumnDefinitions>
                <Grid.ColumnDefinitions Width="*"/>
                <Grid.ColumnDefinitions Width="*"/>
            </Grid.ColumnDefinitions>
            
            <Button Name="btnOpenFolder" Grid.Column="0" Margin="0,0,7,0" Height="35" Background="#EAECEE" Cursor="Hand">
                <StackPanel Orientation="Horizontal">
                    <Viewbox Width="16" Height="16" Margin="0,0,8,0">
                        <Canvas Width="24" Height="24">
                            <Path Fill="#F1C40F" Data="M20,6H12L10,4H4C2.9,4 2,4.9 2,6V18C2,19.1 2.9,20 4,20H20C21.1,20 22,19.1 22,18V8C22,6.9 21.1,6 20,6Z" />
                        </Canvas>
                    </Viewbox>
                    <TextBlock Text="Open Calculator Folder" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#2C3E50"/>
                </StackPanel>
            </Button>
            
            <Button Name="btnRefresh" Grid.Column="1" Margin="7,0,0,0" Height="35" Background="#EAECEE" Cursor="Hand">
                <StackPanel Orientation="Horizontal">
                    <Viewbox Width="16" Height="16" Margin="0,0,8,0">
                        <Canvas Width="24" Height="24">
                            <Path Fill="#2980B9" Data="M17.65,6.35C16.2,4.9 14.21,4 12,4A8,8 0 0,0 4,12A8,8 0 0,0 12,20C15.73,20 18.84,17.45 19.73,14H17.65C16.83,16.33 14.61,18 12,18A6,6 0 0,1 6,12A6,6 0 0,1 12,6C13.66,6 15.14,6.69 16.22,7.78L13,11H20V4L17.65,6.35Z" />
                        </Canvas>
                    </Viewbox>
                    <TextBlock Text="Refresh App List" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#2C3E50"/>
                </StackPanel>
            </Button>
        </Grid>

        <StatusBar Grid.Row="3" VerticalAlignment="Bottom" Background="#BDC3C7" Margin="-15,0,-15,-15" Height="25">
            <StatusBarItem>
                <TextBlock Name="statusLabel" Text="Ready..." Foreground="#2C3E50" Padding="5,0"/>
            </StatusBarItem>
        </StatusBar>
    </Grid>
</Window>
"@

# Safe parsing of XAML markup strings into visual runtime objects
$stringReader = New-Object System.IO.StringReader($xamlText)
$xmlReader = [System.Xml.XmlReader]::Create($stringReader)
$form = [Windows.Markup.XamlReader]::Load($xmlReader)

# Mapping variables to form elements to integrate back-end logic
$txtPath = $form.FindName("txtPath")
$btnBrowse = $form.FindName("btnBrowse")
$btnInstall = $form.FindName("btnInstall")
$cmbApps = $form.FindName("cmbApps")
$btnDelete = $form.FindName("btnDelete")
$btnOpenFolder = $form.FindName("btnOpenFolder")
$btnRefresh = $form.FindName("btnRefresh")
$statusLabel = $form.FindName("statusLabel")

$script:appsToInstall = @()

# Function to parse and display installed directory applications
function Update-InstalledApps {
    $cmbApps.Items.Clear()
    if (Test-Path $targetBase) {
        $installedApps = Get-ChildItem -Directory -Path $targetBase -Filter "*.hpappdir" | Where-Object { $_.Name -notlike "&*" }
        if ($installedApps.Count -gt 0) {
            foreach ($app in $installedApps) {
                [void]$cmbApps.Items.Add($app.Name)
            }
            $cmbApps.SelectedIndex = 0
            $btnDelete.IsEnabled = $true
        } else {
            [void]$cmbApps.Items.Add("No visible installed apps found (.hpappdir)")
            $cmbApps.SelectedIndex = 0
            $btnDelete.IsEnabled = $false
        }
    } else {
        [void]$cmbApps.Items.Add("Calculator directory not found")
        $cmbApps.SelectedIndex = 0
        $btnDelete.IsEnabled = $false
    }
}

# Run populate routine instantly upon visual tree render
$form.Add_Loaded({ Update-InstalledApps })

# Browse Button Click Event Handler
$btnBrowse.Add_Click({
    $folderBrowser = New-Object -ComObject Shell.Application
    $folder = $folderBrowser.BrowseForFolder(0, "Select the folder that contains your .hpappdir applications", 0, 0)
    if ($folder -ne $null) {
        $selectedPath = $folder.Self.Path
        if ($selectedPath -match '\.hpappdir') {
            if ($selectedPath -match '^(.*\.hpappdir)') {
                $script:appsToInstall = @((Get-Item $Matches[1]))
            }
        } else {
            $script:appsToInstall = Get-ChildItem -Directory -Path $selectedPath -Filter "*.hpappdir" | Where-Object { $_.Name -notlike "&*" }
        }
        
        if ($script:appsToInstall.Count -gt 0) {
            $txtPath.Text = "$selectedPath ($($script:appsToInstall.Count) app(s) found)"
            $statusLabel.Text = "Found $($script:appsToInstall.Count) app(s) ready to install."
        } else {
            $txtPath.Text = "No valid apps found in this folder!"
            $statusLabel.Text = "No valid .hpappdir apps found."
            $script:appsToInstall = @()
        }
    }
})

# Install Button Click Event Handler
$btnInstall.Add_Click({
    if ($script:appsToInstall.Count -eq 0) { return }
    try {
        if (-not (Test-Path $targetBase)) {
            New-Item -ItemType Directory -Path $targetBase | Out-Null
        }
        $successCount = 0
        foreach ($app in $script:appsToInstall) {
            $destination = Join-Path $targetBase $app.Name
            if (Test-Path $destination) {
                Remove-Item -Recurse -Force $destination
            }
            Copy-Item -Path $app.FullName -Destination $destination -Recurse -Force
            $successCount++
        }
        $statusLabel.Text = "Success: Installed $successCount app(s)."
        Update-InstalledApps
        $txtPath.Text = "Select a folder containing .hpappdir apps..."
        $script:appsToInstall = @()
    } catch {
        $statusLabel.Text = "Error during installation."
    }
})

# Delete Button Click Event Handler
$btnDelete.Add_Click({
    if ($cmbApps.SelectedItem -eq $null) { return }
    $selectedApp = $cmbApps.SelectedItem.ToString()
    if ($selectedApp -eq "No visible installed apps found (.hpappdir)" -or $selectedApp -eq "Calculator directory not found") { return }
    
    $destination = Join-Path $targetBase $selectedApp
    if (Test-Path $destination) {
        Remove-Item -Recurse -Force $destination
        $statusLabel.Text = "Removed: $selectedApp has been deleted."
        Update-InstalledApps
    }
})

# Open Explorer Folder Event Handler
$btnOpenFolder.Add_Click({
    if (Test-Path $targetBase) {
        Invoke-Item $targetBase
    }
})

# Manual Data Refresh Event Handler
$btnRefresh.Add_Click({
    Update-InstalledApps
    $statusLabel.Text = "Application list refreshed."
})

# Official structural launch of the graphical interface
[void]$form.ShowDialog()

```
