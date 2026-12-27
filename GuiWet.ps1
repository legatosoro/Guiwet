& {
Add-Type -AssemblyName PresentationFramework
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    [Windows.MessageBox]::Show('No se encontró winget. Instala "Instalador de aplicación" desde Microsoft Store.', 'GuiWet') | Out-Null
    return
}

# Color de la barra de título (Windows 11)
if (-not ('GW.Dwm' -as [type])) {
    Add-Type -Namespace GW -Name Dwm -MemberDefinition @'
[DllImport("dwmapi.dll")]
public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attribute, ref int value, int size);
'@
}

# Para ocultar el icono y el texto de la barra de título
if (-not ('GW.Caption' -as [type])) {
    Add-Type -Namespace GW -Name Caption -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)]
public struct Options { public uint Flags; public uint Mask; }
[DllImport("uxtheme.dll")]
public static extern int SetWindowThemeAttribute(IntPtr hwnd, int attribute, ref Options options, uint size);
'@
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="GuiWet" Width="1120" Height="660" MinWidth="1000" MinHeight="520" WindowStartupLocation="CenterScreen" UseLayoutRounding="True"
        Background="{DynamicResource Bg}" Foreground="{DynamicResource Text}" FontFamily="Segoe UI Variable Text, Segoe UI" FontSize="14">
  <Window.Resources>
    <FontFamily x:Key="Icons">Segoe Fluent Icons, Segoe MDL2 Assets</FontFamily>
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="8"/><Setter Property="MinWidth" Value="8"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ScrollBar">
        <Grid Background="Transparent"><Track x:Name="PART_Track" IsDirectionReversed="True"><Track.Thumb><Thumb><Thumb.Template>
          <ControlTemplate TargetType="Thumb"><Border Width="3" CornerRadius="1.5" Background="{DynamicResource Strong}"/></ControlTemplate>
        </Thumb.Template></Thumb></Track.Thumb></Track></Grid>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="Button">
      <Setter Property="Background" Value="{DynamicResource Accent}"/><Setter Property="Foreground" Value="{DynamicResource OnAccent}"/>
      <Setter Property="BorderThickness" Value="0"/><Setter Property="Height" Value="32"/><Setter Property="Padding" Value="14,0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Grid x:Name="G">
          <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5"/>
          <Border x:Name="H" CornerRadius="5" Background="{DynamicResource Text}" Opacity="0"/>
          <ContentPresenter Margin="{TemplateBinding Padding}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="H" Property="Opacity" Value="0.06"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="H" Property="Opacity" Value="0.12"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="G" Property="Opacity" Value="0.45"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="SoftBtn" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="{DynamicResource Panel}"/><Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Edge}"/><Setter Property="BorderThickness" Value="1"/>
    </Style>
    <Style x:Key="Nav" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/><Setter Property="Height" Value="36"/>
      <Setter Property="Margin" Value="0,0,0,4"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Grid>
          <Border x:Name="B" CornerRadius="6" Background="Transparent"/>
          <Border x:Name="M" Width="3" Height="17" CornerRadius="1.5" HorizontalAlignment="Left" Background="{DynamicResource Accent}" Visibility="Collapsed"/>
          <ContentPresenter Margin="14,0" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="B" Property="Background" Value="{DynamicResource Soft}"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="B" Property="Background" Value="{DynamicResource Soft}"/></Trigger>
          <Trigger Property="Uid" Value="on">
            <Setter TargetName="B" Property="Background" Value="{DynamicResource Soft}"/><Setter TargetName="M" Property="Visibility" Value="Visible"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="Chip" TargetType="Button">
      <Setter Property="Background" Value="{DynamicResource Panel}"/><Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Line}"/><Setter Property="Height" Value="32"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Grid>
          <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="16"/>
          <Border x:Name="H" CornerRadius="16" Background="{DynamicResource Text}" Opacity="0"/>
          <ContentPresenter Margin="15,0" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="H" Property="Opacity" Value="0.06"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="ChipOn" TargetType="Button" BasedOn="{StaticResource Chip}">
      <Setter Property="Background" Value="{DynamicResource Accent}"/><Setter Property="Foreground" Value="{DynamicResource OnAccent}"/><Setter Property="BorderBrush" Value="{DynamicResource Accent}"/>
    </Style>
    <Style x:Key="ChipGray" TargetType="Button" BasedOn="{StaticResource Chip}"><Setter Property="Background" Value="{DynamicResource Soft}"/></Style>
    <Style TargetType="TextBox">
      <Setter Property="Height" Value="32"/><Setter Property="Foreground" Value="{DynamicResource Text}"/><Setter Property="CaretBrush" Value="{DynamicResource Text}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TextBox">
        <Grid>
          <Border Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="5"/>
          <Border x:Name="U" Height="6" VerticalAlignment="Bottom" BorderThickness="0,0,0,1" CornerRadius="0,0,5,5" BorderBrush="{DynamicResource Strong}"/>
          <TextBlock Text="&#xE721;" FontFamily="{StaticResource Icons}" Margin="13,0,0,0" HorizontalAlignment="Left" VerticalAlignment="Center" Foreground="{DynamicResource Muted}"/>
          <TextBlock x:Name="Hint" Text="{TemplateBinding Tag}" Margin="40,0,8,0" VerticalAlignment="Center" Foreground="{DynamicResource Muted}" Visibility="Collapsed" IsHitTestVisible="False"/>
          <ScrollViewer x:Name="PART_ContentHost" Margin="38,0,30,0" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="Text" Value=""><Setter TargetName="Hint" Property="Visibility" Value="Visible"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="U" Property="BorderBrush" Value="{DynamicResource Accent}"/><Setter TargetName="U" Property="BorderThickness" Value="0,0,0,2"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
        <Grid x:Name="G" Background="Transparent">
          <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition/></Grid.ColumnDefinitions>
          <Border x:Name="Box" Width="19" Height="19" CornerRadius="4" BorderThickness="1" BorderBrush="{DynamicResource Strong}" Background="{DynamicResource Panel}" VerticalAlignment="Center">
            <TextBlock x:Name="Tick" Text="&#xE73E;" FontFamily="{StaticResource Icons}" FontSize="12" Foreground="{DynamicResource OnAccent}" HorizontalAlignment="Center" VerticalAlignment="Center" Visibility="Collapsed"/>
          </Border>
          <ContentPresenter Grid.Column="1" Margin="10,0,0,0" VerticalAlignment="Center"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsChecked" Value="True"><Setter TargetName="Box" Property="Background" Value="{DynamicResource Accent}"/><Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Accent}"/><Setter TargetName="Tick" Property="Visibility" Value="Visible"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Box" Property="BorderThickness" Value="2"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="G" Property="Opacity" Value="0.55"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBoxItem">
        <Border x:Name="B" Padding="9,6" CornerRadius="4" Background="Transparent"><ContentPresenter/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsHighlighted" Value="True"><Setter TargetName="B" Property="Background" Value="{DynamicResource Soft}"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Height" Value="31"/><Setter Property="Foreground" Value="{DynamicResource Text}"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBox">
        <Grid>
          <ToggleButton Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
            <ToggleButton.Template><ControlTemplate TargetType="ToggleButton">
              <Border Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="5">
                <TextBlock Text="&#xE70D;" FontFamily="{StaticResource Icons}" FontSize="10" Foreground="{DynamicResource Muted}" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,11,0"/>
              </Border>
            </ControlTemplate></ToggleButton.Template>
          </ToggleButton>
          <ContentPresenter Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" Margin="12,0,26,0" VerticalAlignment="Center" IsHitTestVisible="False"/>
          <Popup x:Name="PART_Popup" IsOpen="{TemplateBinding IsDropDownOpen}" Placement="Bottom" AllowsTransparency="True" Focusable="False">
            <Border Background="{DynamicResource Popup}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="7" Padding="3" MaxHeight="240" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}">
              <ScrollViewer><ItemsPresenter/></ScrollViewer>
            </Border>
          </Popup>
        </Grid>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Grid x:Name="Root">
    <Grid.ColumnDefinitions><ColumnDefinition Width="192"/><ColumnDefinition/></Grid.ColumnDefinitions>
    <DockPanel Margin="8,0,8,8">
      <Button x:Name="BtnSettings" DockPanel.Dock="Bottom" Tag="Ajustes" Style="{StaticResource Nav}" Margin="0"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE713;" FontFamily="{StaticResource Icons}" FontSize="17" Width="18" VerticalAlignment="Center"/><TextBlock Text="Ajustes" Margin="14,0,0,0"/></StackPanel></Button>
      <StackPanel VerticalAlignment="Top">
        <StackPanel Orientation="Horizontal" Margin="14,13,0,15"><Image x:Name="LogoImage" Width="30" Height="30" RenderOptions.BitmapScalingMode="HighQuality"/><TextBlock Text="GuiWet" FontSize="21" FontWeight="SemiBold" Margin="13,0,0,0" VerticalAlignment="Center"/></StackPanel>
        <Button x:Name="NavOne" Style="{StaticResource Nav}"><StackPanel Orientation="Horizontal">
          <Canvas Width="18" Height="17">
            <Path Stroke="{DynamicResource Text}" StrokeThickness="1.2" StrokeLineJoin="Round" Data="M1.5,2.5 H8 V9 H14.5 V15.5 H1.5 Z M8,9 V15.5 M1.5,9 H8"/>
            <Path x:Name="Diamond" Stroke="{DynamicResource Text}" StrokeThickness="1.2" StrokeLineJoin="Round" Data="M13.2,0.8 L16.8,4.4 13.2,8 9.6,4.4 Z"/>
          </Canvas><TextBlock Text="Individual" Margin="14,0,0,0"/></StackPanel></Button>
        <Button x:Name="NavImport" Style="{StaticResource Nav}"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE896;" FontFamily="{StaticResource Icons}" FontSize="17" Width="18" VerticalAlignment="Center"/><TextBlock Text="Importar" Margin="14,0,0,0"/></StackPanel></Button>
        <Button x:Name="NavExport" Style="{StaticResource Nav}"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE898;" FontFamily="{StaticResource Icons}" FontSize="17" Width="18" VerticalAlignment="Center"/><TextBlock Text="Exportar" Margin="14,0,0,0"/></StackPanel></Button>
        <Button x:Name="NavCart" Style="{StaticResource Nav}"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE7BF;" FontFamily="{StaticResource Icons}" FontSize="17" Width="18" VerticalAlignment="Center"/><TextBlock x:Name="CartLabel" Text="Carrito (0)" Margin="14,0,0,0"/></StackPanel></Button>
      </StackPanel>
    </DockPanel>
    <Border Grid.Column="1" Background="{DynamicResource Content}" BorderBrush="{DynamicResource Line}" BorderThickness="1,1,0,0" CornerRadius="9,0,0,0"/>
    <Grid Grid.Column="1" Margin="19,19,19,8">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition/><RowDefinition Height="34"/></Grid.RowDefinitions>
      <Button x:Name="BtnTheme" HorizontalAlignment="Right" Width="38" Padding="0" Margin="0,0,0,14" FontFamily="{StaticResource Icons}" FontSize="16" Style="{StaticResource SoftBtn}"/>
      <Grid Grid.Row="1">
        <DockPanel x:Name="PageOne">
          <DockPanel DockPanel.Dock="Top">
            <Button x:Name="BtnClear" DockPanel.Dock="Right" Content="Borrar" Style="{StaticResource SoftBtn}" Margin="9,0,0,0"/>
            <Button x:Name="BtnSearch" DockPanel.Dock="Right" Content="Buscar" Margin="11,0,0,0" IsDefault="True"/>
            <TextBox x:Name="TxtSearch" Tag="Buscar aplicaciones..."/>
          </DockPanel>
          <DockPanel DockPanel.Dock="Top" Margin="0,25,0,17">
            <Button x:Name="BtnClearHistory" DockPanel.Dock="Right" Content="Borrar historial" Height="27" Style="{StaticResource SoftBtn}" Visibility="Collapsed"/>
            <StackPanel x:Name="ViewButtons" DockPanel.Dock="Right" Orientation="Horizontal">
              <Button x:Name="ViewGrid" Content="Iconos" Height="27" Style="{StaticResource SoftBtn}" Margin="0,0,6,0"/>
              <Button x:Name="ViewList" Content="Lista" Height="27" Style="{StaticResource SoftBtn}"/>
            </StackPanel>
            <TextBlock x:Name="Heading" FontSize="20" FontWeight="SemiBold" VerticalAlignment="Center"/>
          </DockPanel>
          <StackPanel x:Name="Chips" DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,21"/>
          <StackPanel x:Name="HistoryBar" DockPanel.Dock="Top" Margin="0,-6,0,10" Visibility="Collapsed">
            <WrapPanel x:Name="RecentSearches"/>
            <TextBlock x:Name="HistoryEmpty" Text="Todavía no hay historial. Aquí aparecerán tus búsquedas e instalaciones." Foreground="{DynamicResource Muted}" TextWrapping="Wrap"/>
          </StackPanel>
          <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="0,0,-11,0"><UniformGrid x:Name="List" Columns="2" VerticalAlignment="Top" Margin="0,0,-12,0"/></ScrollViewer>
        </DockPanel>
        <DockPanel x:Name="PageExport" Visibility="Collapsed">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,19">
            <Button x:Name="BtnScan" DockPanel.Dock="Right" Height="34" Padding="18,0"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE8FE;" FontFamily="{StaticResource Icons}" VerticalAlignment="Center" Margin="0,0,10,0"/><TextBlock Text="Escanear este equipo"/></StackPanel></Button>
            <TextBlock Text="Exportar aplicaciones" FontSize="20" FontWeight="SemiBold" VerticalAlignment="Center"/>
          </DockPanel>
          <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="0,0,0,19">
            <TextBox x:Name="TxtFilter" Width="231" Tag="Filtrar aplicaciones..." Margin="0,0,19,0"/>
            <Button x:Name="ChipAll" Tag="All" Content="Todas (0)" Style="{StaticResource ChipGray}" Margin="0,0,11,0"/>
            <Button x:Name="ChipWinget" Tag="Winget" Content="Instalables Winget (0)" Style="{StaticResource Chip}" Margin="0,0,11,0"/>
            <Button x:Name="ChipManual" Tag="Manual" Content="Manuales (0)" Style="{StaticResource Chip}"/>
          </StackPanel>
          <StackPanel x:Name="ExportActions" DockPanel.Dock="Bottom" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,11,0,0" IsEnabled="False">
            <Button x:Name="BtnAll" Content="Seleccionar todo" Height="34" Style="{StaticResource SoftBtn}"/>
            <Button x:Name="BtnNone" Content="Deseleccionar todo" Height="34" Style="{StaticResource SoftBtn}" Margin="9,0,0,0"/>
            <Button x:Name="BtnSave" Content="Exportar archivo" Height="34" Style="{StaticResource SoftBtn}" Margin="9,0,0,0"/>
            <Button x:Name="BtnInstallScan" Content="Pasar al carrito" Height="34" Margin="9,0,0,0"/>
          </StackPanel>
          <ProgressBar x:Name="Progress" DockPanel.Dock="Bottom" Height="4" Margin="0,8,0,0" Maximum="100" BorderThickness="0" Background="{DynamicResource Line}" Foreground="{DynamicResource Accent}" Visibility="Collapsed"/>
          <Border CornerRadius="8" BorderThickness="1" BorderBrush="{DynamicResource Line}" Background="{DynamicResource Panel}">
            <Grid>
              <TextBlock x:Name="ScanEmpty" Text="Pulsa «Escanear este equipo» para ver tus aplicaciones." Foreground="{DynamicResource Muted}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="ScanList"/></ScrollViewer>
            </Grid>
          </Border>
        </DockPanel>
        <DockPanel x:Name="PageCart" Visibility="Collapsed">
          <DockPanel DockPanel.Dock="Top" Margin="0,0,0,16">
            <Button x:Name="BtnEmptyCart" DockPanel.Dock="Right" Style="{StaticResource SoftBtn}" Margin="20,0,0,0"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE74D;" FontFamily="{StaticResource Icons}" VerticalAlignment="Center" Margin="0,0,9,0"/><TextBlock Text="Vaciar carrito"/></StackPanel></Button>
            <TextBox x:Name="TxtCartFilter" DockPanel.Dock="Right" Width="231" Tag="Filtrar en el carrito..."/>
            <TextBlock Text="Carrito de instalación" FontSize="20" FontWeight="SemiBold" VerticalAlignment="Center"/>
          </DockPanel>
          <ProgressBar x:Name="InstallProgress" DockPanel.Dock="Bottom" Height="4" Margin="0,0,0,10" Maximum="100" BorderThickness="0" Background="{DynamicResource Line}" Foreground="{DynamicResource Accent}" Visibility="Collapsed"/>
          <Border Margin="0,0,0,12" CornerRadius="8" BorderThickness="1" BorderBrush="{DynamicResource Line}" Background="{DynamicResource Panel}">
            <Grid>
              <TextBlock x:Name="CartEmpty" Text="Tu carrito está vacío." Foreground="{DynamicResource Muted}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel x:Name="CartList"/></ScrollViewer>
            </Grid>
          </Border>
        </DockPanel>
      </Grid>
      <DockPanel Grid.Row="2">
        <StackPanel x:Name="CartActions" DockPanel.Dock="Right" Orientation="Horizontal" Visibility="Collapsed">
          <Button x:Name="BtnLog" Content="Ver log" Style="{StaticResource SoftBtn}" Margin="0,0,9,0" Visibility="Collapsed"/>
          <Button x:Name="BtnSaveCart" Content="Exportar archivo" Style="{StaticResource SoftBtn}"/>
          <Button x:Name="BtnInstallAll" Margin="9,0,0,0"><StackPanel Orientation="Horizontal"><TextBlock Text="&#xE896;" FontFamily="{StaticResource Icons}" VerticalAlignment="Center" Margin="0,0,9,0"/><TextBlock x:Name="InstallText" Text="Instalar seleccionadas"/></StackPanel></Button>
        </StackPanel>
        <TextBlock x:Name="Status" Foreground="{DynamicResource Muted}" VerticalAlignment="Center" TextTrimming="CharacterEllipsis" Text="Escribe el nombre de una app y pulsa Enter."/>
      </DockPanel>
    </Grid>
  </Grid>
