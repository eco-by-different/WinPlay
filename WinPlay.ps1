$startupPath = if ($args.Count -gt 0) { $args[0] } else { $null }
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type -AssemblyName System.Drawing

$native = @'
using System;using System.Drawing;using System.Drawing.Drawing2D;using System.Runtime.InteropServices;
public static class WinPlayNative{
[DllImport("kernel32.dll")]static extern IntPtr GetConsoleWindow();
[DllImport("user32.dll")]static extern bool ShowWindow(IntPtr h,int n);
[DllImport("kernel32.dll")]static extern uint SetThreadExecutionState(uint f);
[DllImport("user32.dll")]static extern bool DestroyIcon(IntPtr hIcon);
[DllImport("user32.dll")]static extern uint GetDoubleClickTime();
public static uint DoubleClickTime(){return GetDoubleClickTime();}
public static void HideConsole(){var h=GetConsoleWindow();if(h!=IntPtr.Zero)ShowWindow(h,0);}
public static void KeepAwake(bool a){SetThreadExecutionState(a?0x80000003u:0x80000000u);}

[StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)]
public struct ThumbButton{
public uint dwMask;public uint iId;public uint iBitmap;public IntPtr hIcon;
[MarshalAs(UnmanagedType.ByValTStr,SizeConst=260)]public string szTip;public uint dwFlags;
}
[ComImport,Guid("ea1afb91-9e28-4b86-90e9-9e9f8a5eefaf"),InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface ITaskbarList3{
void HrInit();void AddTab(IntPtr h);void DeleteTab(IntPtr h);void ActivateTab(IntPtr h);void SetActiveAlt(IntPtr h);
void MarkFullscreenWindow(IntPtr h,[MarshalAs(UnmanagedType.Bool)]bool f);
void SetProgressValue(IntPtr h,uint c,uint t);void SetProgressState(IntPtr h,int s);
void RegisterTab(IntPtr hTab,IntPtr hWndMDI);void UnregisterTab(IntPtr hTab);void SetTabOrder(IntPtr hTab,IntPtr hInsertBefore);
void SetTabActive(IntPtr hTab,IntPtr hWndMDI,uint dwReserved);
void ThumbBarAddButtons(IntPtr h,uint c,[In,MarshalAs(UnmanagedType.LPArray,SizeParamIndex=1)]ThumbButton[] p);
void ThumbBarUpdateButtons(IntPtr h,uint c,[In,MarshalAs(UnmanagedType.LPArray,SizeParamIndex=1)]ThumbButton[] p);
void ThumbBarSetImageList(IntPtr h,IntPtr himl);void SetOverlayIcon(IntPtr h,IntPtr icon,[MarshalAs(UnmanagedType.LPWStr)]string tip);
void SetThumbnailTooltip(IntPtr h,[MarshalAs(UnmanagedType.LPWStr)]string tip);void SetThumbnailClip(IntPtr h,ref IntPtr clip);
}
static ITaskbarList3 taskbar;static IntPtr taskbarHwnd=IntPtr.Zero;static Icon playIcon;static Icon pauseIcon;static IntPtr playHicon=IntPtr.Zero;static IntPtr pauseHicon=IntPtr.Zero;
static Icon MakeIcon(bool playing,out IntPtr hIcon){
hIcon=IntPtr.Zero;
using(Bitmap bmp=new Bitmap(32,32,System.Drawing.Imaging.PixelFormat.Format32bppArgb)){
using(Graphics g=Graphics.FromImage(bmp)){g.SmoothingMode=SmoothingMode.AntiAlias;g.Clear(Color.Transparent);
using(SolidBrush brush=new SolidBrush(Color.White)){if(playing){g.FillRectangle(brush,8,7,6,18);g.FillRectangle(brush,18,7,6,18);}else{g.FillPolygon(brush,new[]{new Point(8,6),new Point(8,26),new Point(25,16)});}}}
try{hIcon=bmp.GetHicon();return (Icon)Icon.FromHandle(hIcon).Clone();}
catch{if(hIcon!=IntPtr.Zero){DestroyIcon(hIcon);hIcon=IntPtr.Zero;}throw;}
}
}
static ThumbButton Button(bool playing){
return new ThumbButton{dwMask=0x2u|0x4u|0x8u,iId=1,iBitmap=0,hIcon=(playing?pauseIcon:playIcon).Handle,
szTip=(playing?"Pause":"Play"),dwFlags=0};
}
public static void InitTaskbar(IntPtr hwnd){
try{
Type t=Type.GetTypeFromCLSID(new Guid("56FDF344-FD6D-11d0-958A-006097C9A090"),true);
taskbar=(ITaskbarList3)Activator.CreateInstance(t);taskbar.HrInit();taskbarHwnd=hwnd;
playIcon=MakeIcon(false,out playHicon);pauseIcon=MakeIcon(true,out pauseHicon);ThumbButton[] b={Button(false)};
taskbar.ThumbBarAddButtons(hwnd,1,b);
}catch{ReleaseTaskbar();throw;}
}
public static void SetTaskbarState(bool playing){if(taskbar==null||taskbarHwnd==IntPtr.Zero)return;
ThumbButton[] b={Button(playing)};taskbar.ThumbBarUpdateButtons(taskbarHwnd,1,b);}
public static void ReleaseTaskbar(){
if(playIcon!=null){playIcon.Dispose();playIcon=null;}if(playHicon!=IntPtr.Zero){DestroyIcon(playHicon);playHicon=IntPtr.Zero;}
if(pauseIcon!=null){pauseIcon.Dispose();pauseIcon=null;}if(pauseHicon!=IntPtr.Zero){DestroyIcon(pauseHicon);pauseHicon=IntPtr.Zero;}
if(taskbar!=null){Marshal.FinalReleaseComObject(taskbar);taskbar=null;}taskbarHwnd=IntPtr.Zero;}
}
'@
Add-Type -TypeDefinition $native -Language CSharp -ReferencedAssemblies ([System.Drawing.Bitmap].Assembly.Location)
[WinPlayNative]::HideConsole()

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="WinPlay 1.3 - powered by Windows" Width="780" Height="500" MinWidth="560" MinHeight="340" WindowStartupLocation="CenterScreen" Background="#0B0E13" Foreground="#F2F2F2" FontFamily="Segoe UI" FontSize="12">
<Window.Resources>
<Style TargetType="Button">
<Setter Property="Width" Value="70"/>
<Setter Property="Foreground" Value="#F2F2F2"/>
<Setter Property="Background" Value="#202530"/>
<Setter Property="BorderBrush" Value="#566174"/>
<Setter Property="BorderThickness" Value="1"/>
<Setter Property="Padding" Value="8,6"/>
<Setter Property="Margin" Value="0,0,5,0"/>
<Setter Property="Cursor" Value="Hand"/>
<Setter Property="Template">
<Setter.Value>
<ControlTemplate TargetType="Button">
<Border x:Name="ButtonBorder" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
<ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
</Border>
<ControlTemplate.Triggers>
<Trigger Property="IsMouseOver" Value="True">
<Setter TargetName="ButtonBorder" Property="Background" Value="#2B3442"/>
<Setter TargetName="ButtonBorder" Property="BorderBrush" Value="#2F80D0"/>
</Trigger>
<Trigger Property="IsPressed" Value="True">
<Setter TargetName="ButtonBorder" Property="Background" Value="#1476D4"/>
<Setter TargetName="ButtonBorder" Property="BorderBrush" Value="#76B7F2"/>
</Trigger>
<Trigger Property="Tag" Value="Muted">
<Setter TargetName="ButtonBorder" Property="Background" Value="#8A2E2E"/>
<Setter TargetName="ButtonBorder" Property="BorderBrush" Value="#C85A5A"/>
</Trigger>
<Trigger Property="Tag" Value="RepeatOn">
<Setter TargetName="ButtonBorder" Property="Background" Value="#2A6F4E"/>
<Setter TargetName="ButtonBorder" Property="BorderBrush" Value="#5AC28A"/>
</Trigger>
</ControlTemplate.Triggers>
</ControlTemplate>
</Setter.Value>
</Setter>
</Style>
<Style TargetType="Slider">
<Setter Property="Foreground" Value="#1476D4"/>
</Style>
</Window.Resources>
<Grid x:Name="Root" Margin="14" AllowDrop="True">
<Grid.RowDefinitions>
<RowDefinition Height="*"/>
<RowDefinition Height="Auto"/>
<RowDefinition Height="Auto"/>
<RowDefinition Height="Auto"/>
</Grid.RowDefinitions>
<Border x:Name="VideoBorder" Background="Black" MinHeight="180">
<Grid>
<MediaElement x:Name="Player" LoadedBehavior="Manual" UnloadedBehavior="Manual" Stretch="Uniform" ScrubbingEnabled="True" Volume="0.30"/>
<TextBlock x:Name="DropHint" Text="DROP MEDIA HERE" Foreground="#F1C232" FontSize="16" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Center" IsHitTestVisible="False"/>
</Grid>
</Border>
<Grid x:Name="TimelinePanel" Grid.Row="1" Margin="0,10,0,5">
<Grid.ColumnDefinitions>
<ColumnDefinition Width="48"/>
<ColumnDefinition Width="*"/>
<ColumnDefinition Width="48"/>
</Grid.ColumnDefinitions>
<TextBlock x:Name="CurrentTime" Text="00:00" VerticalAlignment="Center"/>
<Slider x:Name="Timeline" Grid.Column="1" Margin="8,0" IsMoveToPointEnabled="True" Focusable="False"/>
<TextBlock x:Name="TotalTime" Grid.Column="2" Text="00:00" HorizontalAlignment="Right" VerticalAlignment="Center"/>
</Grid>
<Grid x:Name="Controls" Grid.Row="2" Margin="0,3,0,0">
<Grid.ColumnDefinitions>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="*"/>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="Auto"/>
<ColumnDefinition Width="100"/>
<ColumnDefinition Width="44"/>
</Grid.ColumnDefinitions>
<Button x:Name="OpenButton" Content="OPEN"/>
<Button x:Name="PlayButton" Grid.Column="1" Content="PLAY"/>
<Button x:Name="StopButton" Grid.Column="2" Content="STOP"/>
<Button x:Name="RepeatButton" Grid.Column="4" Content="REPEAT" Margin="0,0,6,0"/>
<Button x:Name="MuteButton" Grid.Column="5" Content="MUTE" Margin="0,0,6,0"/>
<TextBlock Grid.Column="6" Text="VOL" Margin="6,0,6,0" VerticalAlignment="Center"/>
<Slider x:Name="Volume" Grid.Column="7" Orientation="Horizontal" Minimum="0" Maximum="100" Value="30" TickFrequency="1" IsSnapToTickEnabled="True" SmallChange="5" LargeChange="10" IsMoveToPointEnabled="True" VerticalAlignment="Center" Focusable="False"/>
<TextBlock x:Name="VolumePercent" Grid.Column="8" Text="30%" Margin="4,0,0,0" VerticalAlignment="Center" HorizontalAlignment="Right" Foreground="#B8C4D8"/>
</Grid>
<TextBlock x:Name="Status" Grid.Row="3" Text="Ready. Drop a file or click Open." Foreground="#B8C4D8" FontStyle="Italic" Margin="2,10,0,0"/>
</Grid>
</Window>
'@

