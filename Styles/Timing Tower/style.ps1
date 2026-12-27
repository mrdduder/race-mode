# Race Mode style "Timing Tower": television timing graphics, with a position tower beside three stacked cards.
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Timing Tower 4.8.3' # ends the names of this style's desktop icons
$PinLogHeight = 0               # the log takes what the pin steps leave
$LitWidth = 0                   # how much wider the last used card is; 0 = cards do not change width
$LightLit = ' Lit'              # picture for the lit card in light mode
$DarkLit = ' Lit'               # picture for the lit card in dark mode

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <DrawingBrush x:Key="Back" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute"><DrawingBrush.Drawing><DrawingGroup><GeometryDrawing Brush="#FF0B0D0A" Geometry="M0,0H6V6H0Z"/><GeometryDrawing Brush="#08FFFFFF" Geometry="M0,6L6,0V1.4L1.4,6Z M0,0H1.4L0,1.4Z"/></DrawingGroup></DrawingBrush.Drawing></DrawingBrush>
  <SolidColorBrush x:Key="Edge" Color="#FF343C2A"/>
  <SolidColorBrush x:Key="Panel" Color="#FF14180F"/>
  <SolidColorBrush x:Key="Field" Color="#FF222818"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="Line" Color="#FF2C3323"/>
  <SolidColorBrush x:Key="Text" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="Soft" Color="#FF9AA08F"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="Lime" Color="#FFC4E86A"/>
  <LinearGradientBrush x:Key="Fill" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="Track" Color="#FF3A412F"/>
  <SolidColorBrush x:Key="Knob" Color="#FF9AA08F"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF4A5238"/>
  <SolidColorBrush x:Key="Pick" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="LogText" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF9AA08F"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF3A1717" Offset="0"/><GradientStop Color="#FF1C1010" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="CloseInk" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="Head" Color="#FFF4F7EF"/>
  <LinearGradientBrush x:Key="CardBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF222818" Offset="0"/><GradientStop Color="#FF14180F" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="CardEdge" Color="#FF2C3323"/>
  <LinearGradientBrush x:Key="LitBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FFB4CC74" Offset="0.52"/><GradientStop Color="#FFF4F7EF" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="LitEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="LitText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="LitSim" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFE03A34"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="TileBg" Color="#FF14180F"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF2C3323"/>
  <SolidColorBrush x:Key="RunBg" Color="#FF1B2114"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FF2C3323"/>
  <SolidColorBrush x:Key="RunText" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="OffText" Color="#FF8A9080"/>
  <SolidColorBrush x:Key="Lamp" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF4A4F43"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FF1D2217"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF343C2A"/>
  <SolidColorBrush x:Key="BtnText" Color="#FFF4F7EF"/>
  <LinearGradientBrush x:Key="MainBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="MainEdge" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="MainText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="TabBg" Color="#FF1D2217"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FF343C2A"/>
  <SolidColorBrush x:Key="TabText" Color="#FFF4F7EF"/>
  <LinearGradientBrush x:Key="TabOnBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="TabOnEdge" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="TabOnText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFC4E86A"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="Extra" Color="#FF2E3621"/>
  <SolidColorBrush x:Key="Extra2" Color="#FF8CBF05"/>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFEFF2E8"/>
  <SolidColorBrush x:Key="Edge" Color="#FFAAB496"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Field" Color="#FFF3F6EC"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Line" Color="#FFCBD3BA"/>
  <SolidColorBrush x:Key="Text" Color="#FF10130B"/>
  <SolidColorBrush x:Key="Soft" Color="#FF596048"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="Lime" Color="#FF4C6A00"/>
  <LinearGradientBrush x:Key="Fill" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="Track" Color="#FFCBD3BA"/>
  <SolidColorBrush x:Key="Knob" Color="#FF596048"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFAAB496"/>
  <SolidColorBrush x:Key="Pick" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="LogText" Color="#FF10130B"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF596048"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FFFDEBEA" Offset="0"/><GradientStop Color="#FFF7DAD8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="CloseInk" Color="#FF10130B"/>
  <SolidColorBrush x:Key="Head" Color="#FF10130B"/>
  <LinearGradientBrush x:Key="CardBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FFFFFFFF" Offset="0"/><GradientStop Color="#FFE6EBDA" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="CardEdge" Color="#FFCBD3BA"/>
  <LinearGradientBrush x:Key="LitBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FFB4CC74" Offset="0.52"/><GradientStop Color="#FFE6F0CC" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="LitEdge" Color="#FF4C6A00"/>
  <SolidColorBrush x:Key="LitText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="LitSim" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFE03A34"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FF8A1C17"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FF10130B"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FF10130B"/>
  <SolidColorBrush x:Key="TileBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FFCBD3BA"/>
  <SolidColorBrush x:Key="RunBg" Color="#FFF0F6DF"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FFCBD3BA"/>
  <SolidColorBrush x:Key="RunText" Color="#FF10130B"/>
  <SolidColorBrush x:Key="OffText" Color="#FF6C7360"/>
  <SolidColorBrush x:Key="Lamp" Color="#FF6E9800"/>
  <SolidColorBrush x:Key="LampOff" Color="#FFD5DAC8"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FFAAB496"/>
  <SolidColorBrush x:Key="BtnText" Color="#FF10130B"/>
  <LinearGradientBrush x:Key="MainBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="MainEdge" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="MainText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="TabBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FFAAB496"/>
  <SolidColorBrush x:Key="TabText" Color="#FF10130B"/>
  <LinearGradientBrush x:Key="TabOnBg" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="TabOnEdge" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="TabOnText" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FF0B0D0A"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFC4E86A"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FF10130B"/>
  <SolidColorBrush x:Key="Extra" Color="#FFD5DDC2"/>
  <SolidColorBrush x:Key="Extra2" Color="#FF4C6A00"/>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
}

$MainXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Race Mode" Width="880" Height="700" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        FontFamily="Segoe UI" FontSize="13.5" UseLayoutRounding="True">
  <Window.Resources>
    <Style x:Key="Card" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="0,0,0,10">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                      BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" CornerRadius="0" Opacity="0.55" Visibility="Collapsed"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource LitBg}"/>
                <Setter TargetName="Face" Property="BorderBrush" Value="{DynamicResource LitEdge}"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Opacity" Value="0.8"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="CloseCard" TargetType="Button" BasedOn="{StaticResource Card}">
      <Setter Property="Foreground" Value="{DynamicResource CloseInk}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
    </Style>

    <Style x:Key="Pill" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource BtnText}"/>
      <Setter Property="Background" Value="{DynamicResource BtnBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource BtnEdge}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="36"/>
      <Setter Property="FontSize" Value="13.5"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="0" Margin="4,0" RenderTransformOrigin="0.5,0.5"><Border.RenderTransform><SkewTransform AngleX="-12"/></Border.RenderTransform></Border>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="0" Margin="4,0" RenderTransformOrigin="0.5,0.5"><Border.RenderTransform><SkewTransform AngleX="-12"/></Border.RenderTransform></Border>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Opacity" Value="0.7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource Pill}">
      <Setter Property="Background" Value="{DynamicResource MainBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource MainEdge}"/>
      <Setter Property="Foreground" Value="{DynamicResource MainText}"/>
      <Setter Property="Height" Value="44"/>
      <Setter Property="FontSize" Value="15"/>
    </Style>

    <Style x:Key="Tab" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource TabText}"/>
      <Setter Property="Background" Value="{DynamicResource TabBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource TabEdge}"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="32"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="0" Margin="4,0" RenderTransformOrigin="0.5,0.5"><Border.RenderTransform><SkewTransform AngleX="-12"/></Border.RenderTransform></Border>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="0" Margin="4,0" RenderTransformOrigin="0.5,0.5"><Border.RenderTransform><SkewTransform AngleX="-12"/></Border.RenderTransform></Border>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Opacity" Value="0.7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Background" Value="{DynamicResource TabOnBg}"/>
          <Setter Property="BorderBrush" Value="{DynamicResource TabOnEdge}"/>
          <Setter Property="Foreground" Value="{DynamicResource TabOnText}"/>
        </Trigger>
      </Style.Triggers>
    </Style>

    <Style x:Key="Tick" TargetType="CheckBox">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <StackPanel Orientation="Horizontal" Background="Transparent">
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="4" BorderThickness="2"
                      BorderBrush="{DynamicResource Lime}" Background="Transparent">
                <Path x:Name="Mark" Data="M 2,7 L 5.5,10.5 12,3.5" Stroke="{DynamicResource Ink}" StrokeThickness="2.2" Visibility="Hidden"/>
              </Border>
              <ContentPresenter Margin="7,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Box" Property="Background" Value="{DynamicResource Fill}"/>
                <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Fill}"/>
                <Setter TargetName="Mark" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Text}"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Chrome" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Soft}"/>
      <Setter Property="FontFamily" Value="Segoe UI"/>
      <Setter Property="Width" Value="36"/>
      <Setter Property="Height" Value="30"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Face" Background="Transparent" CornerRadius="15">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource Overlay}"/>
                <Setter Property="Foreground" Value="{DynamicResource Text}"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- Start, restart and close on an app tile. The code sets the color to suit the tile. -->
    <Style x:Key="TileButton" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Ellipse x:Name="Shade" Fill="{DynamicResource Overlay}" Visibility="Collapsed"/>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- The switches in Setup. -->
    <Style TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="HorizontalAlignment" Value="Center"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid Width="44" Height="24" Background="Transparent">
              <Border x:Name="Track" CornerRadius="12" Background="{DynamicResource Track}"/>
              <Border x:Name="Knob" Width="16" Height="16" CornerRadius="8" Margin="4,0" Background="{DynamicResource Knob}"
                      HorizontalAlignment="Left" VerticalAlignment="Center">
                <Path x:Name="Mark" Data="M 5,10 L 8.5,13.5 15,7" Stroke="{DynamicResource Fill}" StrokeThickness="2" Visibility="Collapsed"/>
              </Border>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Background" Value="{DynamicResource Fill}"/>
                <Setter TargetName="Knob" Property="Width" Value="20"/>
                <Setter TargetName="Knob" Property="Height" Value="20"/>
                <Setter TargetName="Knob" Property="CornerRadius" Value="10"/>
                <Setter TargetName="Knob" Property="Margin" Value="2,0"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Background" Value="{DynamicResource Ink}"/>
                <Setter TargetName="Mark" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Track" Property="Opacity" Value="0.85"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Track" Property="BorderBrush" Value="{DynamicResource Text}"/>
                <Setter TargetName="Track" Property="BorderThickness" Value="1.5"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBoxItem">
            <Border x:Name="Row" Background="Transparent" CornerRadius="4" Padding="10,6" Margin="5,0">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsHighlighted" Value="True">
                <Setter TargetName="Row" Property="Background" Value="{DynamicResource Pick}"/>
                <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ComboBox">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Height" Value="30"/>
      <Setter Property="Margin" Value="0,3"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBox">
            <Grid>
              <ToggleButton Focusable="False" ClickMode="Press"
                            IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                <ToggleButton.Template>
                  <ControlTemplate TargetType="ToggleButton">
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="4">
                      <Path Data="M 0 0 L 10 0 L 5 5 Z" Fill="{DynamicResource Text}"
                            HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,13,0"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Lime}"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <ContentPresenter IsHitTestVisible="False" Margin="14,0,30,0" VerticalAlignment="Center"
                                Content="{TemplateBinding SelectionBoxItem}"/>
              <Popup x:Name="PART_Popup" Placement="Bottom" AllowsTransparency="True" Focusable="False"
                     IsOpen="{TemplateBinding IsDropDownOpen}">
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="4" Padding="0,8"
                        MaxHeight="280" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}">
                  <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <ItemsPresenter/>
                  </ScrollViewer>
                </Border>
              </Popup>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- The Activity box: a rounded surface. -->
    <Style x:Key="LogStyle" TargetType="TextBox">
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TextBox">
            <Border Background="{DynamicResource Panel}" CornerRadius="4" Padding="14,8,8,8">
              <ScrollViewer x:Name="PART_ContentHost"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="MinWidth" Value="10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Grid Background="Transparent">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border Background="{DynamicResource Thumb}" CornerRadius="3" Margin="2,0"/>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="14"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Grid Margin="17,0,17,14">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Border Height="66" Margin="-17,0,-17,14" Background="{DynamicResource Panel}" CornerRadius="13,13,0,0" BorderThickness="0,0,0,3" BorderBrush="{DynamicResource Fill}">
      <Grid x:Name="TitleBar" Background="Transparent" Height="60" Margin="17,0">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0">
          <Border Background="{DynamicResource Fill}" Padding="11,3" Margin="6,0,18,0" VerticalAlignment="Center"><Border.RenderTransform><SkewTransform AngleX="-12"/></Border.RenderTransform><TextBlock Text="LIVE" FontSize="11" FontWeight="Black" Foreground="{DynamicResource Ink}"/></Border>
          <TextBlock Text="RACE MODE" FontFamily="{DynamicResource HeadFont}" FontSize="27" Foreground="{DynamicResource Head}" VerticalAlignment="Center" FontWeight="Bold" FontStyle="Italic"/>
          <TextBlock Text="4.8.3" FontSize="13" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,6,0,0"/>
        </StackPanel>
        <Border Background="Transparent" Padding="0" HorizontalAlignment="Right" VerticalAlignment="Center">
          <StackPanel Orientation="Horizontal">
            <Button x:Name="UpdateButton" Style="{StaticResource Primary}" Height="30" FontSize="13" Margin="0,0,12,0" Visibility="Collapsed"/>
            <TextBlock x:Name="StyleLabel" Text="Style" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,8,0"/>
            <Button x:Name="StylePick" Style="{StaticResource Pill}" Height="30" FontSize="13" Padding="10,0" Margin="0,0,10,0" VerticalAlignment="Center"
                    ToolTip="See every style and pick one"/>
            <Button x:Name="MinButton" Style="{StaticResource Chrome}" Content="&#x2013;" ToolTip="Minimize"/>
            <Button x:Name="CloseButton" Style="{StaticResource Chrome}" Content="&#x2715;" ToolTip="Close"/>
          </StackPanel>
        </Border>
      </Grid>
      </Border>

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <Grid.ColumnDefinitions><ColumnDefinition Width="330"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
        <Border x:Name="LogPanel" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Line}" BorderThickness="1" Margin="0,0,14,0">
          <DockPanel>
            <TextBlock x:Name="StatusText" DockPanel.Dock="Top" Text="Pick a mode" FontSize="15" FontWeight="Bold" FontStyle="Italic"
                       Foreground="{DynamicResource StatusInk}" TextWrapping="Wrap" MaxHeight="42" TextTrimming="CharacterEllipsis" Margin="10,8,10,6"/>
            <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="10,0,10,7">
              <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On" Height="28" FontSize="12"/>
              <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Height="28" FontSize="12" Margin="6,0,0,0"/>
            </StackPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <Grid DockPanel.Dock="Top" Visibility="{Binding Visibility, ElementName=StatusScroll}" Margin="0,0,0,3">
              <Grid.ColumnDefinitions><ColumnDefinition Width="50"/><ColumnDefinition Width="*"/><ColumnDefinition Width="140"/></Grid.ColumnDefinitions>
              <TextBlock Text="POS" FontSize="10" Foreground="{DynamicResource Soft}" Margin="8,0,0,0"/>
              <TextBlock Text="APP" Grid.Column="1" FontSize="10" Foreground="{DynamicResource Soft}"/>
              <TextBlock Text="STATUS" Grid.Column="2" FontSize="10" Foreground="{DynamicResource Soft}"/>
            </Grid>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="1" VerticalAlignment="Top" Margin="0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="10,4,10,0"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="0">
                <Grid>
                  <Grid.RowDefinitions>
                    <RowDefinition x:Name="LogRow" Height="*"/>
                    <RowDefinition Height="Auto"/>
                  </Grid.RowDefinitions>
                  <TextBox x:Name="LogBox" Style="{StaticResource LogStyle}" Visibility="Collapsed" IsReadOnly="True" Foreground="{DynamicResource LogText}"
                           FontFamily="Consolas" FontSize="12" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/>
                  <StackPanel x:Name="PinHelp" Grid.Row="1" Visibility="Collapsed" Margin="14,4,14,14">
                    <TextBlock Text="Now that your shortcuts have been created, to make this run as a 1-click option:" FontSize="16.5" FontWeight="Bold"
                               Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="0,0,0,8"/>
                    <TextBlock Text="1.  Right-click a Race Mode icon on your desktop." FontSize="14" TextWrapping="Wrap" Margin="6,3,0,3"/>
                    <TextBlock FontSize="14" TextWrapping="Wrap" Margin="6,3,0,3"><Run Text="2.  Click "/><Run Text="Show more options" FontWeight="Bold"/><Run Text=" (Windows 11)."/></TextBlock>
                    <TextBlock FontSize="14" TextWrapping="Wrap" Margin="6,3,0,3"><Run Text="3.  Click "/><Run Text="Pin to taskbar" FontWeight="Bold"/><Run Text="."/></TextBlock>
                    <TextBlock Text="Repeat for each mode you want. Once pinned, you can delete the desktop icon." FontSize="14" TextWrapping="Wrap" Margin="0,8,0,0"/>
                  </StackPanel>
                </Grid>
              </Border>
            </Grid>
          </DockPanel>
        </Border>
        <Grid x:Name="Cards" Grid.Column="1" Margin="0,0,0,-10">
          <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="*"/><RowDefinition Height="*"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <Button x:Name="VrCard" Grid.Row="0" Style="{StaticResource Card}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="108"/><ColumnDefinition Width="*"/><ColumnDefinition Width="108"/></Grid.ColumnDefinitions>
              <Grid Margin="1" HorizontalAlignment="Left">
                <Path Data="M0,0 H92 L74,100 H0 Z" Stretch="Fill" Width="92"><Path.Style><Style TargetType="Path"><Setter Property="Fill" Value="{DynamicResource Extra}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, ElementName=VrCard}" Value="On"><Setter Property="Fill" Value="{DynamicResource BadgeBg}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
                <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                  <StackPanel.Style><Style TargetType="StackPanel"><Setter Property="TextElement.Foreground" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, ElementName=VrCard}" Value="On"><Setter Property="TextElement.Foreground" Value="{DynamicResource BadgeText}"/></DataTrigger></Style.Triggers></Style></StackPanel.Style>
                  <TextBlock Text="POS" FontSize="11" FontWeight="Black" HorizontalAlignment="Center" Opacity="0.75"/>
                  <TextBlock Text="1" FontSize="56" FontWeight="Black" FontStyle="Italic" HorizontalAlignment="Center" Margin="0,-6,0,0"/>
                </StackPanel>
              </Grid>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock x:Name="VrTitle" Text="VR Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