</Window>
'@

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'Root','BtnSettings','NavOne','NavImport','NavExport','NavCart','BtnSearch','TxtSearch','Status','List','BtnTheme','PageOne','PageCart','CartList','BtnInstallAll','BtnSaveCart','CartLabel','BtnClear','PageExport','BtnScan','Progress','ExportActions','BtnAll','BtnNone','BtnSave','BtnInstallScan','ScanList','ViewGrid','ViewList','Heading','Chips','ViewButtons','Diamond','CartActions','TxtFilter','ChipAll','ChipWinget','ChipManual','ScanEmpty','TxtCartFilter','BtnEmptyCart','CartEmpty','InstallText','BtnLog','InstallProgress','BtnClearHistory','HistoryBar','RecentSearches','HistoryEmpty','LogoImage' |
    ForEach-Object { $ui[$_] = $window.FindName($_) }
$cart = [ordered]@{}
# Iconos: base comunitaria de UniGetUI, guardada 7 días en el equipo
Add-Type -AssemblyName System.Drawing
$iconDb = @{ Text = $null; Apps = $null }
$iconCache = @{}
$appNames = @{}
function Get-IconUrl([string]$Id) {
    if ($null -eq $iconDb.Text) {
        $iconDb.Text = ''
        try {
            $folder = Join-Path $env:LOCALAPPDATA 'GuiWet'
            $file = Join-Path $folder 'icons.json'
            if (-not (Test-Path $file) -or (Get-Item $file).LastWriteTime -lt (Get-Date).AddDays(-7)) {
                New-Item $folder -ItemType Directory -Force | Out-Null
                [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
                Invoke-WebRequest 'https://raw.githubusercontent.com/Devolutions/UniGetUI/main/WebBasedData/screenshot-database-v2.json' -OutFile $file -UseBasicParsing -TimeoutSec 15
            }
            $iconDb.Text = [IO.File]::ReadAllText($file)
        } catch {}
    }
    $key = (($Id -split '\.' | Select-Object -Skip 1) -join '-').ToLower() -replace '[ _]', '-'
    $match = [regex]::Match($iconDb.Text, '"' + [regex]::Escape($key) + '"\s*:\s*\{\s*"icon"\s*:\s*"(https://[^"]+)"')
    if ($match.Success) { $match.Groups[1].Value }
}

# Respaldo: icono del programa ya instalado (el registro se lee una sola vez)
function Get-LocalIcon([string]$Name) {
    if ($null -eq $iconDb.Apps) {
        $iconDb.Apps = @(Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
            'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -and $_.DisplayIcon })
    }
    $app = $iconDb.Apps | Where-Object { $_.DisplayName -like "$([Management.Automation.WildcardPattern]::Escape($Name))*" } | Select-Object -First 1
    if (-not $app) { return }
    try {
        $path = ($app.DisplayIcon -replace ',\s*-?\d+$').Trim('"')
        $icon = [Drawing.Icon]::ExtractAssociatedIcon($path)
        [Windows.Interop.Imaging]::CreateBitmapSourceFromHIcon($icon.Handle, [Windows.Int32Rect]::Empty, [Windows.Media.Imaging.BitmapSizeOptions]::FromEmptyOptions())
    } catch {}
}

# ---------- Piezas visuales ----------
function New-Text([string]$Text, [double]$Size = 14, [string]$Color) {
    $block = New-Object Windows.Controls.TextBlock
    $block.Text = $Text; $block.FontSize = $Size; $block.VerticalAlignment = 'Center'; $block.TextTrimming = 'CharacterEllipsis'
    if ($Color) { $block.SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, $Color) }
    $block
}

function New-Label([int]$Code, [string]$Text, [string]$Color) {
    $panel = New-Object Windows.Controls.StackPanel; $panel.Orientation = 'Horizontal'
    $glyph = New-Text ([string][char]$Code) 14 $Color
    $glyph.FontFamily = $window.FindResource('Icons'); $glyph.Margin = '0,0,8,0'
    [void]$panel.Children.Add($glyph)
    [void]$panel.Children.Add((New-Text $Text))
    $panel
}

function New-Line([double]$Height) {
    $line = New-Object Windows.Controls.Border
    $line.Height = $Height; $line.Padding = '16,0'; $line.BorderThickness = '0,0,0,1'
    $line.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'Line')
    $line
}