$reader = [System.Xml.XmlNodeReader]::new($xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)
$reader.Close()

'Root','VideoBorder','Player','DropHint','TimelinePanel','Timeline','CurrentTime','TotalTime','Controls','OpenButton','PlayButton','StopButton','RepeatButton','MuteButton','Volume','VolumePercent','Status' | ForEach-Object {
    Set-Variable -Name $_ -Value $window.FindName($_)
}

$brushConverter = [System.Windows.Media.BrushConverter]::new()
$osdText = [System.Windows.Controls.TextBlock]::new()
$osdText.Text = 'VOL 30%'
$osdText.Foreground = $brushConverter.ConvertFromString('#F2F2F2')
$osdText.FontFamily = [System.Windows.Media.FontFamily]::new('Segoe UI')
$osdText.FontSize = 14
$osdText.FontWeight = [System.Windows.FontWeights]::SemiBold

$osdBorder = [System.Windows.Controls.Border]::new()
$osdBorder.Background = $brushConverter.ConvertFromString('#C80B0E13')
$osdBorder.BorderBrush = $brushConverter.ConvertFromString('#566174')
$osdBorder.BorderThickness = [System.Windows.Thickness]::new(1)
$osdBorder.CornerRadius = [System.Windows.CornerRadius]::new(4)
$osdBorder.Padding = [System.Windows.Thickness]::new(10, 5, 10, 5)
$osdBorder.Child = $osdText