<TextBlock x:Name="VrSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource VrAccent}" MinHeight="20" MaxWidth="250" HorizontalAlignment="Left" TextWrapping="Wrap"/>
<TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
<StackPanel Orientation="Horizontal" Margin="2,9,0,0"><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=VrCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border></StackPanel>
              </StackPanel>
              <Image x:Name="VrImage" Width="84" Height="84" Grid.Column="2" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              <Border CornerRadius="2" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=VrBadge}" Grid.Column="2" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,9,9,0"><TextBlock x:Name="VrBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Row="1" Style="{StaticResource Card}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="108"/><ColumnDefinition Width="*"/><ColumnDefinition Width="108"/></Grid.ColumnDefinitions>
              <Grid Margin="1" HorizontalAlignment="Left">
                <Path Data="M0,0 H92 L74,100 H0 Z" Stretch="Fill" Width="92"><Path.Style><Style TargetType="Path"><Setter Property="Fill" Value="{DynamicResource Extra}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, ElementName=MonitorCard}" Value="On"><Setter Property="Fill" Value="{DynamicResource BadgeBg}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
                <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                  <StackPanel.Style><Style TargetType="StackPanel"><Setter Property="TextElement.Foreground" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, ElementName=MonitorCard}" Value="On"><Setter Property="TextElement.Foreground" Value="{DynamicResource BadgeText}"/></DataTrigger></Style.Triggers></Style></StackPanel.Style>
                  <TextBlock Text="POS" FontSize="11" FontWeight="Black" HorizontalAlignment="Center" Opacity="0.75"/>
                  <TextBlock Text="2" FontSize="56" FontWeight="Black" FontStyle="Italic" HorizontalAlignment="Center" Margin="0,-6,0,0"/>
                </StackPanel>
              </Grid>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