# Inicial de la app y, encima, su icono si se consigue
function New-AppIcon([string]$Id, [string]$Name, [double]$Size) {
    $icon = New-Object Windows.Controls.Grid
    $icon.Width = $Size; $icon.Height = $Size; $icon.VerticalAlignment = 'Center'
    $letter = New-Text $Name.Substring(0, 1).ToUpper() ($Size / 2) 'Muted'
    $letter.HorizontalAlignment = 'Center'
    $image = New-Object Windows.Controls.Image
    [Windows.Media.RenderOptions]::SetBitmapScalingMode($image, 'HighQuality')
    $key = if ($Id) { "$Id|$($Size -lt 32)" } else { $Name }
    $source = $iconCache[$key]
    if (-not $source) {
        $known = $popular | Where-Object { $_[1] -eq $Id }
        if (-not $known -and $Size -lt 32) { $source = Get-LocalIcon $Name }
        if (-not $source) {
            $url = if ($known) { $known[3] } elseif ($Id) { Get-IconUrl $Id }
            if ($url) {
                try {
                    $policy = New-Object Net.Cache.RequestCachePolicy ([Net.Cache.RequestCacheLevel]::CacheIfAvailable)
                    $source = New-Object Windows.Media.Imaging.BitmapImage ([uri]$url), $policy
                } catch {}
            } else { $source = Get-LocalIcon $Name }
        }
        if ($source) { $iconCache[$key] = $source }
    }
    if ($source) {
        $image.Source = $source
        if ($source.IsDownloading) { $source.Add_DownloadCompleted({ $letter.Text = '' }.GetNewClosure()) }
        elseif ($source.PixelWidth -gt 1) { $letter.Text = '' }
    }
    [void]$icon.Children.Add($letter)
    [void]$icon.Children.Add($image)
    $icon
}

function Get-AppName([string]$Id) {
    if ($appNames[$Id]) { return $appNames[$Id] }
    $known = $popular | Where-Object { $_[1] -eq $Id }
    if ($known) { return $known[0] }
    $rest = @($Id -split '\.' | Select-Object -Skip 1) -join ' '
    if ($rest) { $rest } else { $Id }
}

$view = @{ Mode = 'Grid'; Popular = $true; Category = 'Todas'; Items = @(); Scan = 'All'; ExportStatus = 'Pulsa «Escanear este equipo» para comenzar.' }
$iconBase = 'https://raw.githubusercontent.com/homarr-labs/dashboard-icons/main/png/'
$popular = @(
    @('Firefox','Mozilla.Firefox','Navegadores',"$($iconBase)firefox.png",'Mozilla'),
    @('Google Chrome','Google.Chrome','Navegadores',"$($iconBase)google-chrome.png",'Google LLC'),
    @('Brave','Brave.Brave','Navegadores',"$($iconBase)brave.png",'Brave Software'),
    @('Opera','Opera.Opera','Navegadores',"$($iconBase)opera.png",'Opera'),
    @('7-Zip','7zip.7zip','Herramientas',"$($iconBase)7zip.png",'Igor Pavlov'),
    @('WinRAR','RARLab.WinRAR','Herramientas','https://i.postimg.cc/mrqHDZxJ/winrar.png','RARLab'),
    @('Revo Uninstaller','RevoUninstaller.RevoUninstaller','Herramientas','https://i.postimg.cc/PqFKpK5s/Revouninstallerpro-512.png','VS Revo Group'),
    @('Geek Uninstaller','GeekUninstaller.GeekUninstaller','Herramientas','https://www.google.com/s2/favicons?sz=128&domain=geekuninstaller.com','Geek'),
    @('WinSCP (FTP)','WinSCP.WinSCP','Herramientas','https://i.postimg.cc/3xtGsCtK/icon.png','Martin Prikryl'),
    @('Everything','voidtools.Everything','Herramientas','https://i.postimg.cc/rpwsh2hZ/everything-icon.png','voidtools'),
    @('Notepad++','Notepad++.Notepad++','Herramientas','https://upload.wikimedia.org/wikipedia/commons/f/f5/Notepad_plus_plus.png','Notepad++ Team'),
    @('Rufus','Rufus.Rufus','Herramientas','https://i.postimg.cc/VsS0dxJn/Rufus.png','Pete Batard'),
    @('LibreOffice','TheDocumentFoundation.LibreOffice','Ofimática',"$($iconBase)libreoffice.png",'The Document Foundation'),
    @('ONLYOFFICE','ONLYOFFICE.DesktopEditors','Ofimática',"$($iconBase)onlyoffice.png",'Ascensio System'),
    @('Adobe Acrobat Reader','Adobe.Acrobat.Reader.64-bit','Ofimática','https://i.postimg.cc/wvbKJzmr/acrobat.png','Adobe'),
    @('SumatraPDF','SumatraPDF.SumatraPDF','Ofimática','https://upload.wikimedia.org/wikipedia/commons/7/7b/Sumatra_PDF_logo.png','Krzysztof Kowalczyk'),
    @('Foxit PDF Reader','Foxit.FoxitReader','Ofimática','https://img.utdstc.com/icon/aab/566/aab566ff80c739e8a4d06f1fee8f87fb93c845c92d05751d2e372bde3eb26480:200','Foxit'),
    @('Microsoft Teams','Microsoft.Teams','Ofimática',"$($iconBase)microsoft-teams.png",'Microsoft'),
    @('Zoom','Zoom.Zoom','Ofimática',"$($iconBase)zoom.png",'Zoom'),
    @('Thunderbird','Mozilla.Thunderbird','Ofimática',"$($iconBase)thunderbird.png",'Mozilla'),
    @('Malwarebytes','Malwarebytes.Malwarebytes','Seguridad','https://upload.wikimedia.org/wikipedia/commons/thumb/2/27/Malwarebytes_Logo_%282016%29.svg/270px-Malwarebytes_Logo_%282016%29.svg.png','Malwarebytes'),
    @('Bitwarden','Bitwarden.Bitwarden','Seguridad',"$($iconBase)bitwarden.png",'Bitwarden'),
    @('KeePassXC','KeePassXCTeam.KeePassXC','Seguridad',"$($iconBase)keepassxc.png",'KeePassXC Team'),
    @('WireGuard','WireGuard.WireGuard','Seguridad',"$($iconBase)wireguard.png",'WireGuard')
)

# Ejecuta winget sin congelar la ventana
function Invoke-Winget([string]$Arguments) {
    $info = New-Object Diagnostics.ProcessStartInfo 'winget', "$Arguments --accept-source-agreements --disable-interactivity"
    $info.UseShellExecute = $false
    $info.CreateNoWindow = $true
    $info.RedirectStandardOutput = $true
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8
    $ui.Root.IsHitTestVisible = $false
    try {
        $process = [Diagnostics.Process]::Start($info)
        $task = $process.StandardOutput.ReadToEndAsync()
        while (-not $task.IsCompleted) {
            $window.Dispatcher.Invoke([action]{}, [Windows.Threading.DispatcherPriority]::Background)
            Start-Sleep -Milliseconds 30
        }
        $task.Result -split "`n" | ForEach-Object { ($_.TrimEnd("`r") -split "`r")[-1] }
    } finally { $ui.Root.IsHitTestVisible = $true }
}

# Los ID de winget llevan punto; los de Microsoft Store no
function Get-Source([string]$Id) { if ($Id -like '*.*') { 'winget' } else { 'msstore' } }