$osdPopup = [System.Windows.Controls.Primitives.Popup]::new()
$osdPopup.PlacementTarget = $window
$osdPopup.Placement = [System.Windows.Controls.Primitives.PlacementMode]::Relative
$osdPopup.AllowsTransparency = $true
$osdPopup.StaysOpen = $true
$osdPopup.IsHitTestVisible = $false
$osdPopup.Child = $osdBorder

$state = @{
    Loaded=$false; Playing=$false; Seeking=$false; Fullscreen=$false; Repeat=$false
    OldState=$null; Muted=$false
    LastMouseMove=[DateTime]::Now; LastMousePos=[System.Windows.Point]::new(-1,-1); OsdHideAt=[DateTime]::MinValue
}

function Update-OsdPosition {
    if (-not $state.Fullscreen -or -not $osdPopup.IsOpen) { return }
    $osdBorder.Measure([System.Windows.Size]::new([double]::PositiveInfinity, [double]::PositiveInfinity))
    $w = if ($osdBorder.DesiredSize.Width -gt 0) { $osdBorder.DesiredSize.Width } else { 90 }
    $osdPopup.HorizontalOffset = [Math]::Max(16, $window.ActualWidth - $w - 16)
    $osdPopup.VerticalOffset = 16
}

function Show-Osd([string]$text) {
    if (-not $state.Fullscreen) { return }
    $osdText.Text = $text
    $osdPopup.IsOpen = $true
    Update-OsdPosition
    $state.OsdHideAt = [DateTime]::Now.AddSeconds(1.5)
}