<TextBlock x:Name="MonitorSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource MonAccent}" MinHeight="20" MaxWidth="250" HorizontalAlignment="Left" TextWrapping="Wrap"/>
<TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
<StackPanel Orientation="Horizontal" Margin="2,9,0,0"><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{Binding Foreground, ElementName=MonitorCard}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border></StackPanel>
              </StackPanel>
              <Image x:Name="MonitorImage" Width="68" Height="68" Grid.Column="2" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              <Border CornerRadius="2" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=MonitorBadge}" Grid.Column="2" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,9,9,0"><TextBlock x:Name="MonitorBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" Grid.Row="2" Style="{StaticResource Card}" ToolTip="Set your Monitor screen settings. No apps are opened or closed.">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="108"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid Margin="1" HorizontalAlignment="Left">
                <Path Data="M0,0 H92 L74,100 H0 Z" Stretch="Fill" Width="92" Fill="{DynamicResource Extra}"/>
                <Path Data="M3,9 H27 M20,2 L27,9 L20,16 M29,25 H5 M12,18 L5,25 L12,32" Stroke="{DynamicResource Text}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="40" Height="40" Stretch="Uniform" HorizontalAlignment="Center" VerticalAlignment="Center" Margin="0,0,14,0"/>
              </Grid>
              <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="0,0,10,0">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="48"><TextBlock Text="Switch VR to Monitor" FontSize="24" TextAlignment="Left" Foreground="{DynamicResource Lime}" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