function Search-App([string]$Text) {
    Get-WingetTable "search --query `"$($Text -replace '"','')`""
}

function Get-WingetTable([string]$Arguments) {
    $lines = @(Invoke-Winget $Arguments)
    $sep = -1
    for ($i = 1; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^-{10,}') { $sep = $i; break } }
    if ($sep -lt 0) { return }
    $cols = [regex]::Matches($lines[$sep - 1], '\S+')
    $idAt = $cols[1].Index
    $verAt = $cols[2].Index
    $lines | Select-Object -Skip ($sep + 1) | Where-Object { $_.Length -gt $verAt } | ForEach-Object {
        [pscustomobject]@{
            Name = $_.Substring(0, $idAt).Trim()
            Id   = $_.Substring($idAt, $verAt - $idAt).Trim()
        }
    } | Where-Object { $_.Id -match '^[\w.+-]+$' }
}

function New-Cell($Element, [int]$Column, $Grid) {
    [Windows.Controls.Grid]::SetColumn($Element, $Column)
    $Element.VerticalAlignment = 'Center'
    $Grid.Children.Add($Element) | Out-Null
}

# Lo que el usuario eligió en una fila
function Get-Choice($Row) {
    $version = [string]$Row.Version.SelectedItem
    if ($version -eq 'Última' -or $version -notmatch '^[\w.+-]+$') { $version = $null }
    [pscustomobject]@{ Id = [string]$Row.Edition.SelectedItem.Tag; Version = $version }
}

# Las versiones se consultan solo al abrir el menú
$loadVersions = {
    if ($this.Uid -eq 'loaded') { return }
    $id = $this.Tag.Edition.SelectedItem.Tag
    $selected = [string]$this.SelectedItem
    $ui.Status.Text = "Consultando versiones de $id..."
    $lines = @(Invoke-Winget "show --id $id --exact --versions --source winget")
    $this.Uid = 'loaded'
    $this.Items.Clear()
    $this.Items.Add('Última') | Out-Null
    $start = $false
    foreach ($line in $lines) {
        if ($line -match '^-{3,}') { $start = $true; continue }
        if ($start -and $line.Trim()) { $this.Items.Add($line.Trim()) | Out-Null }
    }
    $this.SelectedItem = if ($this.Items.Contains($selected)) { $selected } else { 'Última' }
    $ui.Status.Text = "$($this.Items.Count - 1) versiones disponibles."
    $this.IsDropDownOpen = $true
}

# ---------- Historial (búsquedas e instalaciones), se guarda entre sesiones ----------
$historyFile = Join-Path $env:LOCALAPPDATA 'GuiWet\historial.json'
$history = @{ Searches = @(); Apps = @() }

function Read-History {
    try {
        if (-not (Test-Path $historyFile)) { return }
        $data = Get-Content -LiteralPath $historyFile -Raw -Encoding UTF8 | ConvertFrom-Json
        $history.Searches = @($data.Searches | Where-Object { $_ })
        $history.Apps = @($data.Apps | Where-Object { $_.Id })
    } catch {}
}

function Save-History {
    try {
        New-Item (Split-Path $historyFile) -ItemType Directory -Force | Out-Null
        [pscustomobject]@{ Searches = @($history.Searches); Apps = @($history.Apps) } |
            ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $historyFile -Encoding UTF8
    } catch {}
}

function Add-SearchHistory([string]$Text) {
    $history.Searches = @(@($Text) + @($history.Searches | Where-Object { $_ -ne $Text }) | Select-Object -First 10)
    Save-History
}

function Add-AppHistory([string]$Id, [string]$Name, [string]$Result) {
    $entry = [pscustomobject]@{ Id = $Id; Name = $Name; Result = $Result; Date = (Get-Date -Format 'dd/MM/yyyy HH:mm') }
    $history.Apps = @(@($entry) + @($history.Apps | Where-Object { $_.Id -ne $Id }) | Select-Object -First 40)
    Save-History
}

function Show-History {
    $ui.RecentSearches.Children.Clear()
    if ($history.Searches.Count) {
        $title = New-Text 'Búsquedas recientes:' 13 'Muted'
        $title.Margin = '0,0,10,8'
        [void]$ui.RecentSearches.Children.Add($title)
    }
    foreach ($term in $history.Searches) {
        $chip = New-Object Windows.Controls.Button
        $chip.Content = $term; $chip.Margin = '0,0,8,8'; $chip.Style = $window.FindResource('Chip')
        $chip.Add_Click({
            $ui.TxtSearch.Text = [string]$this.Content
            $ui.BtnSearch.RaiseEvent((New-Object Windows.RoutedEventArgs ([Windows.Controls.Button]::ClickEvent)))
        })
        [void]$ui.RecentSearches.Children.Add($chip)
    }
    foreach ($entry in $history.Apps) {
        Add-Row ([pscustomobject]@{ Name = $entry.Name; Note = "$($entry.Result) · $($entry.Date)"; Items = @([pscustomobject]@{ Edition = 'Estándar'; Id = $entry.Id }) })
    }
    $empty = -not ($history.Searches.Count -or $history.Apps.Count)
    $ui.HistoryEmpty.Visibility = if ($empty) { 'Visible' } else { 'Collapsed' }
    $ui.BtnClearHistory.IsEnabled = -not $empty
}

Read-History

# ---------- Instalación en silencio, una app tras otra ----------
$installState = @{}
$installer = @{ Queue = New-Object System.Collections.Queue; Errors = New-Object System.Collections.ArrayList; Job = $null; Log = $null; Running = $false; Stop = $false; Total = 0; Done = 0; Status = '' }
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

function Write-InstallLog([string]$Text) {
    if ($installer.Log) { Add-Content -LiteralPath $installer.Log -Value $Text -Encoding UTF8 }
}

function Open-InstallLog {
    if ($installer.Log -and (Test-Path $installer.Log)) { Start-Process notepad.exe -ArgumentList "`"$($installer.Log)`"" }
}

# Quita barras de progreso y animaciones de la salida de winget
function Get-CleanOutput([string]$Text) {
    $Text -split "`n" | ForEach-Object { ($_.TrimEnd("`r") -split "`r")[-1].TrimEnd() } |
        Where-Object { $_ -and $_ -notmatch '^[\s\\|/-]*$' -and $_ -notmatch '[\u2588\u2592]' }
}

# Códigos oficiales de winget (returnCodes.md)
function Get-InstallResult([int]$Code) {
    if ($Code -eq 0) { return @{ Text = 'Instalada'; Color = 'Ok'; Glyph = 0xE73E; Ok = $true; Detail = 'Instalación correcta.' } }
    if ($Code -in -1978335189, -1978335135, -1978334963, -1978334962) { return @{ Text = 'Ya instalada'; Color = 'Ok'; Glyph = 0xE73E; Ok = $true; Detail = 'Ya estaba instalada (igual o más reciente).' } }
    if ($Code -in -1978334967, -1978334965) { return @{ Text = 'Reiniciar PC'; Color = 'Warn'; Glyph = 0xE7E8; Ok = $true; Detail = 'Reinicia el equipo para terminar la instalación.' } }
    $messages = @{
        -1978335226 = 'Falló al ejecutar el instalador.'
        -1978335216 = 'No hay un instalador compatible con este equipo.'
        -1978335212 = 'No se encontró el paquete.'
        -1978335146 = 'El instalador no permite ejecutarse como administrador.'
        -1978335107 = 'winget no permite instalarla como administrador: abre GuiWet sin esos permisos.'
        -1978334975 = 'La app está abierta. Ciérrala y reintenta.'
        -1978334974 = 'Hay otra instalación en curso.'
        -1978334973 = 'Hay archivos en uso. Cierra la app y reintenta.'
        -1978334971 = 'No hay espacio en disco.'
        -1978334969 = 'Se necesita conexión a internet.'
        -1978334966 = 'Reinicia el equipo y reintenta.'
        -1978334964 = 'Instalación cancelada.'
        -1978334961 = 'Bloqueada por una directiva de la organización.'
    }
    $detail = if ($messages.ContainsKey($Code)) { $messages[$Code] } else { 'No se pudo instalar.' }
    @{ Text = 'Error'; Color = 'Danger'; Glyph = 0xE783; Ok = $false; Detail = ('{0} (0x{1:X8})' -f $detail, $Code) }
}

function Show-RowState($Row) {
    $state = $installState[[string]$Row.Check.Tag]
    if (-not $state) { $Row.State.Content = $null; return }
    $panel = New-Object Windows.Controls.StackPanel
    $label = New-Label $state.Glyph $state.Text $state.Color
    $label.Children[1].SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, $state.Color)
    [void]$panel.Children.Add($label)
    if ($state.Busy) {
        $bar = New-Object Windows.Controls.ProgressBar
        $bar.IsIndeterminate = $true; $bar.Height = 3; $bar.Width = 92; $bar.Margin = '0,4,0,0'; $bar.HorizontalAlignment = 'Left'; $bar.BorderThickness = 0
        $bar.SetResourceReference([Windows.Controls.Control]::ForegroundProperty, 'Accent')
        $bar.SetResourceReference([Windows.Controls.Control]::BackgroundProperty, 'Line')
        [void]$panel.Children.Add($bar)
    }
    $Row.State.Content = $panel
    $Row.State.ToolTip = $state.Detail
}

function Set-InstallState($Job, $State) {
    $installState[$Job.Id] = $State
    foreach ($line in $ui.CartList.Children) { if ([string]$line.Tag.Check.Tag -eq $Job.Id) { Show-RowState $line.Tag } }
    if ($Job.Button) {
        $Job.Button.Content = $State.Text
        $Job.Button.ToolTip = $State.Detail
        $Job.Button.IsEnabled = -not ($State.Busy -or $State.Waiting)
    }
}

# Mientras se instala no se puede cambiar lo que hay en el carrito
function Set-CartLock {
    $free = -not $installer.Running
    foreach ($line in $ui.CartList.Children) {
        $row = $line.Tag
        $row.Remove.IsEnabled = $free; $row.Edition.IsEnabled = $free; $row.Version.IsEnabled = $free; $row.Check.IsHitTestVisible = $free
    }
    $ui.BtnEmptyCart.IsEnabled = $free -and $cart.Count -gt 0
    $ui.BtnInstallAll.IsEnabled = -not $free -or $cart.Count -gt 0
    $ui.InstallText.Text = if ($free) { 'Instalar seleccionadas' } else { 'Detener' }
}