function Format-Time([TimeSpan]$time) {
    if ($time.TotalHours -ge 1) { '{0}:{1:00}:{2:00}' -f ($time.Days * 24 + $time.Hours), $time.Minutes, $time.Seconds }
    else { '{0:00}:{1:00}' -f $time.Minutes, $time.Seconds }
}

function Set-Playing([bool]$value) {
    $resumeClickTimer.Stop()
    $state.Playing = $value
    $PlayButton.Content = if ($value) { 'PAUSE' } else { 'PLAY' }
    [WinPlayNative]::SetTaskbarState($value)
    [WinPlayNative]::KeepAwake($value)
}

function Reset-Timeline([switch]$ClearDuration) {
    $Timeline.Value = 0
    $CurrentTime.Text = '00:00'
    if ($ClearDuration) {
        $Timeline.Maximum = 1
        $TotalTime.Text = '00:00'
    }
}

function Reset-PlayerUI {
    $DropHint.Text = 'DROP MEDIA HERE'
    $DropHint.Visibility = 'Visible'
    $window.Title = 'WinPlay 1.3 - powered by Windows'
}

function Update-MuteUI {
    $MuteButton.Content = if ($state.Muted) { 'UNMUTE' } else { 'MUTE' }
    $MuteButton.Tag = if ($state.Muted -or $Volume.Value -eq 0) { 'Muted' } else { $null }
}

function Update-Volume([double]$value) {
    $percent = [int][Math]::Round([Math]::Max(0, [Math]::Min(100, $value)))
    $Player.Volume = $percent / 100.0
    # Any direct volume change cancels explicit mute; 0% is silence, not a mute toggle.
    $state.Muted = $false
    $Player.IsMuted = $false
    $VolumePercent.Text = "$percent%"
    Update-MuteUI
}

function Adjust-Volume([int]$delta) {
    $current = [int][Math]::Round($Volume.Value)
    $target = [Math]::Max(0, [Math]::Min(100, $current + $delta))
    if ($target -ne $current) {
        $Volume.Value = $target
        Show-Osd $(if ($target -eq 0 -or $state.Muted) { 'MUTED' } else { "VOL $target%" })
    }
}

function Open-Media([string]$path) {
    if ([IO.Directory]::Exists($path)) {
        $Status.Text = 'FOLDERS CANNOT BE OPENED. SELECT ONE MEDIA FILE.'
        return
    }
    if (-not [IO.File]::Exists($path)) {
        $Status.Text = 'THE SELECTED FILE DOES NOT EXIST.'
        return
    }
    try {
        $state.Seeking = $false
        $Player.Stop()
        $Player.Close()
        $Player.Source = $null
        Set-Playing $false
        $state.Loaded = $false
        Reset-Timeline -ClearDuration
        $DropHint.Visibility = 'Visible'
        $DropHint.Text = 'LOADING...'
        $fileName = [IO.Path]::GetFileName($path)
        $window.Title = "$fileName - WinPlay"
        $Status.Text = "LOADING: $fileName"
        $Player.Source = [Uri]::new([IO.Path]::GetFullPath($path), [UriKind]::Absolute)
        $Player.Play()
    }
    catch {
        $state.Loaded = $false
        Reset-PlayerUI
        $Status.Text = 'UNABLE TO OPEN THE SELECTED FILE.'
    }
}