<TextBlock Text="Screen settings only" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap"/>
<TextBlock Text="Doesn't open or close any apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" Margin="0,1,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Row="3" Style="{StaticResource CloseCard}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="108"/><ColumnDefinition Width="*"/><ColumnDefinition Width="108"/></Grid.ColumnDefinitions>
              <Grid Margin="1" HorizontalAlignment="Left">
                <Path Data="M0,0 H92 L74,100 H0 Z" Stretch="Fill" Width="92" Fill="{DynamicResource CloseEdge}"/>
                <StackPanel VerticalAlignment="Center" HorizontalAlignment="Center">
                  <StackPanel.Style><Style TargetType="StackPanel"><Setter Property="TextElement.Foreground" Value="#FFFFFFFF"/></Style></StackPanel.Style>
                  <TextBlock Text="PIT" FontSize="11" FontWeight="Black" HorizontalAlignment="Center" Opacity="0.75"/>
                  <TextBlock Text="P" FontSize="56" FontWeight="Black" FontStyle="Italic" HorizontalAlignment="Center" Margin="0,-6,0,0"/>
                </StackPanel>
              </Grid>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock Text="Close All Apps" FontSize="24" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
<TextBlock Text="Done for the day" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource CloseSim}" HorizontalAlignment="Left"/>
<TextBlock Text="Closes your racing apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Left" Margin="0,1,0,0"/>
<StackPanel Orientation="Horizontal" Margin="2,9,0,0"><Border Width="7" Height="7" Margin="0,0,3,0" Background="{DynamicResource CloseEdge}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{DynamicResource CloseEdge}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="{DynamicResource CloseEdge}"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border><Border Width="7" Height="7" Margin="0,0,3,0" Background="#59808080"><Border.RenderTransform><SkewTransform AngleX="-20"/></Border.RenderTransform></Border></StackPanel>
              </StackPanel>
              <Image x:Name="CloseImage" Width="64" Height="64" Grid.Column="2" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              
            </Grid>
          </Button>
        </Grid>
        <DockPanel x:Name="Tools" Grid.Row="1" Grid.ColumnSpan="2" Margin="0,10,0,0" LastChildFill="False">
          <Button x:Name="CheckButton" Style="{StaticResource Pill}" Padding="20,0" Height="40">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE73E;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,9,0"/>
              <TextBlock Text="Check apps" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
          <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Padding="20,0" Margin="8,0,0,0" Height="40">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE8A7;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,9,0"/>
              <TextBlock Text="Create desktop shortcuts" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
          <Button x:Name="ReportButton" Style="{StaticResource Pill}" Padding="20,0" Margin="8,0,0,0" Height="40" Content="Report a problem"/>
          <Button x:Name="SetupButton" Style="{StaticResource Primary}" Width="160" DockPanel.Dock="Right" Height="40">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE713;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,9,0"/>
              <TextBlock Text="Setup" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
        </DockPanel>
      </Grid>

      <!-- Setup -->
      <Grid x:Name="SetupPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <DockPanel Margin="10,0,10,10">
          <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" Margin="16,0,0,0" VerticalAlignment="Top">
            <CheckBox x:Name="LightBox" Style="{StaticResource Tick}" Content="Light mode"/>
            <CheckBox x:Name="MatchBox" Style="{StaticResource Tick}" Content="Match Windows" Margin="18,0,0,0"
                      ToolTip="Switch between light and dark automatically, following the Windows app color setting"/>
          </StackPanel>
          <TextBlock x:Name="SetupIntro" Foreground="{DynamicResource Soft}" TextWrapping="Wrap" VerticalAlignment="Center"/>
        </DockPanel>

        <StackPanel Grid.Row="1">
          <Grid>
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="10"/>
              <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Border x:Name="VrPanel" Background="{DynamicResource Panel}" CornerRadius="4" Padding="18,10">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="76"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                <TextBlock Text="VR Gaming" Grid.ColumnSpan="2" FontSize="19" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
                <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrScreen" Grid.Row="1" Grid.Column="1"/>
                <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrScale" Grid.Row="2" Grid.Column="1"/>
                <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrSim" Grid.Row="3" Grid.Column="1"/>
                <TextBlock x:Name="VrSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="14,0,0,0"/>
                <TextBlock x:Name="VrScreensLabel" Text="Screens" Grid.Row="5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,3,0,0"/>
                <UniformGrid x:Name="VrScreens" Grid.Row="5" Grid.Column="1" Rows="1" Columns="4" Margin="0,3,-5,0"/>
              </Grid>
            </Border>
            <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="4" Padding="18,10">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="76"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                <TextBlock Text="Monitor Gaming" Grid.ColumnSpan="2" FontSize="19" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
                <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorScreen" Grid.Row="1" Grid.Column="1"/>
                <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorScale" Grid.Row="2" Grid.Column="1"/>
                <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorSim" Grid.Row="3" Grid.Column="1"/>
                <TextBlock x:Name="MonitorSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="14,0,0,0"/>
                <TextBlock x:Name="MonitorScreensLabel" Text="Screens" Grid.Row="5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,3,0,0"/>
                <UniformGrid x:Name="MonitorScreens" Grid.Row="5" Grid.Column="1" Rows="1" Columns="4" Margin="0,3,-5,0"/>
              </Grid>
            </Border>
          </Grid>
          <Border x:Name="ScreenNote" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="4" Padding="14,4,6,4" Margin="0,8,0,0" MinHeight="40">
            <DockPanel>
              <Button x:Name="NumbersButton" Style="{StaticResource Pill}" Content="Show screen numbers" DockPanel.Dock="Right" Height="30" FontSize="12.5" Padding="14,0" Margin="12,0,0,0" VerticalAlignment="Center"/>
              <TextBlock x:Name="ScreenNoteText" Foreground="{DynamicResource Soft}" FontSize="11.5" TextWrapping="Wrap" VerticalAlignment="Center"/>
            </DockPanel>
          </Border>
        </StackPanel>

        <DockPanel Grid.Row="2" Margin="0,12,0,8" LastChildFill="False">
          <TextBlock Text="Your apps" FontSize="20" Foreground="{DynamicResource Text}" VerticalAlignment="Center" Margin="10,0,0,0"/>
          <Button x:Name="AddButton" Style="{StaticResource Pill}" Content="+  Add app" DockPanel.Dock="Right" Padding="16,0"/>
          <Button x:Name="FindButton" Style="{StaticResource Pill}" Content="Find installed apps" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,10,0"/>
          <Button x:Name="HelpButton" Style="{StaticResource Pill}" Content="Can't find one?" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,10,0"/>
          <Button x:Name="ProfilesButton" Style="{StaticResource Pill}" Content="App profiles" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,10,0" Visibility="Collapsed"/>
        </DockPanel>

        <Grid x:Name="AppHead" Grid.Row="3" Margin="18,0,26,4">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/><ColumnDefinition Width="90"/><ColumnDefinition Width="100"/>
            <ColumnDefinition Width="100"/><ColumnDefinition Width="80"/><ColumnDefinition Width="100"/><ColumnDefinition Width="0"/><ColumnDefinition Width="32"/>
          </Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="Open in VR" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Open on Monitor" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Close on switch" Grid.Column="3" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Close All" Grid.Column="4" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Start minimized" Grid.Column="5" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock x:Name="OpensHead" Text="Opens on" Grid.Column="6" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
        </Grid>

        <ScrollViewer x:Name="AppScroll" Grid.Row="4" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="AppList"/>
        </ScrollViewer>

        <DockPanel Grid.Row="5" Margin="0,12,0,0" LastChildFill="True">
          <Button x:Name="SaveButton" Style="{StaticResource Primary}" Content="Save" Width="130" DockPanel.Dock="Right"/>
          <Button x:Name="CancelButton" Style="{StaticResource Pill}" Content="Cancel" Height="44" Padding="22,0" DockPanel.Dock="Right" Margin="0,0,10,0"/>
          <CheckBox x:Name="UpdateBox" Style="{StaticResource Tick}" Content="Check for new versions" DockPanel.Dock="Right" Margin="0,0,18,0" VerticalAlignment="Center"
                    ToolTip="Asks GitHub for the newest Race Mode release each time it opens"/>
          <StackPanel DockPanel.Dock="Right" Margin="0,0,18,0" VerticalAlignment="Center">
            <CheckBox x:Name="AiBox" Style="{StaticResource Tick}" Content="Close AI apps on switch and Close All"
                    ToolTip="Closes Claude, ChatGPT, Gemini, Copilot, Perplexity, Ollama, LM Studio and Jan when you switch mode (VR Gaming or Monitor Gaming) and when you press Close All Apps"/>
            <CheckBox x:Name="VrBox" Style="{StaticResource Tick}" Content="Close VR apps on Monitor and Close All" Margin="0,4,0,0"
                    ToolTip="Closes Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link, Virtual Desktop, PICO Connect, VIVE, Varjo and ALVR when you press Monitor Gaming or Close All Apps"/>
            <CheckBox x:Name="LmuBox" Style="{StaticResource Tick}" Content="Separate LMU graphics per mode" Margin="0,4,0,0"
                      ToolTip="Le Mans Ultimate: keeps its own graphics settings for each mode and swaps them when you switch. A backup is made each time."/>
          </StackPanel>
          <TextBlock x:Name="SaveFirst" Text="Closed apps are force closed. Save your work first." FontSize="12" TextWrapping="Wrap" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,0,12,0"/>
        </DockPanel>
      </Grid>

      <!-- Profiles per mode -->
      <Grid x:Name="ProfilePage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="10,0,10,12">
          <TextBlock Text="App profiles" FontSize="24" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Optional. Pick what each app loads in each mode. Type names exactly as the app shows them, or leave a box empty to change nothing. It applies to apps that open in that mode; keep Close on switch ticked so they restart with it."/>
        </StackPanel>
        <Grid Grid.Row="1" Margin="18,0,28,4">
          <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="VR Gaming" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
          <TextBlock Text="Monitor Gaming" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
        </Grid>
        <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="ProfileList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <TextBlock Text="Press Done, then Save." Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,0,0,0"/>
          <Button x:Name="ProfileDoneButton" Style="{StaticResource Primary}" Content="Done" Width="140" DockPanel.Dock="Right"/>
        </DockPanel>
      </Grid>

      <!-- An app runs as administrator -->
      <Grid x:Name="AdminPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <TextBlock x:Name="AdminTitle" FontSize="24" Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="10,0,10,12"/>
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="4" Padding="20,16">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel>
              <TextBlock x:Name="AdminText" TextWrapping="Wrap" FontSize="14" LineHeight="22"/>
              <TextBlock x:Name="AdminFixNote" TextWrapping="Wrap" Foreground="{DynamicResource Lime}" Margin="0,14,0,0"/>
            </StackPanel>
          </ScrollViewer>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="AdminLeaveButton" Style="{StaticResource Pill}" Content="Leave it as is" Height="44"/>
          <Button x:Name="AdminCloseButton" Style="{StaticResource Pill}" Content="Back" Height="44" Margin="8,0,0,0"/>
          <Button x:Name="AdminFixButton" Style="{StaticResource Primary}" Content="Fix it for me" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="AdminShowButton" Style="{StaticResource Pill}" Content="Show me the file" Height="44" DockPanel.Dock="Right" Margin="0,0,8,0"/>
        </DockPanel>
      </Grid>

      <!-- Can't find an app -->
      <Grid x:Name="FindPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="10,0,10,10">
          <TextBlock Text="Can't find an app?" FontSize="24" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Easiest: open the app, go back, and press Find installed apps. Or pick it below and Browse opens the best folder to start in. Still lost? Right-click its Start menu icon and choose Open file location, or pick its desktop shortcut."/>
        </StackPanel>
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="4" Height="40" Padding="18,0" Margin="0,0,0,10">
          <Grid>
            <TextBlock x:Name="SearchHint" Text="Type to search" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="2,0"/>
            <TextBox x:Name="SearchBox" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" FontSize="14" VerticalAlignment="Center"/>
          </Grid>
        </Border>
        <ScrollViewer x:Name="FindScroll" Grid.Row="2" VerticalScrollBarVisibility="Auto">
          <StackPanel x:Name="FindList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="BackButton" Style="{StaticResource Pill}" Content="Back" Width="140" Height="44"/>
          <Button x:Name="OtherButton" Style="{StaticResource Pill}" Content="Browse for any other program" Height="44" DockPanel.Dock="Right"/>
        </DockPanel>
      </Grid>

      <!-- Choose a style -->
      <Grid x:Name="StylePage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <DockPanel Margin="10,0,10,8">
          <Button x:Name="StyleBackButton" Style="{StaticResource Pill}" Content="Back" Width="120" DockPanel.Dock="Right" VerticalAlignment="Center"/>
          <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
            <TextBlock Text="Choose a style" FontSize="22" Foreground="{DynamicResource Lime}"/>
            <TextBlock Text="Click a picture to switch. Race Mode reopens in that style and works the same in every one."
                       Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap"/>
          </StackPanel>
        </DockPanel>
        <Viewbox Grid.Row="1" StretchDirection="DownOnly" VerticalAlignment="Top">
          <UniformGrid x:Name="StyleGrid" Columns="4" Width="832"/>
        </Viewbox>
      </Grid>
    </Grid>
    </Grid>
  </Border>
