# YAFAR - Yet Another Fortnite AFK Reminder | Br4hx | MIT
# Windows PowerShell 5.1, WPF. Run with -STA.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$basePath = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($basePath)) {
    $basePath = [IO.Path]::GetDirectoryName([Diagnostics.Process]::GetCurrentProcess().MainModule.FileName)
}
$assetsPath = Join-Path $basePath 'Assets'
# Build.ps1 replaces this empty table with Base64-encoded resources.
$embeddedAssets = @{} # EMBEDDED_ASSETS
function Open-Asset([string]$name) {
    if ($embeddedAssets.ContainsKey($name)) {
        return [IO.MemoryStream]::new([Convert]::FromBase64String($embeddedAssets[$name]), $false)
    }
    $path = Join-Path $assetsPath $name
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        return [IO.MemoryStream]::new([IO.File]::ReadAllBytes($path), $false)
    }
    return $null
}

$translations = @{
    en = @{
        Title = 'YAFAR - Fortnite AFK Reminder'; Coins = 'Gold Coins Reminder'; Afk = 'AFK Reminder'; Min = 'Mins'
        CoinsStart = 'Start Coins Timer'; CoinsStop = 'Stop Coins Timer'; AfkStart = 'Start AFK Timer'; AfkStop = 'Stop AFK Timer'
        Pin = 'Always on top'; Compact = 'Compact'; Invalid = 'Enter a duration between 1 second and 120 minutes (in minutes).'
        Error = 'Input Error'; CoinsAlert = 'Time to collect your Gold Coins!'; AfkAlert = 'Move your character!'
        Egg = 'Easter Egg Triggered! Rick-Rolled!'; Secret = 'Secret'
    }
    es = @{
        Title = 'YAFAR - Recordatorio AFK de Fortnite'; Coins = 'Recordatorio de monedas de oro'; Afk = 'Recordatorio AFK'; Min = 'Min'
        CoinsStart = 'Iniciar monedas'; CoinsStop = 'Detener monedas'; AfkStart = 'Iniciar AFK'; AfkStop = 'Detener AFK'
        Pin = 'Siempre visible'; Compact = 'Compacto'; Invalid = 'Introduce una duración de entre 1 segundo y 120 minutos (en minutos).'
        Error = 'Error de entrada'; CoinsAlert = '¡Es hora de recoger tus monedas de oro!'; AfkAlert = '¡Mueve a tu personaje!'
        Egg = '¡Easter egg desbloqueado! ¡Rickroll!'; Secret = 'Secreto'
    }
}
$script:strings = $translations.en

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Width="340" SizeToContent="Height" ResizeMode="NoResize" WindowStartupLocation="CenterScreen"
        Background="Black" FontFamily="Segoe UI" Foreground="White">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="Black"/><Setter Property="Foreground" Value="Yellow"/>
      <Setter Property="FontSize" Value="15"/><Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Height" Value="40"/><Setter Property="MinWidth" Value="210"/>
      <Setter Property="HorizontalAlignment" Value="Center"/><Setter Property="Padding" Value="8,0"/>
    </Style>
    <Style TargetType="CheckBox"><Setter Property="Foreground" Value="White"/><Setter Property="VerticalAlignment" Value="Center"/></Style>
    <Style TargetType="TextBox"><Setter Property="Width" Value="70"/><Setter Property="FontSize" Value="16"/><Setter Property="TextAlignment" Value="Center"/></Style>
    <Style x:Key="TimerLabel" TargetType="TextBlock"><Setter Property="Foreground" Value="Yellow"/><Setter Property="FontSize" Value="14"/><Setter Property="FontWeight" Value="Bold"/><Setter Property="HorizontalAlignment" Value="Center"/><Setter Property="TextAlignment" Value="Center"/><Setter Property="TextWrapping" Value="Wrap"/></Style>
  </Window.Resources>
  <Grid x:Name="Root" Background="Black">
    <Border Background="#85000000"/>
    <StackPanel x:Name="ContentPanel" Margin="18">
      <Image x:Name="XpImage" Width="96" Height="96" Stretch="Uniform" Cursor="Hand" Margin="0,0,0,8"/>
      <TextBlock x:Name="CoinsLabel" Style="{StaticResource TimerLabel}" Margin="0,6,0,5"/>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,0,0,6">
        <TextBox x:Name="CoinsInput" Text="10"/><TextBlock x:Name="CoinsUnit" Foreground="Yellow" VerticalAlignment="Center" Margin="5,0,0,0"/>
      </StackPanel>
      <Button x:Name="CoinsButton" Margin="0,4,0,8"/>
      <TextBlock x:Name="AfkLabel" Style="{StaticResource TimerLabel}" Margin="0,6,0,5"/>
      <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,0,0,6">
        <TextBox x:Name="AfkInput" Text="14"/><TextBlock x:Name="AfkUnit" Foreground="Yellow" VerticalAlignment="Center" Margin="5,0,0,0"/>
      </StackPanel>
      <Button x:Name="AfkButton" Margin="0,4,0,8"/>
      <WrapPanel HorizontalAlignment="Center" Margin="0,6,0,2">
        <ComboBox x:Name="Language" Width="48" SelectedIndex="0" Margin="0,0,8,0"><ComboBoxItem Content="EN"/><ComboBoxItem Content="ES"/></ComboBox>
        <CheckBox x:Name="Pin" Margin="0,0,8,0"/>
        <CheckBox x:Name="Compact"/>
      </WrapPanel>
      <TextBlock x:Name="Footer" Text="By Br4hx - github.com/BraVRom" HorizontalAlignment="Center" Foreground="White" Cursor="Hand" FontSize="11" Margin="0,10,0,0"/>
    </StackPanel>
  </Grid>
