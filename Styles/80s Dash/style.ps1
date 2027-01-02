# Race Mode style "80s Dash": an 80s digital instrument cluster. The lit bars follow each mode's refresh rate.
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = '80s Dash 5.5.1'     # ends the names of this style's desktop icons
$ModeCaps = $true               # mode names in capitals

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <DrawingBrush x:Key="Back" TileMode="Tile" Viewport="0,0,5,5" ViewportUnits="Absolute"><DrawingBrush.Drawing><DrawingGroup><GeometryDrawing Brush="#FF1E1B19" Geometry="M0,0H5V5H0Z"/><GeometryDrawing Brush="#12FFFFFF" Geometry="M1,1H2.4V2.4H1Z"/></DrawingGroup></DrawingBrush.Drawing></DrawingBrush>
  <SolidColorBrush x:Key="Edge" Color="#FF38332E"/>
  <SolidColorBrush x:Key="Board" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="Panel" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="Field" Color="#FF1E1B19"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF0B0A09"/>
  <SolidColorBrush x:Key="Line" Color="#FF4A433C"/>
  <SolidColorBrush x:Key="Text" Color="#FFFFE9E2"/>
  <SolidColorBrush x:Key="Soft" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="Ink" Color="#FF190000"/>
  <SolidColorBrush x:Key="Lime" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="Fill" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="Track" Color="#FF3A1715"/>
  <SolidColorBrush x:Key="Knob" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF4A433C"/>
  <SolidColorBrush x:Key="LogText" Color="#FFFFE9E2"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FFFFE9E2"/>
  <SolidColorBrush x:Key="Head" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="CardBg" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="CardEdge" Color="#FF3B3631"/>
  <SolidColorBrush x:Key="LitBg" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="LitText" Color="#FFFFE9E2"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="LitSim" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFE0202C"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFFF7A80"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFFF3B2F"/>
  <SolidColorBrush x:Key="TileBg" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF3B3631"/>
  <SolidColorBrush x:Key="RunBg" Color="#FF0F0E0D"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FF76241F"/>
  <SolidColorBrush x:Key="RunText" Color="#FFFFAA9D"/>
  <SolidColorBrush x:Key="OffText" Color="#FFB9A9A1"/>
  <SolidColorBrush x:Key="Lamp" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF6A625A"/>
  <LinearGradientBrush x:Key="BtnBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF4A443E" Offset="0"/><GradientStop Color="#FF2B2724" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF6B635A"/>
  <SolidColorBrush x:Key="BtnText" Color="#FFFFFFFF"/>
  <LinearGradientBrush x:Key="MainBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFF6A55" Offset="0"/><GradientStop Color="#FFD9261F" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="MainEdge" Color="#FFFFB3A8"/>
  <SolidColorBrush x:Key="MainText" Color="#FF190000"/>
  <SolidColorBrush x:Key="TabBg" Color="#FF0B0A09"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FF5A524A"/>
  <SolidColorBrush x:Key="TabText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FFFF3B2F"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FFFF3B2F"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF190000"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FFFF5A3D"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FF190000"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFFF3B2F"/>
  <SolidColorBrush x:Key="Extra" Color="#FFFF0012"/>
  <LinearGradientBrush x:Key="Extra2" StartPoint="0,0" EndPoint="0.4,1"><GradientStop Color="#FF210A09" Offset="0"/><GradientStop Color="#FF070303" Offset="0.45"/></LinearGradientBrush>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <DrawingBrush x:Key="Back" TileMode="Tile" Viewport="0,0,5,5" ViewportUnits="Absolute"><DrawingBrush.Drawing><DrawingGroup><GeometryDrawing Brush="#FFD9D3CA" Geometry="M0,0H5V5H0Z"/><GeometryDrawing Brush="#14000000" Geometry="M1,1H2.4V2.4H1Z"/></DrawingGroup></DrawingBrush.Drawing></DrawingBrush>
  <SolidColorBrush x:Key="Edge" Color="#FF8D857A"/>
  <SolidColorBrush x:Key="Board" Color="#FFEFEAE2"/>
  <SolidColorBrush x:Key="Panel" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="Field" Color="#FFE7E2D9"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="Line" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="Text" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="Soft" Color="#FF574D46"/>
  <SolidColorBrush x:Key="Ink" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Lime" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="Fill" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="Track" Color="#FFCFC6BB"/>
  <SolidColorBrush x:Key="Knob" Color="#FF574D46"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="LogText" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF574D46"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF574D46"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="Head" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="CardBg" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="CardEdge" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="LitBg" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FFE0321F"/>
  <SolidColorBrush x:Key="LitText" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF574D46"/>
  <SolidColorBrush x:Key="LitSim" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFC4161F"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FF9A1218"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="TileBg" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="RunBg" Color="#FFF4F0E9"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FFE0321F"/>
  <SolidColorBrush x:Key="RunText" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="OffText" Color="#FF574D46"/>
  <SolidColorBrush x:Key="Lamp" Color="#FFC4261A"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF6A625A"/>
  <LinearGradientBrush x:Key="BtnBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFBF8F3" Offset="0"/><GradientStop Color="#FFE2DCD2" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="BtnText" Color="#FF1C1613"/>
  <LinearGradientBrush x:Key="MainBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFD8352A" Offset="0"/><GradientStop Color="#FFA71912" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="MainEdge" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFD8352A" Offset="0"/><GradientStop Color="#FFA71912" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="MainText" Color="#FFFFFFFF"/>
  <LinearGradientBrush x:Key="TabBg" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFBF8F3" Offset="0"/><GradientStop Color="#FFE2DCD2" Offset="1"/></LinearGradientBrush>
  <SolidColorBrush x:Key="TabEdge" Color="#FF9C948A"/>
  <SolidColorBrush x:Key="TabText" Color="#FF1C1613"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFB8241A"/>
  <SolidColorBrush x:Key="Extra" Color="#FFD4000F"/>
  <SolidColorBrush x:Key="Extra2" Color="#FFEDE6DB"/>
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
    <!-- The buttons down the side of the main screen -->
    <Style x:Key="Mode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="3"/>
      <Setter Property="Height" Value="64"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Glow" Margin="4,3" BorderBrush="{DynamicResource LitEdge}" BorderThickness="5" CornerRadius="10" Opacity="0"><Border.Effect><BlurEffect Radius="12"/></Border.Effect></Border>
              <Border x:Name="Face" Margin="4,3" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Shade" Margin="4,3" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="4,3"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource LitBg}"/>
                <Setter TargetName="Face" Property="BorderBrush" Value="{DynamicResource LitEdge}"/>
                <Setter TargetName="Glow" Property="Opacity" Value="0.7"/>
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
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Height" Value="80"/>
          <Setter Property="Foreground" Value="{DynamicResource LitText}"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="NewMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Lime}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="3"/>
      <Setter Property="Height" Value="52"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Glow" Margin="4,3" BorderBrush="{DynamicResource LitEdge}" BorderThickness="5" CornerRadius="10" Opacity="0"><Border.Effect><BlurEffect Radius="12"/></Border.Effect></Border>
              <Border x:Name="Face" Margin="4,3" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Shade" Margin="4,3" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="4,3"/>
            </Grid>
            <ControlTemplate.Triggers>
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
    <Style x:Key="SwitchMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Lime}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="3"/>
      <Setter Property="Height" Value="56"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Glow" Margin="4,3" BorderBrush="{DynamicResource LitEdge}" BorderThickness="5" CornerRadius="10" Opacity="0"><Border.Effect><BlurEffect Radius="12"/></Border.Effect></Border>
              <Border x:Name="Face" Margin="4,3" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Shade" Margin="4,3" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="4,3"/>
            </Grid>
            <ControlTemplate.Triggers>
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
    <Style x:Key="QuietMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Lime}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="3"/>
      <Setter Property="Height" Value="52"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Glow" Margin="4,3" BorderBrush="{DynamicResource LitEdge}" BorderThickness="5" CornerRadius="10" Opacity="0"><Border.Effect><BlurEffect Radius="12"/></Border.Effect></Border>
              <Border x:Name="Face" Margin="4,3" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Shade" Margin="4,3" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="4,3"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource LitBg}"/>
                <Setter TargetName="Face" Property="BorderBrush" Value="{DynamicResource LitEdge}"/>
                <Setter TargetName="Glow" Property="Opacity" Value="0.7"/>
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
      <Style.Triggers>
        <Trigger Property="Tag" Value="On"><Setter Property="Foreground" Value="{DynamicResource LitText}"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="CloseMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource CloseInk}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
      <Setter Property="BorderThickness" Value="3"/>
      <Setter Property="Height" Value="66"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Glow" Margin="4,3" BorderBrush="{DynamicResource LitEdge}" BorderThickness="5" CornerRadius="10" Opacity="0"><Border.Effect><BlurEffect Radius="12"/></Border.Effect></Border>
              <Border x:Name="Face" Margin="4,3" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Shade" Margin="4,3" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="4,3"/>
            </Grid>
            <ControlTemplate.Triggers>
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
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="5" Margin="0,0"/>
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
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="32"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="3" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="3" Margin="0,0"/>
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
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="3" BorderThickness="2"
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
            <Border x:Name="Row" Background="Transparent" CornerRadius="3" Padding="10,6" Margin="5,0">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsHighlighted" Value="True">
                <Setter TargetName="Row" Property="Background" Value="{DynamicResource Fill}"/>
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
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="3">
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
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="3" Padding="0,8"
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
            <Border Background="{DynamicResource Panel}" CornerRadius="8" Padding="14,8,8,8">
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Edge}" BorderThickness="6" CornerRadius="26"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Grid Margin="14,0,14,10">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent" Height="52" Margin="0">
        <StackPanel x:Name="HomeTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0">
          <TextBlock Text="RACE MODE" FontFamily="{DynamicResource HeadFont}" FontSize="26" Foreground="{DynamicResource Head}" VerticalAlignment="Center" FontStyle="Italic"/>
          <TextBlock Text="5.5.1" FontSize="13" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,6,0,0"/>
        </StackPanel>
        <StackPanel x:Name="SetupTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0" Visibility="Collapsed">
          <TextBlock Text="SETUP" FontFamily="{DynamicResource HeadFont}" FontSize="26" FontStyle="Italic" Foreground="{DynamicResource Head}" VerticalAlignment="Center"/>
          <TextBlock x:Name="SetupIntro" FontSize="13.5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,7,0,0" Visibility="{Binding Visibility, ElementName=SetupPage}"/>
        </StackPanel>
        <Border Background="Transparent" Padding="0" HorizontalAlignment="Right" VerticalAlignment="Center">
          <StackPanel Orientation="Horizontal">
            <Button x:Name="UpdateButton" Style="{StaticResource Primary}" Height="30" FontSize="13" Margin="0,0,12,0" Visibility="Collapsed"/>
            <TextBlock x:Name="StyleLabel" Text="Style" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,8,0"/>
            <Button x:Name="StylePick" Style="{StaticResource Pill}" Height="30" FontSize="13" Padding="10,0" Margin="0,0,10,0" VerticalAlignment="Center"
                    ToolTip="See every style and pick one"/>
            <Button x:Name="OptionsButton" Style="{StaticResource Pill}" Content="Options" Height="30" FontSize="13" Padding="14,0" Margin="0,0,10,0" VerticalAlignment="Center"
                    ToolTip="Colors, updates and closing" Visibility="{Binding Visibility, ElementName=SetupPage}"/>
            <Button x:Name="MinButton" Style="{StaticResource Chrome}" Content="&#x2013;" ToolTip="Minimize"/>
            <Button x:Name="CloseButton" Style="{StaticResource Chrome}" Content="&#x2715;" ToolTip="Close"/>
          </StackPanel>
        </Border>
      </Grid>

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.ColumnDefinitions><ColumnDefinition Width="296"/><ColumnDefinition Width="10"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

        <!-- The modes -->
        <DockPanel x:Name="Cards" Margin="-4,-3,-4,-3">
          <Button x:Name="CloseCard" DockPanel.Dock="Bottom" Style="{StaticResource CloseMode}" Margin="0,4,0,0"
                  ToolTip="Closes your racing apps when you are done for the day">
            <Grid Margin="18,0,12,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M20 4V16M13.5 8.5A11 11 0 1 0 26.5 8.5" Stroke="{DynamicResource CloseEdge}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="CLOSE ALL APPS" FontSize="16" FontWeight="Bold"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" DockPanel.Dock="Bottom" Style="{StaticResource SwitchMode}" Margin="0,8,0,0"
                  ToolTip="Closes your apps, then goes back to your main monitor">
            <Grid Margin="18,0,12,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M7 11H31M25 5L31 11L25 17M33 24H9M15 18L9 24L15 30" Stroke="{DynamicResource Lime}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="BACK TO NORMAL SCREEN" FontSize="14" FontWeight="Bold"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="QuietCard" DockPanel.Dock="Bottom" Style="{StaticResource QuietMode}" Margin="0,8,0,0"
                  ToolTip="Closes background programs and turns on Do Not Disturb. Goes off again with Close All Apps, or when you change mode. Right-click to choose what it closes.">
            <Grid Margin="18,0,18,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M10 25H30L27.5 21V14A7.5 7.5 0 0 0 12.5 14V21ZM17.5 28.5A2.6 2.6 0 0 0 22.5 28.5M6 4L34 31" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,8,0"><TextBlock Text="QUIET PC" FontSize="14" FontWeight="Bold"/></Viewbox>
              <TextBlock x:Name="QuietState" Grid.Column="2" Text="Off" FontSize="14" FontWeight="Bold" VerticalAlignment="Center"/>
            </Grid>
          </Button>
          <ScrollViewer x:Name="ModeScroll" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Focusable="False">
            <StackPanel>
              <StackPanel x:Name="ModeList"/>
              <Button x:Name="NewCard" Style="{StaticResource NewMode}" Margin="0"
                      ToolTip="Make a mode of your own, with its own screen, sim and apps">
                <Grid Margin="18,0,12,0">
                  <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                  <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M20 7V27M10 17H30" Stroke="{DynamicResource Lime}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
                  <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="NEW MODE" FontSize="14.5" FontWeight="Bold"/></Viewbox>
                </Grid>
              </Button>
            </StackPanel>
          </ScrollViewer>
        </DockPanel>

        <!-- Your apps -->
        <Border x:Name="LogPanel" Grid.Column="2" Background="{DynamicResource Board}" BorderBrush="{DynamicResource CardEdge}" BorderThickness="3" CornerRadius="12" Padding="14,12,14,13">
          <DockPanel>
            <Border DockPanel.Dock="Top" Background="{DynamicResource Extra2}" CornerRadius="6" Padding="14,7" Margin="0,0,0,10">
              <DockPanel LastChildFill="False">
                <Viewbox Height="34" DockPanel.Dock="Left"><Canvas x:Name="HomeBars" Width="214" Height="52"><Rectangle Canvas.Left="0.0" Canvas.Top="40.0" Width="6.7" Height="12.0" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="9.7" Canvas.Top="33.6" Width="6.7" Height="18.4" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="19.5" Canvas.Top="30.2" Width="6.7" Height="21.8" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="29.2" Canvas.Top="27.6" Width="6.7" Height="24.4" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="38.9" Canvas.Top="25.2" Width="6.7" Height="26.8" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="48.6" Canvas.Top="23.1" Width="6.7" Height="28.9" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="58.4" Canvas.Top="21.1" Width="6.7" Height="30.9" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="68.1" Canvas.Top="19.3" Width="6.7" Height="32.7" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="77.8" Canvas.Top="17.6" Width="6.7" Height="34.4" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="87.5" Canvas.Top="15.9" Width="6.7" Height="36.1" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="97.3" Canvas.Top="14.4" Width="6.7" Height="37.6" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="107.0" Canvas.Top="12.9" Width="6.7" Height="39.1" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="116.7" Canvas.Top="11.4" Width="6.7" Height="40.6" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="126.5" Canvas.Top="10.0" Width="6.7" Height="42.0" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="136.2" Canvas.Top="8.6" Width="6.7" Height="43.4" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="145.9" Canvas.Top="7.3" Width="6.7" Height="44.7" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="155.6" Canvas.Top="6.0" Width="6.7" Height="46.0" Fill="{DynamicResource VrAccent}" Opacity="0.13"/><Rectangle Canvas.Left="165.4" Canvas.Top="4.8" Width="6.7" Height="47.2" Fill="{DynamicResource Extra}" Opacity="0.13"/><Rectangle Canvas.Left="175.1" Canvas.Top="3.5" Width="6.7" Height="48.5" Fill="{DynamicResource Extra}" Opacity="0.13"/><Rectangle Canvas.Left="184.8" Canvas.Top="2.3" Width="6.7" Height="49.7" Fill="{DynamicResource Extra}" Opacity="0.13"/><Rectangle Canvas.Left="194.5" Canvas.Top="1.2" Width="6.7" Height="50.8" Fill="{DynamicResource Extra}" Opacity="0.13"/><Rectangle Canvas.Left="204.3" Canvas.Top="0.0" Width="6.7" Height="52.0" Fill="{DynamicResource Extra}" Opacity="0.13"/></Canvas></Viewbox>
                <TextBlock Text="Hz" DockPanel.Dock="Right" FontSize="13" FontWeight="Bold" Foreground="{DynamicResource VrAccent}" VerticalAlignment="Bottom" Margin="8,0,0,0"/>
                <Viewbox Height="36" DockPanel.Dock="Right"><Grid Margin="0,0,8,0"><Grid.RenderTransform><SkewTransform AngleX="-7"/></Grid.RenderTransform><Canvas x:Name="HomeDigits" Width="114" Height="59"><Polygon Canvas.Left="0" Points="6,0 30,0 26,5 10,5" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="31,1 31,28 26,25 26,6" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="31,31 31,58 26,53 26,34" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="6,59 30,59 26,54 10,54" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="5,31 10,34 10,53 5,58" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="5,1 10,6 10,25 5,28" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="0" Points="7,29.5 11,27 25,27 29,29.5 25,32 11,32" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="6,0 30,0 26,5 10,5" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="31,1 31,28 26,25 26,6" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="31,31 31,58 26,53 26,34" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="6,59 30,59 26,54 10,54" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="5,31 10,34 10,53 5,58" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="5,1 10,6 10,25 5,28" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="38" Points="7,29.5 11,27 25,27 29,29.5 25,32 11,32" Fill="{DynamicResource VrAccent}" Opacity="1"/><Polygon Canvas.Left="76" Points="6,0 30,0 26,5 10,5" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="31,1 31,28 26,25 26,6" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="31,31 31,58 26,53 26,34" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="6,59 30,59 26,54 10,54" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="5,31 10,34 10,53 5,58" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="5,1 10,6 10,25 5,28" Fill="{DynamicResource VrAccent}" Opacity="0.1"/><Polygon Canvas.Left="76" Points="7,29.5 11,27 25,27 29,29.5 25,32 11,32" Fill="{DynamicResource VrAccent}" Opacity="1"/></Canvas></Grid></Viewbox>
              </DockPanel>
            </Border>
            <DockPanel DockPanel.Dock="Top" Margin="0,0,0,9">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0,0,0">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On" Height="32" Padding="13,0"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Height="32" Padding="13,0" Margin="6,0,0,0"/>
              </StackPanel>
              <StackPanel VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="StatusText" Text="Pick a mode" FontFamily="{DynamicResource HeadFont}" FontSize="17" Foreground="{DynamicResource StatusInk}"/></Viewbox>
                <TextBlock x:Name="StatusDetail" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
              </StackPanel>
            </DockPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" Margin="0,0,0,8" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <DockPanel x:Name="Tools" DockPanel.Dock="Bottom" Margin="0,12,0,0" LastChildFill="False">
              <Button x:Name="CheckButton" Style="{StaticResource Pill}" Content="Check apps" Height="40" FontSize="13" Padding="11,0" ToolTip="Looks for every app and tells you what is running. Changes nothing."/>
              <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Content="Desktop shortcuts" Height="40" FontSize="13" Padding="11,0" Margin="7,0,0,0" ToolTip="Puts an icon on your desktop for every mode"/>
              <Button x:Name="ReportButton" Style="{StaticResource Pill}" Content="Report a problem" Height="40" FontSize="13" Padding="11,0" Margin="7,0,0,0"/>
              <Button x:Name="SetupButton" Style="{StaticResource Primary}" Content="Setup" Height="40" FontSize="14" Padding="20,0" DockPanel.Dock="Right"/>
            </DockPanel>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="-1,-1,-1,0">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="2" VerticalAlignment="Top" Margin="1,1,-6,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="2,4,10,0"/>
                  <TextBlock x:Name="QuietNote" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,4,10,4" Visibility="Collapsed"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="4">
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
      </Grid>

      <!-- Setup -->
      <Grid x:Name="SetupPage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <ScrollViewer x:Name="TabScroll" VerticalScrollBarVisibility="Auto" MaxHeight="80" Margin="0,0,0,4">
          <WrapPanel x:Name="ModeTabs" Margin="0,0,-6,0"/>
        </ScrollViewer>
        <TextBlock x:Name="SetupWelcome" Grid.Row="1" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="6,0,6,8" Visibility="Collapsed"/>

        <Grid Grid.Row="2">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="10"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Border x:Name="ModePanel" Background="{DynamicResource Panel}" CornerRadius="8" Padding="18,9,18,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="62"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Grid.ColumnSpan="2" Margin="0,0,0,5">
                <CheckBox x:Name="HeadsetBox" Style="{StaticResource Tick}" Content="Uses a VR headset" DockPanel.Dock="Right" VerticalAlignment="Center"
                          ToolTip="With this on, your headset apps stay open in this mode. Without it, they are closed."/>
                <TextBlock Text="This mode" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              </DockPanel>
              <TextBlock Text="Name" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <Border Grid.Row="1" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="3" Height="30" Padding="12,0" Margin="0,2">
                <TextBox x:Name="ModeNameBox" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="22"/>
              </Border>
              <TextBlock Text="Icon" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <UniformGrid x:Name="IconList" Grid.Row="2" Grid.Column="1" Rows="1" Margin="0,3,-4,3"/>
              <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="ModeSim" Grid.Row="3" Grid.Column="1"/>
              <CheckBox x:Name="SimStart" Style="{StaticResource Tick}" Grid.Row="4" Grid.Column="1" Content="Start the sim too, after your apps" HorizontalAlignment="Left" Margin="2,5,0,2"/>
              <TextBlock x:Name="ModeSimHint" Visibility="Collapsed"/>
            </Grid>
          </Border>
          <Border x:Name="ScreenPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="8" Padding="18,9,18,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="100"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Grid.ColumnSpan="2" Margin="0,0,0,5">
                <Button x:Name="NumbersButton" Style="{StaticResource Pill}" Content="Show screen numbers" DockPanel.Dock="Right" Height="24" FontSize="11.5" Padding="11,0" VerticalAlignment="Center"/>
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" Margin="0,0,10,0"><TextBlock x:Name="ScreenTitle" Text="Screen settings" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/></Viewbox>
              </DockPanel>
              <TextBlock FontSize="12" Text="Resolution and&#x0a;refresh rate" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="ModeScreen" Grid.Row="1" Grid.Column="1"/>
              <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <ComboBox x:Name="ModeScale" Grid.Row="2" Grid.Column="1"/>
              <TextBlock x:Name="ScreensLabel" Text="Screens" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <UniformGrid x:Name="ModeScreens" Grid.Row="3" Grid.Column="1" Rows="1" Columns="4" Margin="0,3,-5,1"/>
              <Grid Grid.Row="4" Grid.ColumnSpan="2" Margin="0,4,0,0">
                <Grid.ColumnDefinitions><ColumnDefinition Width="3*"/><ColumnDefinition Width="7"/><ColumnDefinition Width="4*"/></Grid.ColumnDefinitions>
                <Button x:Name="UseNowButton" Style="{StaticResource Pill}" Height="32" FontSize="13" Padding="9,0"
                        ToolTip="Fills in the resolution, refresh rate and scaling your screen has at this moment">
                  <Viewbox StretchDirection="DownOnly"><TextBlock Text="Use my screen as it is now"/></Viewbox>
                </Button>
                <Button x:Name="TriplesButton" Grid.Column="2" Style="{StaticResource Pill}" BorderThickness="1.5" Height="32" FontSize="13" Padding="9,0">
                  <Viewbox StretchDirection="DownOnly">
                    <StackPanel Orientation="Horizontal">
                      <Path Data="M7,0 H17 V9 H7 Z M5.5,0 L0,-2.5 V11.5 L5.5,9 M18.5,0 L24,-2.5 V11.5 L18.5,9" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.6" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Margin="1,3,7,1" VerticalAlignment="Center"/>
                      <TextBlock Text="Configure triples" VerticalAlignment="Center"/>
                    </StackPanel>
                  </Viewbox>
                </Button>
              </Grid>
              <TextBlock x:Name="ScreenNoteText" Grid.Row="5" Grid.ColumnSpan="2" Foreground="{DynamicResource Soft}" FontSize="11" TextWrapping="Wrap" MinHeight="16" Margin="0,2,0,0"/>
            </Grid>
          </Border>
        </Grid>

        <StackPanel Grid.Row="3">
        <Border x:Name="SoundPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" CornerRadius="8" Padding="18,6,12,6">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock Text="Sound" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}" VerticalAlignment="Center" Margin="0,0,20,0"/>
            <TextBlock Text="Speakers" Grid.Column="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,10,0"/>
            <ComboBox x:Name="SoundOut" Grid.Column="2"/>
            <TextBlock Text="Microphone" Grid.Column="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="18,0,10,0"/>
            <ComboBox x:Name="SoundIn" Grid.Column="4"/>
          </Grid>
        </Border>
        <Border x:Name="QuietPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" CornerRadius="8" Padding="18,7,12,7">
          <DockPanel LastChildFill="False">
            <TextBlock Text="Quiet PC" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}" VerticalAlignment="Center" DockPanel.Dock="Left"/>
            <CheckBox x:Name="QuietAuto" Style="{StaticResource Tick}" Content="Turn on Quiet PC with this mode" DockPanel.Dock="Left" VerticalAlignment="Center" Margin="20,1,0,0"
                      ToolTip="Closes background programs and turns on Do Not Disturb when this mode starts. Close All Apps puts everything back."/>
            <Button x:Name="QuietButton" Style="{StaticResource Pill}" Content="Choose what it closes" DockPanel.Dock="Right" Height="30" FontSize="12.5" Padding="14,0" VerticalAlignment="Center"
                    ToolTip="See what was found on this PC, and pick what Quiet PC may close"/>
          </DockPanel>
        </Border>
        </StackPanel>

        <DockPanel Grid.Row="4" Margin="0,10,0,6" LastChildFill="False">
          <TextBlock Text="Your apps" FontSize="20" Foreground="{DynamicResource Text}" VerticalAlignment="Center" Margin="10,0,0,0"/>
          <Button x:Name="AddButton" Style="{StaticResource Pill}" Content="+  Add app" DockPanel.Dock="Right" Padding="16,0"/>
          <Button x:Name="FindButton" Style="{StaticResource Pill}" Content="Find installed apps" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0"/>
          <Button x:Name="HelpButton" Style="{StaticResource Pill}" Content="Can't find one?" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0"/>
          <Button x:Name="ProfilesButton" Style="{StaticResource Pill}" Content="App profiles" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0" Visibility="Collapsed"
                  ToolTip="Pick which profile an app loads in this mode"/>
        </DockPanel>

        <Grid x:Name="AppHead" Grid.Row="5" Margin="18,0,26,4">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/><ColumnDefinition Width="116"/><ColumnDefinition Width="100"/><ColumnDefinition Width="80"/>
            <ColumnDefinition Width="104"/><ColumnDefinition Width="0"/><ColumnDefinition Width="32"/>
          </Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="Open in this mode" Grid.Column="1" Foreground="{DynamicResource Lime}" FontSize="12" FontWeight="SemiBold" HorizontalAlignment="Center"/>
          <TextBlock Text="Close on switch" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Close All" Grid.Column="3" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock Text="Start minimized" Grid.Column="4" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
          <TextBlock x:Name="OpensHead" Text="Opens on" Grid.Column="5" Foreground="{DynamicResource Soft}" FontSize="12" HorizontalAlignment="Center"/>
        </Grid>

        <ScrollViewer x:Name="AppScroll" Grid.Row="6" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="AppList"/>
        </ScrollViewer>

        <DockPanel Grid.Row="7" Margin="0,10,0,0" LastChildFill="False">
          <Button x:Name="CopyModeButton" Style="{StaticResource Pill}" Content="Copy this mode" Height="42" ToolTip="Makes a new mode that starts the same as this one"/>
          <Button x:Name="DeleteModeButton" Style="{StaticResource Pill}" Content="Delete this mode" Height="42" Margin="8,0,0,0" ToolTip="Gone once you press Save. Its desktop icon goes too."/>
          <Button x:Name="MoveUpButton" Style="{StaticResource Pill}" Content="&#xE76B;" FontFamily="Segoe MDL2 Assets" FontSize="12" Height="42" Padding="14,0" Margin="8,0,0,0" ToolTip="Move this mode up on the main screen"/>
          <Button x:Name="MoveDownButton" Style="{StaticResource Pill}" Content="&#xE76C;" FontFamily="Segoe MDL2 Assets" FontSize="12" Height="42" Padding="14,0" Margin="6,0,0,0" ToolTip="Move this mode down on the main screen"/>
          <Button x:Name="SaveButton" Style="{StaticResource Primary}" Content="Save" Height="42" Width="130" DockPanel.Dock="Right"/>
          <Button x:Name="CancelButton" Style="{StaticResource Pill}" Content="Cancel" Height="42" Padding="22,0" DockPanel.Dock="Right" Margin="0,0,8,0"/>
        </DockPanel>
      </Grid>

      <!-- What holds for every mode -->
      <Grid x:Name="OptionsPage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <TextBlock Text="Options for every mode" FontSize="24" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="10,0,10,12"/>
        <Border x:Name="OptionsPanel" Grid.Row="1" VerticalAlignment="Top" Background="{DynamicResource Panel}" CornerRadius="8" Padding="20,14">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="30"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <StackPanel>
              <TextBlock Text="Colors" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              <WrapPanel Margin="0,7,0,20">
                <CheckBox x:Name="LightBox" Style="{StaticResource Tick}" Content="Light mode" Margin="0,0,26,0"/>
                <CheckBox x:Name="MatchBox" Style="{StaticResource Tick}" Content="Match Windows" ToolTip="Switch between light and dark automatically, following the Windows app color setting"/>
              </WrapPanel>
              <TextBlock Text="Your main monitor" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              <ComboBox x:Name="NormalPick" Margin="0,7,0,0"/>
              <Grid Margin="0,6,0,0">
                <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="140"/></Grid.ColumnDefinitions>
                <ComboBox x:Name="NormalScreen"/>
                <ComboBox x:Name="NormalScale" Grid.Column="1" Margin="6,0,0,0"/>
              </Grid>
              <Button x:Name="NormalNow" Style="{StaticResource Pill}" Content="Use my screen as it is now" HorizontalAlignment="Left" Height="32" FontSize="13" Padding="14,0" Margin="0,8,0,0"/>
              <CheckBox x:Name="NormalSides" Style="{StaticResource Tick}" Content="Turn the side screens off" HorizontalAlignment="Left" Margin="0,8,0,0"/>
              <TextBlock Text="Back to normal screen closes your apps, then puts this screen back, with your Windows default sound." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,6,0,20"/>
              <TextBlock Text="Race Mode in VR" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="0,0,0,7"/>
              <Button x:Name="VrKeyButton" Style="{StaticResource Pill}" MinWidth="190" HorizontalAlignment="Left" Height="34" Padding="10,0" VerticalAlignment="Center" ToolTip="Click, then press the keys you want"/>
              <TextBlock x:Name="VrKeyNote" ToolTip="Your button box, wheel, dash or Stream Deck:&#x0a;1. Pick keys here. F13 to F24 are on no keyboard, so nothing else uses them.&#x0a;2. In its own software, or with SimHub's keyboard emulator, let a button send the same keys.&#x0a;3. On a Stream Deck you can also open the Race Mode in VR desktop icon instead.&#x0a;4. Press Done, then Save. SteamVR has to be running when you press the button." ToolTipService.ShowDuration="60000" Background="Transparent" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,6,0,0"/>
              <TextBlock Text="Updates" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="0,20,0,0"/>
              <CheckBox x:Name="UpdateBox" Style="{StaticResource Tick}" Content="Check for new versions" Margin="0,7,0,2" ToolTip="Asks GitHub for the newest Race Mode release each time it opens"/>
            </StackPanel>
            <StackPanel Grid.Column="2">
              <TextBlock Text="Closing and switching" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              <CheckBox x:Name="AiBox" Style="{StaticResource Tick}" Content="Close AI apps" Margin="0,7,0,0" ToolTip="When you change mode, and on Close All. Closes Claude, ChatGPT, Gemini, Copilot, Perplexity, Ollama, LM Studio and Jan"/>
              <CheckBox x:Name="VrBox" Style="{StaticResource Tick}" Content="Close VR apps in modes without a headset" Margin="0,8,0,0" ToolTip="Also on Close All. Closes Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link, Virtual Desktop, PICO Connect, VIVE, Varjo and ALVR"/>
              <TextBlock Text="Closed apps are force closed. Save your work first." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,8,0,20"/>
              <TextBlock Text="Separate graphics for VR and monitor" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              <UniformGrid Columns="2" Margin="0,1,0,0">
                <CheckBox x:Name="LmuBox" Style="{StaticResource Tick}" Content="Le Mans Ultimate" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxAc" Style="{StaticResource Tick}" Content="Assetto Corsa" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxAcc" Style="{StaticResource Tick}" Content="AC Competizione" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxR3e" Style="{StaticResource Tick}" Content="RaceRoom" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
              </UniformGrid>
              <TextBlock Text="iRacing and Automobilista 2 already keep them apart themselves." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,8,0,20"/>
              <TextBlock Text="Backup and share" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              <WrapPanel Margin="0,8,0,0">
                <Button x:Name="BackupButton" Style="{StaticResource Pill}" Content="Save a backup" Height="34" Padding="16,0" Margin="0,0,8,6"/>
                <Button x:Name="RestoreButton" Style="{StaticResource Pill}" Content="Load a file" Height="34" Padding="16,0" Margin="0,0,8,6"/>
                <Button x:Name="ShareButton" Style="{StaticResource Pill}" Content="Share a mode" Height="34" Padding="16,0" Margin="0,0,0,6"/>
              </WrapPanel>
              <TextBlock Text="A shared mode leaves out your name and folders. The other PC finds its own apps." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,2,0,0"/>
            </StackPanel>
          </Grid>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
          <TextBlock Text="Press Done, then Save." Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,0,0,0"/>
          <Button x:Name="OptionsDoneButton" Style="{StaticResource Primary}" Content="Done" Width="140" DockPanel.Dock="Right"/>
        </DockPanel>
      </Grid>

      <!-- What Quiet PC may close -->
      <Grid x:Name="QuietPage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Margin="10,0,10,6">
          <TextBlock Text="Quiet PC" FontSize="24" FontWeight="Medium" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Turn it on yourself, or tick it for a mode in Setup. It closes what is switched on here, and opens it again with Close All Apps, when you change mode or when you turn it off. Your racing apps are never touched."/>
          <CheckBox x:Name="QuietNotify" Style="{StaticResource Tick}" Content="Also turn on Do Not Disturb, so no pop-ups show" Margin="0,10,0,2" HorizontalAlignment="Left"/>
        </StackPanel>
        <ScrollViewer x:Name="QuietScroll" Grid.Row="1" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="QuietList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="QuietAddButton" Style="{StaticResource Pill}" Content="+  Add another program" Height="42" Padding="20,0"/>
          <Button x:Name="QuietDoneButton" Style="{StaticResource Primary}" Content="Done" Height="42" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="QuietBackButton" Style="{StaticResource Pill}" Content="Cancel" Height="42" Padding="22,0" DockPanel.Dock="Right" Margin="0,0,8,0"/>
        </DockPanel>
      </Grid>

      <!-- Profiles per mode -->
      <Grid x:Name="ProfilePage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="10,0,10,12">
          <TextBlock x:Name="ProfileTitle" Text="App profiles" FontSize="24" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Optional. Pick what each app loads in this mode. Type names exactly as the app shows them, or leave a box empty to change nothing. It applies to apps that open in this mode; keep Close on switch ticked so they restart with it."/>
        </StackPanel>
        <Grid Grid.Row="1" Margin="18,0,28,4">
          <Grid.ColumnDefinitions><ColumnDefinition Width="280"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="Loads in this mode" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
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
      <Grid x:Name="AdminPage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <TextBlock x:Name="AdminTitle" FontSize="24" Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="10,0,10,12"/>
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="8" Padding="20,16">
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
      <Grid x:Name="FindPage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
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
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="3" Height="40" Padding="18,0" Margin="0,0,0,10">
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
      <Grid x:Name="StylePage" TextElement.FontFamily="Segoe UI" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <DockPanel Margin="10,0,10,8">
          <Button x:Name="StyleBackButton" Style="{StaticResource Pill}" Content="Back" Width="120" DockPanel.Dock="Right" VerticalAlignment="Center"/>
          <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
            <TextBlock Text="Choose a style" FontSize="22" Foreground="{DynamicResource Lime}"/>
            <TextBlock Text="Click a picture to switch. Race Mode reopens in that style and works the same in every one."
                       Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap"/>
            <TextBlock Text="Your Race Mode icons on the desktop, the taskbar and in Start change by themselves as soon as it reopens. Does Windows still show an old one? Sign out of Windows and back in."
                       Foreground="{DynamicResource Text}" FontSize="12.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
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