function Toggle-Play {
    if (-not $state.Loaded) { return }
    if ($state.Playing) {
        $Player.Pause()
        Set-Playing $false
        $Status.Text = 'PAUSED.'
    } else {
        $position = $Player.Position
        $Player.Play()
        $Player.Position = $position
        Set-Playing $true
        $Status.Text = 'PLAYING.'
    }
}

function Stop-Media {
    if (-not $state.Loaded) { return }
    $Player.Stop()
    $Player.Position = [TimeSpan]::Zero
    Reset-Timeline
    Set-Playing $false
    $Status.Text = 'STOPPED.'
}

function Set-MediaPosition([double]$seconds) {
    if (-not $state.Loaded) { return }
    $target = [Math]::Max(0, [Math]::Min($Timeline.Maximum, $seconds))
    $Player.Position = [TimeSpan]::FromSeconds($target)
    if (-not $state.Seeking) { $Timeline.Value = $target }
    $CurrentTime.Text = Format-Time $Player.Position
}

function Seek-By([double]$seconds) {
    if (-not $state.Loaded) { return }
    Set-MediaPosition ($Player.Position.TotalSeconds + $seconds)
}

function Toggle-Repeat {
    $state.Repeat = -not $state.Repeat
    $RepeatButton.Tag = if ($state.Repeat) { 'RepeatOn' } else { $null }
    $Status.Text = if ($state.Repeat) { 'REPEAT ON.' } else { 'REPEAT OFF.' }
}

function Toggle-Mute {
    $percent = [int][Math]::Round($Volume.Value)
    if ($percent -eq 0) {
        # 0% already means silence. Do not turn it into an explicit mute state.
        $state.Muted = $false
    } else {
        $state.Muted = -not $state.Muted
    }
    $Player.IsMuted = $state.Muted
    Update-MuteUI
    Show-Osd $(if ($state.Muted -or $percent -eq 0) { 'MUTED' } else { "VOL $percent%" })
}

function Toggle-Fullscreen {
    $resumeClickTimer.Stop()
    if (-not $state.Fullscreen) {
        if (-not $state.Loaded -or $Player.NaturalVideoWidth -le 0 -or $Player.NaturalVideoHeight -le 0) { return }
        $state.OldState = $window.WindowState
        $window.WindowState = 'Normal'
        $window.WindowStyle = 'None'
        $window.ResizeMode = 'NoResize'
        $Root.Margin = 0
        $TimelinePanel.Visibility = 'Collapsed'
        $Controls.Visibility = 'Collapsed'
        $Status.Visibility = 'Collapsed'
        $window.WindowState = 'Maximized'
        $state.LastMouseMove = [DateTime]::Now
        $state.Fullscreen = $true
        Update-OsdPosition
    } else {
        $osdPopup.IsOpen = $false
        $window.WindowState = 'Normal'
        $window.WindowStyle = 'SingleBorderWindow'
        $window.ResizeMode = 'CanResize'
        $Root.Margin = 14
        $TimelinePanel.Visibility = 'Visible'
        $Controls.Visibility = 'Visible'
        $Status.Visibility = 'Visible'
        $window.WindowState = $state.OldState
        [Windows.Input.Mouse]::OverrideCursor = $null
        $state.Fullscreen = $false
    }
}

$openDialog = [Microsoft.Win32.OpenFileDialog]::new()
$openDialog.Title = 'Open media'
$openDialog.Filter = 'Media files|*.mp4;*.mkv;*.avi;*.mov;*.wmv;*.m4v;*.mp3;*.wav;*.wma;*.m4a;*.aac;*.flac|All files|*.*'
$openDialog.Multiselect = $false
function Show-OpenDialog {
    if ($openDialog.ShowDialog($window)) { Open-Media $openDialog.FileName }
}