</Window>
'@
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$reader.Close()
$ui = @{}
foreach ($name in @('Root','ContentPanel','XpImage','CoinsLabel','CoinsInput','CoinsUnit','CoinsButton','AfkLabel','AfkInput','AfkUnit','AfkButton','Language','Pin','Compact','Footer')) {
    $ui[$name] = $window.FindName($name)
}
function Read-Bitmap([string]$name) {
    $stream = $null
    try {
        $stream = Open-Asset $name
        if ($null -eq $stream) { return $null }
        $frame = [Windows.Media.Imaging.BitmapFrame]::Create($stream, [Windows.Media.Imaging.BitmapCreateOptions]::None, [Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        $frame.Freeze()
        return $frame
    } catch { return $null }
    finally { if ($null -ne $stream) { $stream.Dispose() } }
}
$background = Read-Bitmap 'background.png'
if ($null -ne $background) {
    $brush = New-Object Windows.Media.ImageBrush
    $brush.ImageSource = $background; $brush.Stretch = 'UniformToFill'
    $ui.Root.Background = $brush
}
$xp = Read-Bitmap 'xp.png'
if ($null -ne $xp) { $ui.XpImage.Source = $xp } else { $ui.XpImage.Visibility = 'Collapsed' }
$icon = Read-Bitmap 'logo.ico'
if ($null -ne $icon) { $window.Icon = $icon }
$script:xpClicks = 0
$ui.XpImage.Add_MouseLeftButtonDown({
    $script:xpClicks++
    if ($script:xpClicks -eq 13) {
        $script:xpClicks = 0
        Start-Process 'https://www.youtube.com/watch?v=dQw4w9WgXcQ'
        [Windows.MessageBox]::Show($window,$script:strings.Egg,$script:strings.Secret,'OK','Information') | Out-Null
    }
})
$ui.Footer.Add_MouseLeftButtonUp({ Start-Process 'https://github.com/BraVRom' })

$script:player = $null
$script:soundStream = $null
try {
    $script:soundStream = Open-Asset 'reminder.wav'
    if ($null -ne $script:soundStream) {
        $script:player = [System.Media.SoundPlayer]::new($script:soundStream)
        $script:player.Load()
    }
} catch { }
$script:popups = New-Object System.Collections.ArrayList
function Show-Reminder([string]$title,[string]$message) {
    try { if ($null -ne $script:player) { $script:player.Play() } } catch { }
    $popup = New-Object Windows.Window
    $popup.Title = $title; $popup.Width = 300; $popup.Height = 125
    $popup.ResizeMode = 'NoResize'; $popup.Topmost = $true; $popup.ShowActivated = $false
    $popup.ShowInTaskbar = $false; $popup.WindowStartupLocation = 'Manual'; $popup.Background = 'Black'; $popup.Owner = $window
    $label = New-Object Windows.Controls.TextBlock
    $label.Text = $message; $label.Foreground = 'Yellow'; $label.FontSize = 15; $label.FontWeight = 'Bold'
    $label.TextWrapping = 'Wrap'; $label.TextAlignment = 'Center'; $label.VerticalAlignment = 'Center'; $label.Margin = '12'
    $popup.Content = $label
    $area = [Windows.SystemParameters]::WorkArea
    $popup.Left = $area.Right - $popup.Width - 10
    $popup.Top = [Math]::Min($area.Bottom - $popup.Height, $area.Top + 10 + ($script:popups.Count * 135))
    $timer = New-Object Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromSeconds(8); $timer.Tag = $popup
    $popup.Tag = $timer
    $popup.Add_Closed({ param($sender,$eventArgs) $sender.Tag.Stop(); $script:popups.Remove($sender) })
    $timer.Add_Tick({ param($sender,$eventArgs) $sender.Stop(); if ($sender.Tag.IsVisible) { $sender.Tag.Close() } })
    [void]$script:popups.Add($popup)
    $popup.Show(); $timer.Start()
}
$coinsTimer = New-Object Windows.Threading.DispatcherTimer
$afkTimer = New-Object Windows.Threading.DispatcherTimer
$coinsTimer.Add_Tick({ Show-Reminder $script:strings.Coins $script:strings.CoinsAlert })
$afkTimer.Add_Tick({ Show-Reminder $script:strings.Afk $script:strings.AfkAlert })
function Update-Language {
    $script:strings = if ($ui.Language.SelectedIndex -eq 1) { $translations.es } else { $translations.en }
    $window.Title = $script:strings.Title
    $ui.CoinsLabel.Text = $script:strings.Coins; $ui.AfkLabel.Text = $script:strings.Afk
    $ui.CoinsUnit.Text = $script:strings.Min; $ui.AfkUnit.Text = $script:strings.Min
    $ui.CoinsButton.Content = if ($coinsTimer.IsEnabled) { $script:strings.CoinsStop } else { $script:strings.CoinsStart }
    $ui.AfkButton.Content = if ($afkTimer.IsEnabled) { $script:strings.AfkStop } else { $script:strings.AfkStart }
    $ui.Pin.Content = $script:strings.Pin; $ui.Compact.Content = $script:strings.Compact
}
function Switch-Timer($timer,$inputBox,$button) {
    if ($timer.IsEnabled) {
        $timer.Stop(); $inputBox.IsEnabled = $true; $button.Background = 'Black'; $button.Foreground = 'Yellow'
    } else {
        $minutes = [double]0
        if (-not [double]::TryParse($inputBox.Text,[ref]$minutes) -or [double]::IsNaN($minutes) -or [double]::IsInfinity($minutes) -or $minutes -le 0 -or $minutes -gt 120 -or [TimeSpan]::FromMinutes($minutes).TotalSeconds -lt 1) {
            [Windows.MessageBox]::Show($window,$script:strings.Invalid,$script:strings.Error,'OK','Error') | Out-Null; return
        }
        $timer.Interval = [TimeSpan]::FromMinutes($minutes); $timer.Start()
        $inputBox.IsEnabled = $false; $button.Background = 'DarkRed'; $button.Foreground = 'White'
    }
    Update-Language
}
function Update-Compact {
    if ($ui.Compact.IsChecked) {
        $window.Width = 300; $ui.ContentPanel.Margin = '8'; $ui.XpImage.Visibility = 'Collapsed'; $ui.Footer.Visibility = 'Collapsed'
        foreach ($button in @($ui.CoinsButton,$ui.AfkButton)) { $button.Height = 28; $button.Margin = '0,1,0,3' }
        foreach ($label in @($ui.CoinsLabel,$ui.AfkLabel)) { $label.Margin = '0,2,0,2' }
    } else {
        $window.Width = 340; $ui.ContentPanel.Margin = '18'; $ui.Footer.Visibility = 'Visible'
        if ($null -ne $xp) { $ui.XpImage.Visibility = 'Visible' }
        foreach ($button in @($ui.CoinsButton,$ui.AfkButton)) { $button.Height = 40; $button.Margin = '0,4,0,8' }
        foreach ($label in @($ui.CoinsLabel,$ui.AfkLabel)) { $label.Margin = '0,6,0,5' }
    }
}
$ui.Language.Add_SelectionChanged({ Update-Language })
$ui.Pin.Add_Checked({ $window.Topmost = $true }); $ui.Pin.Add_Unchecked({ $window.Topmost = $false })
$ui.Compact.Add_Checked({ Update-Compact }); $ui.Compact.Add_Unchecked({ Update-Compact })
$ui.CoinsButton.Add_Click({ Switch-Timer $coinsTimer $ui.CoinsInput $ui.CoinsButton })
$ui.AfkButton.Add_Click({ Switch-Timer $afkTimer $ui.AfkInput $ui.AfkButton })
$window.Add_Closed({
    $coinsTimer.Stop(); $afkTimer.Stop()
    foreach ($popup in @($script:popups.ToArray())) { if ($popup.IsVisible) { $popup.Close() } }
    if ($null -ne $script:player) { $script:player.Stop(); $script:player.Dispose() }
    if ($null -ne $script:soundStream) { $script:soundStream.Dispose() }
})
Update-Language
$window.ShowDialog() | Out-Null