# One mode on the main screen.
$ModeXaml = @'
<Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Margin="0,0,0,4">
  <Grid Margin="16,0,12,0">
    <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Viewbox Grid.Column="0" Width="41" Height="29" VerticalAlignment="Center">
      <Canvas Width="48" Height="34">
        <Path x:Name="Icon" StrokeThickness="2.8" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource MonAccent}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource LitSim}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
        <Path x:Name="IconFine" StrokeThickness="2.2" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource MonAccent}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource LitSim}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
      </Canvas>
    </Viewbox>
    <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="12,0,0,0">
      <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="Title" FontWeight="Bold"><TextBlock.Style><Style TargetType="TextBlock"><Setter Property="FontSize" Value="16"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="FontSize" Value="19"/></DataTrigger></Style.Triggers></Style></TextBlock.Style></TextBlock></Viewbox>
      <TextBlock x:Name="Badge" Text="Last used" FontSize="12" Foreground="{DynamicResource LitSim}" Margin="0,1,0,0" Visibility="Collapsed"/>
    </StackPanel>
  </Grid>
</Button>
'@

# One line in the app list.
$RowXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Height="34" Margin="0,0,6,4" Padding="18,0,10,0">
  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="*"/><ColumnDefinition Width="116"/><ColumnDefinition Width="100"/><ColumnDefinition Width="80"/>
      <ColumnDefinition Width="104"/><ColumnDefinition Width="0"/><ColumnDefinition Width="32"/>
    </Grid.ColumnDefinitions>
    <TextBox x:Name="AppName" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}"
             FontSize="14" VerticalAlignment="Center" Margin="-2,0,8,0"/>
    <CheckBox x:Name="Open" Grid.Column="1"/>
    <CheckBox x:Name="Switch" Grid.Column="2"/>
    <CheckBox x:Name="All" Grid.Column="3"/>
    <ComboBox x:Name="Min" Grid.Column="4" Height="28" FontSize="12" Margin="2,0" VerticalAlignment="Center"/>
    <ComboBox x:Name="OpensOn" Grid.Column="5" Height="28" FontSize="12" Margin="2,0" VerticalAlignment="Center"
              ToolTip="Which screen this app&apos;s window moves to when Race Mode opens it. If that screen is off, the main screen is used."/>
    <Button x:Name="Remove" Grid.Column="6" Content="&#x2715;" ToolTip="Remove from the list" HorizontalAlignment="Right"/>
  </Grid>