function Start-Install($Jobs) {
    if (-not $installer.Running) {
        $folder = Join-Path $env:LOCALAPPDATA 'GuiWet\logs'
        New-Item $folder -ItemType Directory -Force | Out-Null
        $installer.Log = Join-Path $folder ('instalacion-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date))
        $installer.Total = 0; $installer.Done = 0; $installer.Stop = $false; $installer.Running = $true
        $installer.Errors.Clear()
        Write-InstallLog "GuiWet - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') - Equipo: $env:COMPUTERNAME - Administrador: $isAdmin"
    }
    foreach ($job in $Jobs) {
        $state = $installState[$job.Id]
        if ($state -and ($state.Busy -or $state.Waiting)) { continue }
        $installer.Queue.Enqueue($job)
        $installer.Total++
        Set-InstallState $job @{ Text = 'En espera'; Color = 'Muted'; Glyph = 0xE823; Waiting = $true; Detail = 'En la cola de instalación.' }
    }
    $ui.BtnLog.Visibility = 'Visible'
    Set-CartLock
    $installTimer.Start()
}

function Start-WingetProcess([string]$Arguments) {
    $info = New-Object Diagnostics.ProcessStartInfo 'winget', $Arguments
    $info.UseShellExecute = $false; $info.CreateNoWindow = $true
    $info.RedirectStandardInput = $true; $info.RedirectStandardOutput = $true; $info.RedirectStandardError = $true
    $info.StandardOutputEncoding = [Text.Encoding]::UTF8; $info.StandardErrorEncoding = [Text.Encoding]::UTF8
    $process = [Diagnostics.Process]::Start($info)
    $process.StandardInput.Close()
    @{ Process = $process; Out = $process.StandardOutput.ReadToEndAsync(); Err = $process.StandardError.ReadToEndAsync() }
}

# Apps que winget rechaza como administrador: se instalan desde una sesión normal (minimizada)
function Start-UserInstall($Job) {
    $base = Join-Path $env:TEMP ('GuiWet-' + [guid]::NewGuid().ToString('N'))
    $Job.User = $true; $Job.Base = $base; $Job.Started = Get-Date
    $lines = '@echo off',
        'if not "%~1"=="run" (start "" /min cmd /c call "%~f0" run & exit /b)',
        '> "%~dpn0.start" echo 1',
        "winget $($Job.Arguments) > `"%~dpn0.out`" 2>&1",
        '> "%~dpn0.code" echo %errorlevel%'
    Set-Content -LiteralPath "$base.cmd" -Value $lines -Encoding ASCII
    Start-Process explorer.exe -ArgumentList "`"$base.cmd`""
}

function Complete-Job([int]$Code, [string]$Output, [string]$Reason) {
    $job = $installer.Job
    $installer.Job = $null
    $installer.Done++
    $result = Get-InstallResult $Code
    $lines = @(Get-CleanOutput $Output)
    if ($Reason) { $result.Detail = $Reason } elseif (-not $result.Ok -and $lines.Count) { $result.Detail += "`n" + $lines[-1] }
    if (-not $result.Ok) { [void]$installer.Errors.Add("$($job.Name) [$($job.Id)]: $($result.Detail -replace "`n", ' - ')") }
    Write-InstallLog ("`r`n[{0:HH:mm:ss}] {1} [{2}] -> {3} (código {4}) {5}" -f (Get-Date), $job.Name, $job.Id, $result.Text, $Code, $Reason)
    Write-InstallLog "winget $($job.Arguments)"
    if ($lines.Count) { Write-InstallLog ($lines -join "`r`n") }
    if ($job.Base) { Remove-Item "$($job.Base).*" -Force -ErrorAction SilentlyContinue }
    Add-AppHistory $job.Id $job.Name $result.Text
    Set-InstallState $job $result
}

function Finish-Install {
    $installTimer.Stop()
    $installer.Running = $false
    $failed = $installer.Errors.Count
    $good = $installer.Done - $failed
    Write-InstallLog "`r`n===== RESUMEN: $good correctas, $failed con error ====="
    foreach ($entry in $installer.Errors) { Write-InstallLog "  - $entry" }
    $installer.Status = "Terminado: $good correctas, $failed con error." + $(if ($failed) { ' Revisa el log.' })
    $ui.Status.Text = $installer.Status
    $ui.InstallProgress.Visibility = 'Collapsed'
    Set-CartLock
    if ($view.Popular -and $view.Category -eq 'Historial') { Show-Apps }
}

# Lo llama un temporizador: la ventana nunca se congela
function Step-Install {
    $job = $installer.Job
    if ($job) {
        $minutes = ((Get-Date) - $job.Started).TotalMinutes
        if ($job.User) {
            $code = "$(Get-Content "$($job.Base).code" -Raw -ErrorAction SilentlyContinue)".Trim()
            if ($code -match '^-?\d+$') { Complete-Job ([int]$code) "$(Get-Content "$($job.Base).out" -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)" }
            elseif ($minutes -gt 1 -and -not (Test-Path "$($job.Base).start")) { Complete-Job -1 '' 'No se pudo abrir una sesión sin permisos de administrador.' }
            elseif ($minutes -gt 45) { Complete-Job -1 '' 'Sin respuesta tras 45 minutos.' }
            return
        }
        if (-not $job.Process.HasExited) {
            if ($minutes -gt 45) { try { $job.Process.Kill() } catch {}; Complete-Job -1 '' 'Sin respuesta tras 45 minutos.' }
            return
        }
        # Un instalador puede dejar la salida abierta: no se espera más de 5 segundos
        if (-not ($job.Out.IsCompleted -and $job.Err.IsCompleted)) {
            if (-not $job.Ended) { $job.Ended = Get-Date }
            if (((Get-Date) - $job.Ended).TotalSeconds -lt 5) { return }
        }
        $output = ''
        foreach ($task in $job.Out, $job.Err) { if ($task.IsCompleted) { $output += $task.Result } }
        $exit = $job.Process.ExitCode
        if ($isAdmin -and $exit -in -1978335107, -1978335146) { Start-UserInstall $job } else { Complete-Job $exit $output }
        return
    }
    if ($installer.Stop) {
        while ($installer.Queue.Count) { Set-InstallState $installer.Queue.Dequeue() @{ Text = 'Cancelada'; Color = 'Muted'; Glyph = 0xE711; Detail = 'No se instaló: detuviste la cola.' } }
    }
    if (-not $installer.Queue.Count) { Finish-Install; return }

    $job = $installer.Queue.Dequeue()
    $job.Arguments = "install --id $($job.Id) --exact --source $(Get-Source $job.Id) --silent --accept-package-agreements --accept-source-agreements --disable-interactivity"
    if ($job.Version) { $job.Arguments += " --version $($job.Version)" }
    $job.Started = Get-Date
    $installer.Job = $job
    Set-InstallState $job @{ Text = 'Instalando'; Color = 'Accent'; Glyph = 0xE896; Busy = $true; Detail = 'Instalando en segundo plano...' }
    $installer.Status = "Instalando $($installer.Done + 1) de $($installer.Total): $($job.Name)..."
    $ui.Status.Text = $installer.Status
    $ui.InstallProgress.Value = 100 * $installer.Done / $installer.Total
    $ui.InstallProgress.Visibility = 'Visible'
    try {
        $run = Start-WingetProcess $job.Arguments
        $job.Process = $run.Process; $job.Out = $run.Out; $job.Err = $run.Err
    } catch { Complete-Job -1 '' "No se pudo iniciar winget: $($_.Exception.Message)" }
}

$installTimer = New-Object Windows.Threading.DispatcherTimer
$installTimer.Interval = [TimeSpan]::FromMilliseconds(500)
$installTimer.Add_Tick({
    try { Step-Install }
    catch {
        Write-InstallLog "Error interno: $($_.Exception.Message)"
        if ($installer.Job) { Complete-Job -1 '' "Error interno: $($_.Exception.Message)" }
    }
})

# Check verde en las tarjetas cuya app ya está en el carrito
function Update-CardMark($Row) {
    $added = $cart.Contains([string]$Row.Edition.SelectedItem.Tag)
    if ($added) {
        $label = New-Label 0xE73E 'Agregado' 'Ok'
        $label.Children[1].SetResourceReference([Windows.Controls.TextBlock]::ForegroundProperty, 'Ok')
    } else { $label = New-Label 0xE710 'Carrito' }
    $Row.Add.Content = $label
    $Row.Add.ToolTip = if ($added) { 'En el carrito. Clic para quitarla.' } else { 'Agregar al carrito' }
    $Row.Add.SetResourceReference([Windows.Controls.Control]::BorderBrushProperty, $(if ($added) { 'Ok' } else { 'Edge' }))
}

function Update-CardMarks {
    foreach ($card in $ui.List.Children) { if ($card.Tag) { Update-CardMark $card.Tag } }
}

function Add-Row($Family) {
    $list = $view.Mode -eq 'List'
    $inline = $list -or $view.Popular
    $id = $Family.Items[0].Id
    $known = $popular | Where-Object { $_[1] -eq $id }
    $card = New-Object Windows.Controls.Border
    $card.CornerRadius = 8; $card.BorderThickness = 1; $card.Margin = '0,0,15,14'
    $card.Padding = if ($list) { '16,8' } elseif ($view.Popular) { '16,0' } else { '16,14' }
    $card.MinHeight = if ($list) { 52 } else { 88 }
    $card.SetResourceReference([Windows.Controls.Border]::BackgroundProperty, 'Panel')
    $card.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'Line')
    $body = New-Object Windows.Controls.DockPanel

    $actions = New-Object Windows.Controls.WrapPanel
    $actions.HorizontalAlignment = 'Right'; $actions.VerticalAlignment = 'Center'
    $pickers = New-Object Windows.Controls.StackPanel; $pickers.Orientation = 'Horizontal'
    $buttons = New-Object Windows.Controls.StackPanel; $buttons.Orientation = 'Horizontal'
    [void]$actions.Children.Add($pickers); [void]$actions.Children.Add($buttons)
    [Windows.Controls.DockPanel]::SetDock($actions, $(if ($inline) { 'Right' } else { 'Bottom' }))
    if (-not $inline) { $pickers.Margin = '0,10,0,0'; $buttons.Margin = '0,10,0,0' }
    [void]$body.Children.Add($actions)

    $icon = New-AppIcon $id $Family.Name $(if ($list) { 28 } else { 48 })
    $icon.Margin = '0,0,13,0'
    [Windows.Controls.DockPanel]::SetDock($icon, 'Left')
    [void]$body.Children.Add($icon)

    $info = New-Object Windows.Controls.StackPanel
    $info.VerticalAlignment = 'Center'
    $name = New-Text $Family.Name 14.5
    $name.FontWeight = 'SemiBold'; $name.ToolTip = $id
    [void]$info.Children.Add($name)
    if (-not $list -or $Family.Note) {
        $maker = if ($Family.Note) { $Family.Note } elseif ($known) { $known[4] } elseif ((Get-Source $id) -eq 'msstore') { "Microsoft Store: $id" } else { ($id -split '\.')[0] }
        [void]$info.Children.Add((New-Text $maker 12.5 'Muted'))
    }
    [void]$body.Children.Add($info)

    $edition = New-Object Windows.Controls.ComboBox
    $edition.Width = 110; $edition.Margin = '0,0,8,0'
    foreach ($item in $Family.Items) {
        $option = New-Object Windows.Controls.ComboBoxItem
        $option.Content = $item.Edition; $option.Tag = $item.Id; $option.ToolTip = $item.Id
        [void]$edition.Items.Add($option)
    }
    $edition.SelectedIndex = 0
    $version = New-Object Windows.Controls.ComboBox
    $version.Width = 96; $version.Margin = '0,0,8,0'
    [void]$version.Items.Add('Última')
    $version.SelectedIndex = 0
    $install = New-Object Windows.Controls.Button
    $install.Content = 'Instalar'; $install.Margin = '0,0,8,0'
    $add = New-Object Windows.Controls.Button
    $add.MinWidth = 108
    $add.Style = $window.FindResource('SoftBtn')

    $row = @{ Edition = $edition; Version = $version; Name = $Family.Name; Add = $add }
    $card.Tag = $row
    $edition.Tag = $row; $version.Tag = $row; $install.Tag = $row; $add.Tag = $row

    $edition.Add_SelectionChanged({
        $versions = $this.Tag.Version
        $versions.Items.Clear()
        [void]$versions.Items.Add('Última')
        $versions.SelectedIndex = 0
        $versions.Uid = ''
        Update-CardMark $this.Tag
    })
    $version.Add_DropDownOpened($loadVersions)
    $install.Add_Click({
        $choice = Get-Choice $this.Tag
        Start-Install @(@{ Id = $choice.Id; Version = $choice.Version; Name = $this.Tag.Name; Button = $this })
    })
    $add.Add_Click({
        $choice = Get-Choice $this.Tag
        if ($cart.Contains($choice.Id)) {
            if ($installer.Running) { $ui.Status.Text = 'Espera a que terminen las instalaciones.'; return }
            $cart.Remove($choice.Id)
            Update-Cart
            $ui.Status.Text = "$($this.Tag.Name) se quitó del carrito."
            return
        }
        $cart[$choice.Id] = $choice.Version
        $appNames[$choice.Id] = $this.Tag.Name
        Update-Cart
        $ui.Status.Text = "$($this.Tag.Name) agregado al carrito."
    })

    if ($view.Popular) { $edition.Visibility = 'Collapsed'; $install.Visibility = 'Collapsed' }
    if ($view.Popular -or (Get-Source $id) -eq 'msstore') { $version.Visibility = 'Collapsed' }
    foreach ($control in $edition, $version) { [void]$pickers.Children.Add($control) }
    foreach ($control in $install, $add) { [void]$buttons.Children.Add($control) }
    Update-CardMark $row
    $card.Child = $body
    [void]$ui.List.Children.Add($card)
}

function Set-Columns {
    $columns = if ($view.Mode -eq 'List') { 1 } else { [Math]::Max(1, [int][Math]::Floor($ui.List.ActualWidth / 360)) }
    if ($ui.List.Columns -ne $columns) { $ui.List.Columns = $columns }
}
$ui.List.Add_SizeChanged({ Set-Columns })

function Show-Apps {
    $ui.List.Children.Clear()
    Set-Columns
    $ui.Chips.Visibility = if ($view.Popular) { 'Visible' } else { 'Collapsed' }
    $ui.ViewButtons.Visibility = if ($view.Popular) { 'Collapsed' } else { 'Visible' }
    $past = $view.Popular -and $view.Category -eq 'Historial'
    $ui.HistoryBar.Visibility = if ($past) { 'Visible' } else { 'Collapsed' }
    $ui.BtnClearHistory.Visibility = $ui.HistoryBar.Visibility
    $ui.Heading.Text = if ($past) { 'Historial' } elseif ($view.Popular) { 'Aplicaciones populares' } else { 'Resultados' }
    if ($past) {
        Show-History
    } elseif ($view.Popular) {
        foreach ($app in $popular) {
            if ($view.Category -ne 'Todas' -and $app[2] -ne $view.Category) { continue }
            Add-Row ([pscustomobject]@{ Name = $app[0]; Items = @([pscustomobject]@{ Edition = 'Estándar'; Id = $app[1] }) })
        }
    } else {
        foreach ($family in $view.Items) { Add-Row $family }
    }
}

foreach ($category in 'Todas', 'Navegadores', 'Herramientas', 'Ofimática', 'Seguridad', 'Historial') {
    $chip = New-Object Windows.Controls.Button
    $chip.Content = $category; $chip.Margin = '0,0,9,0'
    $chip.Add_Click({
        $view.Category = [string]$this.Content
        foreach ($other in $ui.Chips.Children) { $other.Style = if ($other -eq $this) { $window.FindResource('ChipOn') } else { $window.FindResource('Chip') } }
        Show-Apps
    })
    $ui.Chips.Children.Add($chip) | Out-Null
}
foreach ($chip in $ui.Chips.Children) { $chip.Style = $window.FindResource('Chip') }
$ui.Chips.Children[0].Style = $window.FindResource('ChipOn')
$ui.ViewGrid.Add_Click({ $view.Mode = 'Grid'; Show-Apps })
$ui.ViewList.Add_Click({ $view.Mode = 'List'; Show-Apps })

# ---------- Exportar ----------
function Get-Key([string]$Name) {
    $clean = $Name -replace '\(.*?\)' -replace '\s-\s[a-z]{2}-[A-Z]{2}$' -replace '\bv?\d+(\.\d+)+\b' -replace '\b(x64|x86|64-bit|32-bit|versi[oó]n)\b'
    [pscustomobject]@{ Text = ($clean -replace '["\s]+', ' ').Trim(); Key = ($clean -replace '[^\p{L}\p{Nd}]').ToLower() }
}

function Get-InstalledNames {
    $noise = 'Visual C\+\+|Redistributable|Runtime|Driver|Controlador|SDK|Update|Actualiza|Speech|Voice|Maintenance|Genuine|Service'
    $registry = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and -not $_.SystemComponent -and -not $_.ParentKeyName }
    $names = @($registry | ForEach-Object { $_.DisplayName })
    $keys = @($names | ForEach-Object { (Get-Key $_).Key })
    $places = @($registry | ForEach-Object { "$($_.InstallLocation)$($_.DisplayIcon)" }) -join '|'
    # Carpetas con programas que no figuran en el registro (portables)
    foreach ($root in $env:ProgramFiles, ${env:ProgramFiles(x86)}, "$env:LOCALAPPDATA\Programs") {
        if (-not $root) { continue }
        foreach ($folder in Get-ChildItem $root -Directory -ErrorAction SilentlyContinue) {
            if ($folder.Name -match '^(Common|Windows|Microsoft|ModifiableWindowsApps|Internet Explorer|Reference|MSBuild|dotnet|Uninstall|Package)') { continue }
            if ($places.IndexOf("$($folder.FullName)\", [StringComparison]::OrdinalIgnoreCase) -ge 0) { continue }
            $key = (Get-Key $folder.Name).Key
            if (-not $key -or @($keys | Where-Object { $_.Contains($key) }).Count) { continue }
            if (Get-ChildItem $folder.FullName -Filter *.exe -ErrorAction SilentlyContinue | Select-Object -First 1) { $names += $folder.Name }
        }
    }
    $names | Where-Object { $_ -notmatch $noise } | Sort-Object -Unique
}

function Update-ScanFilter {
    $text = $ui.TxtFilter.Text.Trim()
    $winget = 0
    foreach ($line in $ui.ScanList.Children) {
        $app = $line.Tag
        if ($app.Id) { $winget++ }
        $show = $view.Scan -eq 'All' -or ($view.Scan -eq 'Winget' -and $app.Id) -or ($view.Scan -eq 'Manual' -and -not $app.Id)
        if ($show -and $text) { $show = "$($app.Name) $($app.Id)".IndexOf($text, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
        $line.Visibility = if ($show) { 'Visible' } else { 'Collapsed' }
    }
    $total = $ui.ScanList.Children.Count
    $ui.ChipAll.Content = "Todas ($total)"
    $ui.ChipWinget.Content = "Instalables Winget ($winget)"
    $ui.ChipManual.Content = "Manuales ($($total - $winget))"
    $ui.ScanEmpty.Visibility = if ($total) { 'Collapsed' } else { 'Visible' }
}

function Set-Progress([int]$Value, [string]$Text) {
    $ui.Progress.Value = $Value
    $ui.Status.Text = $Text
    $view.ExportStatus = $Text
    Update-ScanFilter
    $window.Dispatcher.Invoke([action]{}, [Windows.Threading.DispatcherPriority]::Background)
}

function Add-ScanItem([string]$Name, [string]$Id) {
    $line = New-Line 37
    $body = New-Object Windows.Controls.DockPanel
    $badge = New-Object Windows.Controls.Border
    $badge.CornerRadius = 4; $badge.BorderThickness = 1; $badge.Padding = '8,1'; $badge.Margin = '10,0,0,0'; $badge.VerticalAlignment = 'Center'
    $badge.SetResourceReference([Windows.Controls.Border]::BorderBrushProperty, 'Line')
    if ($Id) {
        $code = New-Text $Id 12.5
        $code.FontFamily = 'Consolas'
        $appNames[$Id] = (Get-Key $Name).Text
    } else {
        $code = New-Text 'Manual' 12.5 'Muted'
        $badge.ToolTip = 'Instalación manual: no está en winget'
    }
    $badge.Child = $code
    [Windows.Controls.DockPanel]::SetDock($badge, 'Right')
    [void]$body.Children.Add($badge)

    $content = New-Object Windows.Controls.StackPanel; $content.Orientation = 'Horizontal'
    [void]$content.Children.Add((New-AppIcon $Id $Name 20))
    $label = New-Text $Name
    $label.Margin = '10,0,0,0'; $label.MaxWidth = 380
    [void]$content.Children.Add($label)
    $check = New-Object Windows.Controls.CheckBox
    $check.Content = $content
    $check.IsChecked = [bool]$Id
    $check.IsEnabled = [bool]$Id
    [void]$body.Children.Add($check)

    $line.Child = $body
    $line.Tag = @{ Check = $check; Id = $Id; Name = $Name }
    [void]$ui.ScanList.Children.Add($line)
}

function Get-Selected { @($ui.ScanList.Children | Where-Object { $_.Tag.Check.IsChecked } | ForEach-Object { [string]$_.Tag.Id }) }

$ui.BtnScan.Add_Click({
    $this.IsEnabled = $false
    $ui.ExportActions.IsEnabled = $false
    $ui.ScanList.Children.Clear()
    $ui.Progress.Visibility = 'Visible'
    try {
        Set-Progress 5 'Leyendo lo que winget reconoce...'
        $matched = @(Get-WingetTable 'list --source winget' | Where-Object { $_.Id -like '*.*' })
        Set-Progress 20 'Escaneando registro y carpetas de programas...'
        $names = @(Get-InstalledNames)
        $done = @{}
        $seen = @{}
        foreach ($app in $matched) {
            $done[(Get-Key $app.Name).Key] = $true
            if (-not $seen[$app.Id]) { $seen[$app.Id] = $true; Add-ScanItem $app.Name $app.Id }
        }
        $manual = @()
        $i = 0
        foreach ($name in $names) {
            if (-not $window.IsVisible) { return }
            $i++
            $query = Get-Key $name
            if (-not $query.Key -or $done[$query.Key]) { continue }
            $done[$query.Key] = $true
            Set-Progress (25 + 75 * $i / $names.Count) "Analizando $i de $($names.Count): $($query.Text)"
            $hit = Get-WingetTable "search --name `"$($query.Text)`" --source winget" |
                Where-Object { (Get-Key $_.Name).Key -eq $query.Key } |
                Sort-Object { $_.Id.Length } | Select-Object -First 1
            if (-not $hit) { $manual += $name }
            elseif (-not $seen[$hit.Id]) { $seen[$hit.Id] = $true; Add-ScanItem $hit.Name $hit.Id }
        }
        $found = $ui.ScanList.Children.Count
        foreach ($name in $manual) { Add-ScanItem $name '' }
        Set-Progress 100 "Listo: $found apps instalables con winget y $($manual.Count) manuales."
        $ui.ExportActions.IsEnabled = $found -gt 0
    } catch {
        $ui.Status.Text = "No se pudo completar el escaneo: $($_.Exception.Message)"
    } finally {
        $this.IsEnabled = $true
        $ui.Progress.Visibility = 'Collapsed'
    }
})