</Window>
'@

# One line in the app list.
$RowXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Height="34" Margin="0,0,6,4" Padding="18,0,10,0">
  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="*"/><ColumnDefinition Width="90"/><ColumnDefinition Width="100"/>
      <ColumnDefinition Width="100"/><ColumnDefinition Width="80"/><ColumnDefinition Width="100"/><ColumnDefinition Width="0"/><ColumnDefinition Width="32"/>
    </Grid.ColumnDefinitions>
    <TextBox x:Name="AppName" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}"
             FontSize="14" VerticalAlignment="Center" Margin="-2,0,8,0"/>
    <CheckBox x:Name="Vr" Grid.Column="1"/>
    <CheckBox x:Name="Monitor" Grid.Column="2"/>
    <CheckBox x:Name="Switch" Grid.Column="3"/>
    <CheckBox x:Name="All" Grid.Column="4"/>
    <ComboBox x:Name="Min" Grid.Column="5" Height="28" FontSize="12" Margin="2,0" VerticalAlignment="Center"/>
    <ComboBox x:Name="OpensOn" Grid.Column="6" Height="28" FontSize="12" Margin="2,0" VerticalAlignment="Center"
              ToolTip="Which screen this app&apos;s window moves to when Race Mode opens it. If that screen is off, the main screen is used."/>
    <Button x:Name="Remove" Grid.Column="7" Content="&#x2715;" ToolTip="Remove from the list" HorizontalAlignment="Right"/>
  </Grid>