</Border>
'@

# One line on the "App profiles" screen. A box to type in, or a list where there are fixed choices.
$FieldXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="280"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="ValueFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="3" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="ValueText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="ValuePick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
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

# One program on the Quiet PC screen.
$PickXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="4" Margin="0,0,6,5" Padding="18,8,10,8">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
      <TextBlock x:Name="PickName" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="PickNote" Foreground="{DynamicResource Soft}" FontSize="11" TextWrapping="Wrap" Margin="0,2,0,0"/>
    </StackPanel>
    <CheckBox x:Name="Pick" Grid.Column="1" VerticalAlignment="Center" Margin="0,0,8,0"/>
  </Grid>
</Border>
'@

# One app on the main screen.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource TileBg}" BorderBrush="{DynamicResource TileEdge}" BorderThickness="2"
        CornerRadius="4" Height="42" Margin="0,0,7,7" Padding="14,0,8,0">
  <DockPanel>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <Border x:Name="Lamp" DockPanel.Dock="Left" Width="18" Height="9" CornerRadius="1" Background="{DynamicResource LampOff}" VerticalAlignment="Center" Margin="0,0,10,0"/>
    <TextBlock x:Name="TileName" Foreground="{DynamicResource Text}" FontSize="14" FontWeight="SemiBold" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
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
            $script:Window.FontFamily = New-Object System.Windows.Media.FontFamily($base, './#Anonymous Pro, Segoe UI')
            # .psobject.BaseObject: a resource list would otherwise keep PowerShell's wrapper, which WPF rejects.
            $script:Window.Resources['HeadFont'] = (New-Object System.Windows.Media.FontFamily($base, './#Archivo Black, Segoe UI')).psobject.BaseObject
        }
    } catch { }
}