$OpenButton.Add_Click({ Show-OpenDialog })
$PlayButton.Add_Click({ Toggle-Play })
$StopButton.Add_Click({ Stop-Media })
$RepeatButton.Add_Click({ Toggle-Repeat })
$MuteButton.Add_Click({ Toggle-Mute })

Update-Volume $Volume.Value
$Volume.Add_ValueChanged({
    param($sender, $e)
    Update-Volume ([double]$e.NewValue)
})

$window.Add_PreviewMouseWheel({
    param($sender, $e)
    Adjust-Volume ($(if ($e.Delta -gt 0) { 5 } else { -5 }))
    $e.Handled = $true
})

$window.Add_PreviewMouseMove({
    param($sender, $e)
    $pos = $e.GetPosition($window)
    if ([Math]::Abs($pos.X - $state.LastMousePos.X) -gt 2 -or [Math]::Abs($pos.Y - $state.LastMousePos.Y) -gt 2) {
        $state.LastMousePos = $pos
        $state.LastMouseMove = [DateTime]::Now
        if ($state.Fullscreen -and $null -ne [Windows.Input.Mouse]::OverrideCursor) {
            [Windows.Input.Mouse]::OverrideCursor = $null
        }
    }
})

$window.Add_SizeChanged({ Update-OsdPosition })
$window.Add_LocationChanged({ Update-OsdPosition })
$window.Add_Deactivated({ $osdPopup.IsOpen = $false })

$resumeClickTimer = [Windows.Threading.DispatcherTimer]::new()
$resumeClickTimer.Interval = [TimeSpan]::FromMilliseconds(200)
$resumeClickTimer.Add_Tick({
    $resumeClickTimer.Stop()
    if ($state.Loaded -and -not $state.Playing) { Toggle-Play }
})

$VideoBorder.Add_MouseLeftButtonDown({
    param($sender, $e)
    if ($e.ClickCount -eq 2) {
        if ($resumeClickTimer.IsEnabled) {
            $resumeClickTimer.Stop()
        } elseif ($state.Loaded) {
            Toggle-Play
        }
        Toggle-Fullscreen
    } elseif ($e.ClickCount -eq 1 -and $state.Loaded) {
        if ($state.Playing) { Toggle-Play } else { $resumeClickTimer.Start() }
    }
})

$Root.Add_PreviewDragOver({
    param($sender, $e)
    $e.Effects = if ($e.Data.GetDataPresent([Windows.DataFormats]::FileDrop)) { 'Copy' } else { 'None' }
    $e.Handled = $true
})
$Root.Add_Drop({
    param($sender, $e)
    $files = @($e.Data.GetData([Windows.DataFormats]::FileDrop))
    if ($files.Count -ne 1 -or $null -eq $files[0]) {
        $Status.Text = 'DROP ONE FILE AT A TIME.'
        return
    }
    Open-Media $files[0]
})

$Player.Add_MediaOpened({
    $state.Loaded = $true
    $state.Seeking = $false
    Set-Playing $true
    $hasVideo = $Player.NaturalVideoWidth -gt 0 -and $Player.NaturalVideoHeight -gt 0
    $fileName = if ($null -ne $Player.Source -and $Player.Source.IsFile) {
        [IO.Path]::GetFileName($Player.Source.LocalPath)
    } else { 'Media' }
    $window.Title = "$fileName - WinPlay"
    if ($hasVideo) {
        $DropHint.Visibility = 'Collapsed'
    } else {
        $DropHint.Text = "AUDIO  |  $fileName"
        $DropHint.Visibility = 'Visible'
    }
    if ($Player.NaturalDuration.HasTimeSpan) {
        $Timeline.Maximum = $Player.NaturalDuration.TimeSpan.TotalSeconds
        $TotalTime.Text = Format-Time $Player.NaturalDuration.TimeSpan
    }
    $Timeline.Value = [Math]::Min($Timeline.Maximum, $Player.Position.TotalSeconds)
    $CurrentTime.Text = Format-Time $Player.Position
    $Status.Text = 'PLAYING.'
})

$Player.Add_MediaEnded({
    if ($state.Repeat) {
        $Player.Stop()
        $Player.Position = [TimeSpan]::Zero
        $Player.Play()
        Set-Playing $true
        $Status.Text = 'REPEATING.'
    } else {
        $Player.Stop()
        Reset-Timeline
        Set-Playing $false
        $Status.Text = 'FINISHED.'
    }
})