</Border>
'@

# One line on the "App profiles" screen. A box to type in, or a list where there are fixed choices.
$FieldXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="4" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource Field}" CornerRadius="4" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="MonitorText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="MonitorPick" Grid.Column="2" Margin="6,0" Visibility="Collapsed"/>
  </Grid>
</Border>
'@

# One line on the "Can't find one?" screen.
$HintXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Margin="0,0,6,5" Padding="18,8,10,8">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
      <TextBlock x:Name="HintName" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="HintPlace" Foreground="{DynamicResource Soft}" FontSize="11" TextWrapping="Wrap" Margin="0,2,0,0"/>
    </StackPanel>
    <Button x:Name="Browse" Grid.Column="1" Content="Browse..." Height="30" VerticalAlignment="Center"/>
  </Grid>
</Border>
'@

# One app on the main screen.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource TileBg}" BorderBrush="{DynamicResource TileEdge}" BorderThickness="0,1,0,0" Height="44" Padding="0,0,6,0">
  <DockPanel>
    <Border x:Name="PosBox" DockPanel.Dock="Left" Width="34" Background="{DynamicResource LampOff}" Margin="0,0,0,1">
      <TextBlock x:Name="Pos" FontSize="15" FontWeight="Black" FontStyle="Italic" Foreground="{DynamicResource Soft}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
    </Border>
    <Border x:Name="Lamp" DockPanel.Dock="Left" Width="4" Height="20" Background="{DynamicResource LampOff}" VerticalAlignment="Center" Margin="11,0,10,0">
      <Border.RenderTransform><SkewTransform AngleX="-14"/></Border.RenderTransform>
    </Border>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <TextBlock x:Name="State" DockPanel.Dock="Right" Text="OFF" Width="64" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource OffText}" VerticalAlignment="Center"/>
    <TextBlock x:Name="TileName" Foreground="{DynamicResource Text}" FontSize="14.5" FontWeight="Bold" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
  </DockPanel>