$ui.BtnAll.Add_Click({ foreach ($line in $ui.ScanList.Children) { if ($line.Visibility -eq 'Visible') { $line.Tag.Check.IsChecked = $line.Tag.Check.IsEnabled } } })
$ui.BtnNone.Add_Click({ foreach ($line in $ui.ScanList.Children) { if ($line.Visibility -eq 'Visible') { $line.Tag.Check.IsChecked = $false } } })
$ui.BtnInstallScan.Add_Click({
    $ids = @(Get-Selected)
    if (-not $ids) { $ui.Status.Text = 'Marca al menos una app.'; return }
    foreach ($id in $ids) { if (-not $cart.Contains($id)) { $cart[$id] = $null } }
    Update-Cart
    Show-Page 'Cart'
    $ui.Status.Text = "$($ids.Count) apps en el carrito. Elige edición y versión."
})
function Save-AppList($Ids) {
    $ids = @($Ids)
    if (-not $ids) { $ui.Status.Text = 'Marca al menos una app.'; return }
    $dialog = New-Object Microsoft.Win32.SaveFileDialog
    $dialog.FileName = "GuiWet-$env:COMPUTERNAME.json"
    $dialog.Filter = 'Lista de apps (*.json)|*.json'
    if (-not $dialog.ShowDialog()) { return }
    # Formato compatible con "winget import": una sección por fuente
    $details = @{
        winget  = @{ Name = 'winget'; Identifier = 'Microsoft.Winget.Source_8wekyb3d8bbwe'; Argument = 'https://cdn.winget.microsoft.com/cache'; Type = 'Microsoft.PreIndexed.Package' }
        msstore = @{ Name = 'msstore'; Identifier = 'StoreEdgeFD'; Argument = 'https://storeedgefd.dsx.mp.microsoft.com/v9.0'; Type = 'Microsoft.Rest' }
    }
    $sources = @($ids | Group-Object { Get-Source $_ } | ForEach-Object {
        @{
            SourceDetails = $details[$_.Name]
            Packages = @($_.Group | ForEach-Object {
                $package = @{ PackageIdentifier = $_ }
                if ($cart[$_]) { $package.Version = $cart[$_] }
                $package
            })
        }
    })
    @{ '$schema' = 'https://aka.ms/winget-packages.schema.2.0.json'; CreationDate = (Get-Date -Format o); Sources = $sources } |
        ConvertTo-Json -Depth 6 | Set-Content $dialog.FileName -Encoding ASCII
    $ui.Status.Text = "$($ids.Count) apps exportadas."
}