# ---------------- modes on the main screen ----------------

# Run once for each mode, when its button is made.
function Initialize-Mode($card, [int]$Index) { }

# Run when a mode becomes the one in use, or no longer is. The button itself follows its Tag.
function Set-ModeLook($card, [string]$Id, [bool]$On) { }

# The bars and digits above your apps show how often the screen is drawn in the mode in use.
function Set-HomeLook([string]$Id) {
    $Hz = Get-ModeHz $Id
    $bars = @($script:Window.FindName('HomeBars').Children)
    $lit = [int][Math]::Round([Math]::Min($Hz, 240) / 240 * $bars.Count, [MidpointRounding]::AwayFromZero)
    for ($i = 0; $i -lt $bars.Count; $i++) { $bars[$i].Opacity = $(if ($i -lt $lit) { 1 } else { 0.13 }) }
    $shapes = @{ '0' = 'abcdef'; '1' = 'bc'; '2' = 'abged'; '3' = 'abgcd'; '4' = 'fgbc'; '5' = 'afgcd'; '6' = 'afgedc'
                 '7' = 'abc'; '8' = 'abcdefg'; '9' = 'abfgcd'; '-' = 'g'; ' ' = '' }
    $text = ' --'
    if ($Hz) { $text = "$([Math]::Min($Hz, 999))".PadLeft(3) }
    $parts = @($script:Window.FindName('HomeDigits').Children)
    for ($d = 0; $d -lt 3; $d++) {
        for ($s = 0; $s -lt 7; $s++) {
            $on = $shapes["$($text[$d])"].Contains("$('abcdefg'[$s])")
            $parts[$d * 7 + $s].Opacity = $(if ($on) { 1 } else { 0.1 })
        }
    }
}

# Buttons that are not in this file.
function Initialize-Button($button) { }

# The mode tabs and pictures in Setup.
function Initialize-Tab($Tab) { }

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
}

function Set-TileLook($tile, [bool]$running) {
    $tile.SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'RunBg' } else { 'TileBg' }))
    $tile.SetResourceReference([System.Windows.Controls.Border]::BorderBrushProperty, $(if ($running) { 'RunEdge' } else { 'TileEdge' }))
    $tile.FindName('TileName').SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($running) { 'RunText' } else { 'OffText' }))
    $tile.FindName('Lamp').SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'Lamp' } else { 'LampOff' }))
    foreach ($name in 'Go', 'Stop') {
        $tile.FindName($name).SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($running) { 'RunText' } else { 'Soft' }))
    }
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