</Border>
'@

# Run once, when the window has been made.
function Initialize-StyleWindow {
    # The fonts come with this style. Windows' own font is used if they cannot be read.
    try {
        $fonts = Join-Path $StyleDir 'Fonts'
        if (Test-Path -LiteralPath $fonts) {
            $base = New-Object System.Uri("$fonts\")
            $script:Window.FontFamily = New-Object System.Windows.Media.FontFamily($base, './#Roboto, Segoe UI')
            # .psobject.BaseObject: a resource list would otherwise keep PowerShell's wrapper, which WPF rejects.
            $script:Window.Resources['HeadFont'] = (New-Object System.Windows.Media.FontFamily($base, './#Roboto, Segoe UI')).psobject.BaseObject
        }
    } catch { }
}

# ---------------- cards ----------------

function Set-CardPictures {
    foreach ($pair in @(@{ Ui = 'Vr'; File = 'VR' }, @{ Ui = 'Monitor'; File = 'Monitor' })) {
        $light = ($script:Theme -eq 'Light')
        $suffix = $(if ($light) { ' Light' } else { '' })
        if ($script:Ui["$($pair.Ui)Card"].Tag -eq 'On') { $suffix = $(if ($light) { $LightLit } else { $DarkLit }) }
        $script:Ui["$($pair.Ui)Image"].Source = Get-Picture "Card $($pair.File)$suffix.png"
    }
}

# The last used mode's card is lit.
function Set-CardLook([string]$Name, [int]$Column, [bool]$On) {
    $card = $script:Ui["${Name}Card"]
    $card.Tag = $(if ($On) { 'On' } else { '' })
    if ($LitWidth) {
        $width = $(if ($On) { $LitWidth } else { 1 })
        $script:Ui.Cards.ColumnDefinitions[$Column].Width = New-Object System.Windows.GridLength($width, [System.Windows.GridUnitType]::Star)
    }
    $accent = $(if ($Name -eq 'Vr') { 'VrAccent' } else { 'MonAccent' })
    if ($On) { $accent = 'LitSim' }
    $card.SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($On) { 'LitText' } else { 'Text' }))
    $script:Ui["${Name}Detail"].SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($On) { 'LitDetail' } else { 'DetailText' }))
    $script:Ui["${Name}SimName"].SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $accent)
    Set-CardPictures
}

function Set-CardBadge([string]$Name, [string]$Sim) {
    $script:Ui["${Name}Badge"].Text = 'LAST USED'
}

# ---------------- app tiles and list rows ----------------

function Initialize-Tile($tile) {
    foreach ($name in 'Go', 'Stop') {
        $button = $tile.FindName($name)
        $button.Style = $script:Window.FindResource('TileButton')
        $button.FontFamily = New-Object System.Windows.Media.FontFamily('Segoe MDL2 Assets')
        $button.FontSize = 11
        $button.Width = 30
        $button.Height = 30
        $button.Tag = $tile
    }
    # its place in the tower
    $tile.FindName('Pos').Text = "$($script:Ui.StatusList.Children.Count + 1)"
}

function Set-TileLook($tile, [bool]$running) {
    $tile.SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'RunBg' } else { 'TileBg' }))
    $tile.SetResourceReference([System.Windows.Controls.Border]::BorderBrushProperty, $(if ($running) { 'RunEdge' } else { 'TileEdge' }))
    $tile.FindName('TileName').SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($running) { 'RunText' } else { 'OffText' }))
    $tile.FindName('Lamp').SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'Lamp' } else { 'LampOff' }))
    foreach ($name in 'Go', 'Stop') {
        $tile.FindName($name).SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($running) { 'RunText' } else { 'Soft' }))
    }
    $tile.FindName('State').Text = $(if ($running) { 'RUNNING' } else { 'OFF' })
    $tile.FindName('State').SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($running) { 'Lime' } else { 'OffText' }))
    $tile.FindName('PosBox').SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'Text' } else { 'LampOff' }))
    $tile.FindName('Pos').SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($running) { 'Panel' } else { 'Soft' }))
}

function Initialize-Row($row) { }

# The two looks of a screen button: on ($yes) and off ($no). This style needs nothing extra.
function Initialize-Dialog($buttons) { }

function Initialize-Chip($yes, $no) { }

function Initialize-FindRow($row, $browse) {
    $browse.Style = $script:Window.FindResource('Pill')
    $browse.Padding = New-Object System.Windows.Thickness(16, 0, 16, 0)
    $browse.SetResourceReference([System.Windows.Controls.Control]::BackgroundProperty, 'Field')
}