$ui.BtnSave.Add_Click({ Save-AppList (Get-Selected) })
$ui.BtnSaveCart.Add_Click({
    Save-AppList @($ui.CartList.Children | Where-Object { $_.Tag.Check.IsChecked } | ForEach-Object { [string]$_.Tag.Check.Tag })
})

# ---------- Importar ----------
$ui.NavImport.Add_Click({
    $dialog = New-Object Microsoft.Win32.OpenFileDialog
    $dialog.Filter = 'Lista de apps (*.json)|*.json'
    if (-not $dialog.ShowDialog()) { return }
    try {
        $data = Get-Content $dialog.FileName -Raw -ErrorAction Stop | ConvertFrom-Json
        $count = 0
        foreach ($package in $data.Sources.Packages) {
            $id = [string]$package.PackageIdentifier
            # Solo ID y versiones válidos: van dentro de un comando
            if ($id -notmatch '^[\w.+-]+$') { continue }
            $version = [string]$package.Version
            $cart[$id] = if ($version -match '^[\w.+-]+$') { $version } else { $null }
            $count++
        }
        if (-not $count) { $ui.Status.Text = 'El archivo no contiene apps.'; return }
        Update-Cart
        Show-Page 'Cart'
        $ui.Status.Text = "$count apps importadas al carrito."
    } catch {
        $ui.Status.Text = 'No se pudo leer el archivo. Elige un JSON exportado por GuiWet o winget.'
    }
})

$ui.NavExport.Add_Click({ Show-Page 'Export' })

$ui.BtnClear.Add_Click({
    $ui.TxtSearch.Clear()
    $view.Popular = $true
    Show-Apps
    $ui.Status.Text = 'Escribe el nombre de una app y pulsa Enter.'
    $ui.TxtSearch.Focus() | Out-Null
})

$ui.BtnSearch.Add_Click({
    $text = $ui.TxtSearch.Text.Trim()
    if (-not $text) { $view.Popular = $true; Show-Apps; return }
    Add-SearchHistory $text
    $ui.List.Children.Clear()
    $ui.Status.Text = "Buscando $text..."
    # Se ocultan los paquetes de idioma; el resto se agrupa por editor y producto
    $apps = @(Search-App $text | Where-Object { ($_.Id -split '\.')[-1] -cnotmatch '^[a-z]{2,3}(-[A-Za-z]{2,8})*$' })
    $families = @($apps | Group-Object { ($_.Id -split '\.')[0..1] -join '.' })
    $view.Items = @(foreach ($group in $families) {
        $items = @($group.Group | Sort-Object { $_.Id.Length } | ForEach-Object {
            $extra = @($_.Id -split '\.' | Select-Object -Skip 2) -join ' '
            if (-not $extra) { $extra = 'Estándar' }
            [pscustomobject]@{ Edition = $extra; Id = $_.Id; Name = $_.Name }
        })
        [pscustomobject]@{ Name = $items[0].Name; Items = $items }
    })
    $view.Popular = $false
    Show-Apps
    $ui.Status.Text = if ($families.Count) { "$($families.Count) resultados." } else { "Sin resultados para $text. Prueba con otro nombre." }
})

function Set-TitleBar([bool]$Dark) {
    $hwnd = (New-Object Windows.Interop.WindowInteropHelper $window).Handle
    if ($hwnd -eq [IntPtr]::Zero) { return }
    # 1|2 = no dibujar texto ni icono arriba (se conservan en la barra de tareas)
    $hidden = New-Object GW.Caption+Options
    $hidden.Flags = 3; $hidden.Mask = 3
    [void][GW.Caption]::SetWindowThemeAttribute($hwnd, 1, [ref]$hidden, 8)
    $mode = [int]$Dark
    [void][GW.Dwm]::DwmSetWindowAttribute($hwnd, 20, [ref]$mode, 4)
    # Colores en formato 0x00BBGGRR: borde (34), barra (35) y texto (36)
    $back = if ($Dark) { 0x00242020 } else { 0x00F9F3EF }
    $ink = if ($Dark) { 0x00F3F3F3 } else { 0x001A1A1A }
    [void][GW.Dwm]::DwmSetWindowAttribute($hwnd, 34, [ref]$back, 4)
    [void][GW.Dwm]::DwmSetWindowAttribute($hwnd, 35, [ref]$back, 4)
    [void][GW.Dwm]::DwmSetWindowAttribute($hwnd, 36, [ref]$ink, 4)
}

$window.Add_SourceInitialized({ Set-TitleBar ([bool]$ui.BtnTheme.Tag) })

function Set-Theme([bool]$Dark) {
    $colors = if ($Dark) {
        @{ Bg='#202024'; Content='#4C3A3A40'; Panel='#14FFFFFF'; Popup='#2C2C32'; Soft='#18FFFFFF'; Line='#3C3C44'; Edge='#4A4A53'; Strong='#8E8E98'; Text='#F3F3F3'; Muted='#B4B4BC'; Accent='#F57C00'; OnAccent='#1B1B1F'; Danger='#FF6B6B'; Ok='#6CCB5F'; Warn='#FCD116' }
    } else {
        @{ Bg='#EFF3F9'; Content='#80FFFFFF'; Panel='#B3FFFFFF'; Popup='#FFFFFF'; Soft='#0C000000'; Line='#E3E5EA'; Edge='#D8DBE0'; Strong='#8A8F98'; Text='#1A1A1A'; Muted='#5F6368'; Accent='#0067C0'; OnAccent='#FFFFFF'; Danger='#D13438'; Ok='#0F7B0F'; Warn='#9D5D00' }
    }
    $convert = [Windows.Media.BrushConverter]::new()
    foreach ($key in $colors.Keys) { $window.Resources[$key] = $convert.ConvertFromString($colors[$key]) }
    Set-TitleBar $Dark
    $ui.BtnTheme.Content = [string][char]$(if ($Dark) { 0xE706 } else { 0xE708 })
    $ui.BtnTheme.ToolTip = if ($Dark) { 'Cambiar a tema claro' } else { 'Cambiar a tema oscuro' }
    $ui.BtnTheme.Tag = $Dark
}

function Show-Page([string]$Page) {
    foreach ($name in 'One', 'Export', 'Cart') {
        $ui["Page$name"].Visibility = if ($name -eq $Page) { 'Visible' } else { 'Collapsed' }
        $ui["Nav$name"].Uid = if ($name -eq $Page) { 'on' } else { '' }
    }
    if ($Page -eq 'One') { $ui.Diamond.SetResourceReference([Windows.Shapes.Shape]::FillProperty, 'Accent') } else { $ui.Diamond.Fill = $null }
    $ui.CartActions.Visibility = if ($Page -eq 'Cart') { 'Visible' } else { 'Collapsed' }
    $ui.BtnSearch.IsDefault = $Page -eq 'One'
    $ui.Status.Text = switch ($Page) {
        'One'    { 'Escribe el nombre de una app y pulsa Enter.' }
        'Export' { $view.ExportStatus }
        'Cart'   { if ($installer.Running) { $installer.Status } else { "$($cart.Count) apps en el carrito. Elige edición y versión." } }
    }
}

function New-Option([string]$Id) {
    $option = New-Object Windows.Controls.ComboBoxItem
    $extra = @($Id -split '\.' | Select-Object -Skip 2) -join ' '
    $option.Content = if ($extra) { $extra } else { 'Estándar' }
    $option.Tag = $Id
    $option.ToolTip = $Id
    $option
}

function Update-CartFilter {
    $text = $ui.TxtCartFilter.Text.Trim()
    foreach ($line in $ui.CartList.Children) {
        $haystack = "$($line.Tag.Title) $($line.Tag.Check.Tag)"
        $line.Visibility = if ($haystack.IndexOf($text, [StringComparison]::OrdinalIgnoreCase) -ge 0) { 'Visible' } else { 'Collapsed' }
    }
}