$Player.Add_MediaFailed({
    param($sender, $e)
    $state.Loaded = $false
    Set-Playing $false
    Reset-Timeline -ClearDuration
    Reset-PlayerUI
    $Status.Text = "WINDOWS COULD NOT PLAY THIS MEDIA: $($e.ErrorException.Message)"
})

$Timeline.Add_PreviewMouseLeftButtonDown({ $state.Seeking = $true })
# During dragging, update the preview only; seek once when the mouse is released.
$Timeline.Add_ValueChanged({
    if ($state.Seeking -and $state.Loaded) {
        $CurrentTime.Text = Format-Time ([TimeSpan]::FromSeconds($Timeline.Value))
    }
})
$Timeline.Add_PreviewMouseLeftButtonUp({
    if ($state.Loaded) { Set-MediaPosition $Timeline.Value }
    $state.Seeking = $false
})
$Timeline.Add_LostMouseCapture({ $state.Seeking = $false })

$keyHandler = [Windows.Input.KeyEventHandler]{
    param($sender, $e)
    switch ($e.Key) {
        Space    { Toggle-Play }
        Left     { Seek-By -5 }
        Right    { Seek-By 5 }
        Up       { Adjust-Volume 5 }
        Down     { Adjust-Volume -5 }
        M        { Toggle-Mute }
        R        { Toggle-Repeat }
        F11      { Toggle-Fullscreen }
        Escape   { if ($state.Fullscreen) { Toggle-Fullscreen } else { return } }
        O        { if ([Windows.Input.Keyboard]::Modifiers -band [Windows.Input.ModifierKeys]::Control) { Show-OpenDialog } else { return } }
        default  { return }
    }
    $e.Handled = $true
}
$window.AddHandler([Windows.Input.Keyboard]::PreviewKeyDownEvent, $keyHandler, $true)

$timer = [Windows.Threading.DispatcherTimer]::new()
$timer.Interval = [TimeSpan]::FromMilliseconds(250)
$timer.Add_Tick({
    if ($state.Loaded -and -not $state.Seeking) {
        $Timeline.Value = [Math]::Min($Timeline.Maximum, $Player.Position.TotalSeconds)
        $CurrentTime.Text = Format-Time $Player.Position
    }
    if ($osdPopup.IsOpen -and (-not $state.Fullscreen -or [DateTime]::Now -ge $state.OsdHideAt)) {
        $osdPopup.IsOpen = $false
    }
    if ($state.Fullscreen -and $null -eq [Windows.Input.Mouse]::OverrideCursor) {
        if (([DateTime]::Now - $state.LastMouseMove).TotalSeconds -ge 2.5) {
            [Windows.Input.Mouse]::OverrideCursor = [Windows.Input.Cursors]::None
        }
    }
})
$timer.Start()

$window.Add_Loaded({
    $hwnd = [System.Windows.Interop.WindowInteropHelper]::new($window).Handle
    try { [WinPlayNative]::InitTaskbar($hwnd) } catch { $Status.Text = "TASKBAR BUTTON ERROR: $($_.Exception.Message)" }
    $source = [System.Windows.Interop.HwndSource]::FromHwnd($hwnd)
    $script:winPlaySource = $source
    $script:winPlayHook = [System.Windows.Interop.HwndSourceHook]{
        param($wnd, $message, $wParam, $lParam, [ref]$handled)
        if ($message -eq 0x111 -and (($wParam.ToInt64() -band 0xFFFF) -eq 1) -and ((($wParam.ToInt64() -shr 16) -band 0xFFFF) -eq 0x1800)) {
            Toggle-Play
            $handled.Value = $true
        }
        [IntPtr]::Zero
    }
    $source.AddHook($script:winPlayHook)
    if ($startupPath) { Open-Media $startupPath }
})

$window.Add_Closed({
    $resumeClickTimer.Stop()
    $osdPopup.IsOpen = $false
    [Windows.Input.Mouse]::OverrideCursor = $null
    $timer.Stop()
    if ($null -ne $script:winPlaySource -and $null -ne $script:winPlayHook) {
        [void]$script:winPlaySource.RemoveHook($script:winPlayHook)
    }
    $Player.Close()
    [WinPlayNative]::KeepAwake($false)
    [WinPlayNative]::ReleaseTaskbar()
})
[void]$window.ShowDialog()