function Update-CartCount {
    $count = $cart.Count
    $ui.CartLabel.Text = "Carrito ($count)"
    Update-CardMarks
    foreach ($name in 'BtnInstallAll', 'BtnSaveCart', 'BtnEmptyCart') { $ui[$name].IsEnabled = $count -gt 0 }
    $ui.CartEmpty.Visibility = if ($count) { 'Collapsed' } else { 'Visible' }
    if ($ui.PageCart.Visibility -eq 'Visible' -and -not $installer.Running) { $ui.Status.Text = "$count apps en el carrito. Elige edición y versión." }
}

function Update-Cart {
    $off = @($ui.CartList.Children | Where-Object { -not $_.Tag.Check.IsChecked } | ForEach-Object { [string]$_.Tag.Check.Tag })
    $ui.CartList.Children.Clear()
    foreach ($id in @($cart.Keys)) {
        $title = Get-AppName $id
        $line = New-Line 47
        $body = New-Object Windows.Controls.DockPanel
        $remove = New-Object Windows.Controls.Button
        $remove.Content = New-Label 0xE74D 'Quitar' 'Danger'
        $remove.Style = $window.FindResource('SoftBtn')
        $remove.Padding = '12,0'
        $version = New-Object Windows.Controls.ComboBox
        $version.Width = 96; $version.Margin = '0,0,9,0'
        $edition = New-Object Windows.Controls.ComboBox
        $edition.Width = 132; $edition.Margin = '0,0,9,0'

        $content = New-Object Windows.Controls.DockPanel
        $appIcon = New-AppIcon $id $title 22
        [Windows.Controls.DockPanel]::SetDock($appIcon, 'Left')
        [void]$content.Children.Add($appIcon)
        $nameText = New-Text $title
        $nameText.Margin = '10,0,8,0'; $nameText.ToolTip = $title
        [void]$content.Children.Add($nameText)
        $idText = New-Text $id 12.5 'Muted'
        $idText.Margin = '8,0,16,0'; $idText.ToolTip = $id
        $check = New-Object Windows.Controls.CheckBox
        $check.Content = $content; $check.Tag = $id; $check.IsChecked = $off -notcontains $id

        [void]$edition.Items.Add((New-Option $id))
        $edition.SelectedIndex = 0
        [void]$version.Items.Add('Última')
        if ($cart[$id]) { [void]$version.Items.Add($cart[$id]) }
        $version.SelectedIndex = $version.Items.Count - 1
        if ((Get-Source $id) -eq 'msstore') { $edition.Visibility = 'Hidden'; $version.Visibility = 'Hidden' }

        $row = @{ Edition = $edition; Version = $version; Check = $check; Line = $line; IdText = $idText; Title = $title; Remove = $remove }
        $line.Tag = $row; $remove.Tag = $row; $edition.Tag = $row; $version.Tag = $row

        $remove.Add_Click({
            $cart.Remove([string]$this.Tag.Check.Tag)
            $ui.CartList.Children.Remove($this.Tag.Line)
            Update-CartCount
        })
        $version.Add_DropDownOpened($loadVersions)
        $version.Add_SelectionChanged({
            $value = [string]$this.SelectedItem
            if (-not $value) { return }
            $cart[[string]$this.Tag.Check.Tag] = if ($value -eq 'Última') { $null } else { $value }
        })
        # Las ediciones se consultan al abrir el menú
        $edition.Add_DropDownOpened({
            if ($this.Uid -eq 'loaded') { return }
            $current = [string]$this.Tag.Check.Tag
            $base = @($current -split '\.')[0..1] -join '.'
            $ui.Status.Text = "Consultando ediciones de $base..."
            $found = @(Get-WingetTable "search --id $base --source winget")
            $this.Uid = 'loaded'
            foreach ($app in $found) {
                if ($app.Id -eq $current -or ($app.Id -ne $base -and $app.Id -notlike "$base.*")) { continue }
                if (($app.Id -split '\.')[-1] -cmatch '^[a-z]{2,3}(-[A-Za-z]{2,8})*$') { continue }
                [void]$this.Items.Add((New-Option $app.Id))
            }
            $ui.Status.Text = "$($this.Items.Count) ediciones disponibles."
            $this.IsDropDownOpen = $true
        })
        $edition.Add_SelectionChanged({
            $old = [string]$this.Tag.Check.Tag
            $new = [string]$this.SelectedItem.Tag
            if (-not $new -or $new -eq $old) { return }
            $repeated = $cart.Contains($new)
            $cart.Remove($old)
            $cart[$new] = $null
            if ($repeated) { Update-Cart; return }
            $this.Tag.Check.Tag = $new
            $this.Tag.IdText.Text = $new
            $this.Tag.IdText.ToolTip = $new
            Update-CardMarks
            $this.Tag.Version.Items.Clear()
            [void]$this.Tag.Version.Items.Add('Última')
            $this.Tag.Version.SelectedIndex = 0
            $this.Tag.Version.Uid = ''
        })

        foreach ($control in $remove, $version, $edition) {
            [Windows.Controls.DockPanel]::SetDock($control, 'Right')
            [void]$body.Children.Add($control)
        }
        # Dos columnas: nombre e ID (la del ID mide como máximo 280)
        $columns = New-Object Windows.Controls.Grid
        $nameColumn = New-Object Windows.Controls.ColumnDefinition
        $idColumn = New-Object Windows.Controls.ColumnDefinition
        $idColumn.MaxWidth = 280
        [void]$columns.ColumnDefinitions.Add($nameColumn)
        [void]$columns.ColumnDefinitions.Add($idColumn)
        [Windows.Controls.Grid]::SetColumn($idText, 1)
        $stateColumn = New-Object Windows.Controls.ColumnDefinition
        $stateColumn.Width = New-Object Windows.GridLength 112
        [void]$columns.ColumnDefinitions.Add($stateColumn)
        $status = New-Object Windows.Controls.ContentControl
        $status.VerticalAlignment = 'Center'; $status.Focusable = $false; $status.Cursor = 'Hand'
        $status.Add_MouseLeftButtonUp({ Open-InstallLog })
        [Windows.Controls.Grid]::SetColumn($status, 2)
        $row.State = $status
        Show-RowState $row
        [void]$columns.Children.Add($check)
        [void]$columns.Children.Add($idText)
        [void]$columns.Children.Add($status)
        [void]$body.Children.Add($columns)
        $line.Child = $body
        [void]$ui.CartList.Children.Add($line)
    }
    Update-CartCount
    Update-CartFilter
    Set-CartLock
}

$ui.NavOne.Add_Click({ Show-Page 'One' })
$ui.NavCart.Add_Click({ Show-Page 'Cart' })
$ui.BtnTheme.Add_Click({ Set-Theme (-not $this.Tag) })
$ui.BtnInstallAll.Add_Click({
    if ($installer.Running) { $installer.Stop = $true; $ui.Status.Text = 'Se detendrá al terminar la app actual...'; return }
    $jobs = @(foreach ($line in $ui.CartList.Children) {
        $check = $line.Tag.Check
        if (-not $check.IsChecked) { continue }
        $id = [string]$check.Tag
        @{ Id = $id; Version = $cart[$id]; Name = $line.Tag.Title }
    })
    if (-not $jobs) { $ui.Status.Text = 'Marca al menos una app.'; return }
    Start-Install $jobs
})

# ---------- Filtros y detalles de la interfaz ----------
foreach ($chip in $ui.ChipAll, $ui.ChipWinget, $ui.ChipManual) {
    $chip.Add_Click({
        $view.Scan = [string]$this.Tag
        foreach ($other in $ui.ChipAll, $ui.ChipWinget, $ui.ChipManual) {
            $other.Style = $window.FindResource($(if ($other -eq $this) { 'ChipGray' } else { 'Chip' }))
        }
        Update-ScanFilter
    })
}
$ui.TxtFilter.Add_TextChanged({ Update-ScanFilter })
$ui.TxtCartFilter.Add_TextChanged({ Update-CartFilter })
$ui.BtnClearHistory.Add_Click({
    if ([Windows.MessageBox]::Show('¿Borrar el historial de búsquedas e instalaciones?', 'GuiWet', 'YesNo') -ne 'Yes') { return }
    $history.Searches = @(); $history.Apps = @()
    Save-History
    Show-Apps
})
$ui.BtnLog.Add_Click({ Open-InstallLog })
$window.Add_Closing({
    if (-not $installer.Running) { return }
    $answer = [Windows.MessageBox]::Show('Hay instalaciones en curso. Si cierras, las apps pendientes no se instalarán. ¿Cerrar GuiWet?', 'GuiWet', 'YesNo')
    if ($answer -ne 'Yes') { $_.Cancel = $true; return }
    $installTimer.Stop()
    Write-InstallLog 'GuiWet se cerró con instalaciones pendientes.'
})
$ui.BtnEmptyCart.Add_Click({
    if ([Windows.MessageBox]::Show('¿Quitar todas las apps del carrito?', 'GuiWet', 'YesNo') -ne 'Yes') { return }
    $cart.Clear()
    Update-Cart
})
# Mientras winget responde no se aceptan teclas (el ratón ya queda bloqueado)
$window.Add_PreviewKeyDown({ if (-not $ui.Root.IsHitTestVisible) { $_.Handled = $true } })

# Logo de GuiWet (PNG incrustado): menú lateral, barra de título y barra de tareas
$logoBytes = [Convert]::FromBase64String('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')
$stream = New-Object IO.MemoryStream (,$logoBytes)
$logo = New-Object Windows.Media.Imaging.BitmapImage
$logo.BeginInit(); $logo.CacheOption = 'OnLoad'; $logo.StreamSource = $stream; $logo.EndInit()
$stream.Dispose()
$window.Icon = $logo
$ui.LogoImage.Source = $logo

# Identidad propia para que la barra de tareas no muestre el icono de PowerShell
if (-not ('GW.Shell' -as [type])) {
    Add-Type -Namespace GW -Name Shell -MemberDefinition '[DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SetCurrentProcessExplicitAppUserModelID(string appId);'
}
[void][GW.Shell]::SetCurrentProcessExplicitAppUserModelID('GuiWet.App')

Set-Theme $false
Show-Page 'One'
Show-Apps
Update-Cart
foreach ($button in $ui.BtnSettings) {
    $button.Add_Click({ $ui.Status.Text = "$($this.Tag): todavía no está disponible." })
}

$ui.TxtSearch.Focus() | Out-Null
$window.ShowDialog() | Out-Null
}