# Race Mode style "Tachometer": three big rev counters on carbon weave.
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Tachometer 4.8.3'   # ends the names of this style's desktop icons
$PinLogHeight = 0               # the log takes what the pin steps leave
$LitWidth = 0                   # how much wider the last used card is; 0 = cards do not change width
$LightLit = ' Light'            # picture for the lit card in light mode
$DarkLit = ' Lit'               # picture for the lit card in dark mode

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <DrawingBrush x:Key="Back" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute"><DrawingBrush.Drawing><DrawingGroup><GeometryDrawing Brush="#FF121316" Geometry="M0,0H6V6H0Z"/><GeometryDrawing Brush="#0AFFFFFF" Geometry="M0,0H3V3H0Z"/><GeometryDrawing Brush="#4D000000" Geometry="M3,3H6V6H3Z"/></DrawingGroup></DrawingBrush.Drawing></DrawingBrush>
  <SolidColorBrush x:Key="Edge" Color="#FF343942"/>
  <SolidColorBrush x:Key="Panel" Color="#FF1B1D22"/>
  <SolidColorBrush x:Key="Field" Color="#FF22252B"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF121316"/>
  <SolidColorBrush x:Key="Line" Color="#FF343942"/>
  <SolidColorBrush x:Key="Text" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="Soft" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="Ink" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="Lime" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="Fill" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="Track" Color="#FF343942"/>
  <SolidColorBrush x:Key="Knob" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF343942"/>
  <SolidColorBrush x:Key="LogText" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="CloseFill" Color="#00000000"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="Head" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="CardBg" Color="#00000000"/>
  <SolidColorBrush x:Key="CardEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="LitBg" Color="#00000000"/>
  <SolidColorBrush x:Key="LitEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="LitText" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="LitSim" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFFF4B40"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="TileBg" Color="#FF1B1D22"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF343942"/>
  <SolidColorBrush x:Key="RunBg" Color="#FF1B1D22"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FF343942"/>
  <SolidColorBrush x:Key="RunText" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="OffText" Color="#FFA3AAB5"/>
  <SolidColorBrush x:Key="Lamp" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF34383F"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FF22252B"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF454A53"/>
  <SolidColorBrush x:Key="BtnText" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="MainBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="MainText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="TabBg" Color="#FF22252B"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FF454A53"/>
  <SolidColorBrush x:Key="TabText" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFF2F4F7"/>
  <SolidColorBrush x:Key="Extra" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="Extra2" Color="#FF121316"/>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <DrawingBrush x:Key="Back" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute"><DrawingBrush.Drawing><DrawingGroup><GeometryDrawing Brush="#FFE9EAEC" Geometry="M0,0H6V6H0Z"/><GeometryDrawing Brush="#99FFFFFF" Geometry="M0,0H3V3H0Z"/><GeometryDrawing Brush="#14000000" Geometry="M3,3H6V6H3Z"/></DrawingGroup></DrawingBrush.Drawing></DrawingBrush>
  <SolidColorBrush x:Key="Edge" Color="#FFA9AEB7"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Field" Color="#FFF0F1F3"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Line" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="Text" Color="#FF14161A"/>
  <SolidColorBrush x:Key="Soft" Color="#FF535A66"/>
  <SolidColorBrush x:Key="Ink" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="Lime" Color="#FFA84F00"/>
  <SolidColorBrush x:Key="Fill" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="Track" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="Knob" Color="#FF535A66"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="LogText" Color="#FF14161A"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF535A66"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF535A66"/>
  <SolidColorBrush x:Key="CloseFill" Color="#00000000"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF14161A"/>
  <SolidColorBrush x:Key="Head" Color="#FF14161A"/>
  <SolidColorBrush x:Key="CardBg" Color="#00000000"/>
  <SolidColorBrush x:Key="CardEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="LitBg" Color="#00000000"/>
  <SolidColorBrush x:Key="LitEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="LitText" Color="#FF14161A"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF535A66"/>
  <SolidColorBrush x:Key="LitSim" Color="#FFA84F00"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFE0281C"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFA84F00"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFA84F00"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFA84F00"/>
  <SolidColorBrush x:Key="TileBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="RunBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="RunText" Color="#FF14161A"/>
  <SolidColorBrush x:Key="OffText" Color="#FF535A66"/>
  <SolidColorBrush x:Key="Lamp" Color="#FFE87400"/>
  <SolidColorBrush x:Key="LampOff" Color="#FFC6CBD3"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="BtnText" Color="#FF14161A"/>
  <SolidColorBrush x:Key="MainBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="MainText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="TabBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FFBFC4CC"/>
  <SolidColorBrush x:Key="TabText" Color="#FF14161A"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FF1C0D00"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FF14161A"/>
  <SolidColorBrush x:Key="Extra" Color="#FFFF8A1F"/>
  <SolidColorBrush x:Key="Extra2" Color="#FF17191D"/>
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
            <Grid x:Name="Root" Background="Transparent" Margin="3">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                      BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="18"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" CornerRadius="18" Opacity="0.55" Visibility="Collapsed"/>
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
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="20" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="20" Margin="0,0"/>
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
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="5" BorderThickness="2"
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
            <Border x:Name="Row" Background="Transparent" CornerRadius="8" Padding="10,6" Margin="5,0">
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
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="8">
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
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="8" Padding="0,8"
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
            <Border Background="{DynamicResource Panel}" CornerRadius="18" Padding="14,8,8,8">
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="22"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Grid Margin="17,0,17,14">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent" Height="64" Margin="0">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0">
          <TextBlock Text="RACE MODE" FontFamily="{DynamicResource HeadFont}" FontSize="27" Foreground="{DynamicResource Head}" VerticalAlignment="Center" FontStyle="Italic"/>
          <TextBlock Text="4.8.3" FontSize="13" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,6,0,0"/>
          <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="14,4,0,0"><Rectangle Width="36" Height="8" Fill="#FF2EE66B"/><Rectangle Width="27" Height="8" Fill="#FFFFCF1F"/><Rectangle Width="27" Height="8" Fill="#FFFF2A1F"/></StackPanel>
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

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <Grid x:Name="Cards" Grid.Row="0" Height="292" Margin="-3,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Button x:Name="VrCard" Grid.Column="0" Style="{StaticResource Card}">
            <Grid>
              <StackPanel VerticalAlignment="Top">
                <Image x:Name="VrImage" Visibility="Collapsed"/>
                <Viewbox StretchDirection="DownOnly" Margin="2,0"><Canvas Width="212" Height="212"><Ellipse x:Name="VrGlow" Canvas.Left="4" Canvas.Top="4" Width="204" Height="204" Stroke="{DynamicResource Extra}" StrokeThickness="10" Visibility="Hidden"><Ellipse.Effect><BlurEffect Radius="20"/></Ellipse.Effect></Ellipse><Ellipse Canvas.Left="4" Canvas.Top="4" Width="204" Height="204" Fill="{DynamicResource Extra2}" Stroke="#FF8D939C" StrokeThickness="5"/><Path Data="M196.0,106.0 A90,90 0 0 1 169.6,169.6" Stroke="#FFFF2A1F" StrokeThickness="9"/><Path Data="M32.9,165.2 L37.6,161.4 M27.2,157.2 L32.2,153.9 M22.2,148.7 L27.6,146.0 M18.2,139.7 L23.8,137.5 M13.2,120.7 L19.1,119.8 M12.1,110.9 L18.1,110.6 M12.1,101.1 L18.1,101.4 M13.2,91.3 L19.1,92.2 M18.2,72.3 L23.8,74.5 M22.2,63.3 L27.6,66.0 M27.2,54.8 L32.2,58.1 M32.9,46.8 L37.6,50.6 M46.8,32.9 L50.6,37.6 M54.8,27.2 L58.1,32.2 M63.3,22.2 L66.0,27.6 M72.3,18.2 L74.5,23.8 M91.3,13.2 L92.2,19.1 M101.1,12.1 L101.4,18.1 M110.9,12.1 L110.6,18.1 M120.7,13.2 L119.8,19.1 M139.7,18.2 L137.5,23.8 M148.7,22.2 L146.0,27.6 M157.2,27.2 L153.9,32.2 M165.2,32.9 L161.4,37.6 M179.1,46.8 L174.4,50.6 M184.8,54.8 L179.8,58.1 M189.8,63.3 L184.4,66.0 M193.8,72.3 L188.2,74.5 M198.8,91.3 L192.9,92.2 M199.9,101.1 L193.9,101.4 M199.9,110.9 L193.9,110.6 M198.8,120.7 L192.9,119.8 M193.8,139.7 L188.2,137.5 M189.8,148.7 L184.4,146.0 M184.8,157.2 L179.8,153.9 M179.1,165.2 L174.4,161.4" Stroke="#FFE9EDF2" StrokeThickness="1"/><Path Data="M39.5,172.5 L48.0,164.0 M15.2,130.3 L26.8,127.2 M15.2,81.7 L26.8,84.8 M39.5,39.5 L48.0,48.0 M81.7,15.2 L84.8,26.8 M130.3,15.2 L127.2,26.8 M172.5,39.5 L164.0,48.0 M196.8,81.7 L185.2,84.8 M196.8,130.3 L185.2,127.2 M172.5,172.5 L164.0,164.0" Stroke="#FFE9EDF2" StrokeThickness="2.2"/><TextBlock Canvas.Left="46.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="0" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="1" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="2" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="46.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="3" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="77.9" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="4" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="114.1" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="5" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="6" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="7" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="8" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="9" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><Polygon Points="194,106 106,112 86,106 106,100" Fill="{DynamicResource Extra}"><Polygon.RenderTransform><RotateTransform x:Name="VrNeedle" CenterX="106" CenterY="106" Angle="168.0"/></Polygon.RenderTransform></Polygon><Ellipse Canvas.Left="95" Canvas.Top="95" Width="22" Height="22" Fill="#FF2B2F36" Stroke="#FF8D939C" StrokeThickness="2"/></Canvas></Viewbox>
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Center" MaxHeight="40"><TextBlock x:Name="VrTitle" Text="VR Gaming" FontSize="19" FontWeight="Bold"/></Viewbox>
<TextBlock x:Name="VrSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource VrAccent}" MinHeight="20" MaxWidth="190" HorizontalAlignment="Center" TextWrapping="Wrap" TextAlignment="Center"/>
<TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
              </StackPanel>
              <Border CornerRadius="3" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=VrBadge}" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,0,2,0"><TextBlock x:Name="VrBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Column="1" Style="{StaticResource Card}">
            <Grid>
              <StackPanel VerticalAlignment="Top">
                <Image x:Name="MonitorImage" Visibility="Collapsed"/>
                <Viewbox StretchDirection="DownOnly" Margin="2,0"><Canvas Width="212" Height="212"><Ellipse x:Name="MonitorGlow" Canvas.Left="4" Canvas.Top="4" Width="204" Height="204" Stroke="{DynamicResource Extra}" StrokeThickness="10" Visibility="Hidden"><Ellipse.Effect><BlurEffect Radius="20"/></Ellipse.Effect></Ellipse><Ellipse Canvas.Left="4" Canvas.Top="4" Width="204" Height="204" Fill="{DynamicResource Extra2}" Stroke="#FF8D939C" StrokeThickness="5"/><Path Data="M196.0,106.0 A90,90 0 0 1 169.6,169.6" Stroke="#FFFF2A1F" StrokeThickness="9"/><Path Data="M32.9,165.2 L37.6,161.4 M27.2,157.2 L32.2,153.9 M22.2,148.7 L27.6,146.0 M18.2,139.7 L23.8,137.5 M13.2,120.7 L19.1,119.8 M12.1,110.9 L18.1,110.6 M12.1,101.1 L18.1,101.4 M13.2,91.3 L19.1,92.2 M18.2,72.3 L23.8,74.5 M22.2,63.3 L27.6,66.0 M27.2,54.8 L32.2,58.1 M32.9,46.8 L37.6,50.6 M46.8,32.9 L50.6,37.6 M54.8,27.2 L58.1,32.2 M63.3,22.2 L66.0,27.6 M72.3,18.2 L74.5,23.8 M91.3,13.2 L92.2,19.1 M101.1,12.1 L101.4,18.1 M110.9,12.1 L110.6,18.1 M120.7,13.2 L119.8,19.1 M139.7,18.2 L137.5,23.8 M148.7,22.2 L146.0,27.6 M157.2,27.2 L153.9,32.2 M165.2,32.9 L161.4,37.6 M179.1,46.8 L174.4,50.6 M184.8,54.8 L179.8,58.1 M189.8,63.3 L184.4,66.0 M193.8,72.3 L188.2,74.5 M198.8,91.3 L192.9,92.2 M199.9,101.1 L193.9,101.4 M199.9,110.9 L193.9,110.6 M198.8,120.7 L192.9,119.8 M193.8,139.7 L188.2,137.5 M189.8,148.7 L184.4,146.0 M184.8,157.2 L179.8,153.9 M179.1,165.2 L174.4,161.4" Stroke="#FFE9EDF2" StrokeThickness="1"/><Path Data="M39.5,172.5 L48.0,164.0 M15.2,130.3 L26.8,127.2 M15.2,81.7 L26.8,84.8 M39.5,39.5 L48.0,48.0 M81.7,15.2 L84.8,26.8 M130.3,15.2 L127.2,26.8 M172.5,39.5 L164.0,48.0 M196.8,81.7 L185.2,84.8 M196.8,130.3 L185.2,127.2 M172.5,172.5 L164.0,164.0" Stroke="#FFE9EDF2" StrokeThickness="2.2"/><TextBlock Canvas.Left="46.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="0" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="1" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="2" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="46.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="3" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="77.9" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="4" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="114.1" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="5" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="6" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="7" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="8" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="9" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><Polygon Points="194,106 106,112 86,106 106,100" Fill="{DynamicResource Extra}"><Polygon.RenderTransform><RotateTransform x:Name="MonitorNeedle" CenterX="106" CenterY="106" Angle="168.0"/></Polygon.RenderTransform></Polygon><Ellipse Canvas.Left="95" Canvas.Top="95" Width="22" Height="22" Fill="#FF2B2F36" Stroke="#FF8D939C" StrokeThickness="2"/></Canvas></Viewbox>
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Center" MaxHeight="40"><TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontSize="19" FontWeight="Bold"/></Viewbox>
<TextBlock x:Name="MonitorSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource MonAccent}" MinHeight="20" MaxWidth="190" HorizontalAlignment="Center" TextWrapping="Wrap" TextAlignment="Center"/>
<TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
              </StackPanel>
              <Border CornerRadius="3" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=MonitorBadge}" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,0,2,0"><TextBlock x:Name="MonitorBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" Grid.Column="2" Style="{StaticResource Card}" ToolTip="Set your Monitor screen settings. No apps are opened or closed.">
            <Grid>
              <StackPanel VerticalAlignment="Top">
                <Viewbox StretchDirection="DownOnly" Margin="2,0">
                  <Grid Width="212" Height="212">
                    <Ellipse Width="204" Height="204" Fill="{DynamicResource Extra2}" Stroke="#FF8D939C" StrokeThickness="5"/>
                    <Path Data="M3,9 H27 M20,2 L27,9 L20,16 M29,25 H5 M12,18 L5,25 L12,32" Stroke="{DynamicResource Extra}" StrokeThickness="2.6" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="92" Height="92" Stretch="Uniform" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                  </Grid>
                </Viewbox>
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Center" MaxHeight="48"><TextBlock Text="Switch VR&#10;to Monitor" FontSize="19" TextAlignment="Center" Foreground="{DynamicResource Lime}" FontWeight="Bold"/></Viewbox>
<TextBlock Text="Screen settings only" FontSize="13" FontWeight="SemiBold" HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="Wrap"/>
<TextBlock Text="Doesn't open or close any apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Center" TextAlignment="Center" TextWrapping="Wrap" Margin="0,1,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Column="3" Style="{StaticResource CloseCard}">
            <Grid>
              <StackPanel VerticalAlignment="Top">
                <Image x:Name="CloseImage" Visibility="Collapsed"/>
                <Viewbox StretchDirection="DownOnly" Margin="2,0"><Canvas Width="212" Height="212"><Ellipse Canvas.Left="4" Canvas.Top="4" Width="204" Height="204" Fill="{DynamicResource Extra2}" Stroke="#FF8D939C" StrokeThickness="5"/><Path Data="M196.0,106.0 A90,90 0 0 1 169.6,169.6" Stroke="#FFFF2A1F" StrokeThickness="9"/><Path Data="M32.9,165.2 L37.6,161.4 M27.2,157.2 L32.2,153.9 M22.2,148.7 L27.6,146.0 M18.2,139.7 L23.8,137.5 M13.2,120.7 L19.1,119.8 M12.1,110.9 L18.1,110.6 M12.1,101.1 L18.1,101.4 M13.2,91.3 L19.1,92.2 M18.2,72.3 L23.8,74.5 M22.2,63.3 L27.6,66.0 M27.2,54.8 L32.2,58.1 M32.9,46.8 L37.6,50.6 M46.8,32.9 L50.6,37.6 M54.8,27.2 L58.1,32.2 M63.3,22.2 L66.0,27.6 M72.3,18.2 L74.5,23.8 M91.3,13.2 L92.2,19.1 M101.1,12.1 L101.4,18.1 M110.9,12.1 L110.6,18.1 M120.7,13.2 L119.8,19.1 M139.7,18.2 L137.5,23.8 M148.7,22.2 L146.0,27.6 M157.2,27.2 L153.9,32.2 M165.2,32.9 L161.4,37.6 M179.1,46.8 L174.4,50.6 M184.8,54.8 L179.8,58.1 M189.8,63.3 L184.4,66.0 M193.8,72.3 L188.2,74.5 M198.8,91.3 L192.9,92.2 M199.9,101.1 L193.9,101.4 M199.9,110.9 L193.9,110.6 M198.8,120.7 L192.9,119.8 M193.8,139.7 L188.2,137.5 M189.8,148.7 L184.4,146.0 M184.8,157.2 L179.8,153.9 M179.1,165.2 L174.4,161.4" Stroke="#FFE9EDF2" StrokeThickness="1"/><Path Data="M39.5,172.5 L48.0,164.0 M15.2,130.3 L26.8,127.2 M15.2,81.7 L26.8,84.8 M39.5,39.5 L48.0,48.0 M81.7,15.2 L84.8,26.8 M130.3,15.2 L127.2,26.8 M172.5,39.5 L164.0,48.0 M196.8,81.7 L185.2,84.8 M196.8,130.3 L185.2,127.2 M172.5,172.5 L164.0,164.0" Stroke="#FFE9EDF2" StrokeThickness="2.2"/><TextBlock Canvas.Left="46.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="0" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="1" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="28.4" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="2" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="46.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="3" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="77.9" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="4" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="114.1" Canvas.Top="29.4" Width="20" TextAlignment="Center" Text="5" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="47.5" Width="20" TextAlignment="Center" Text="6" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="78.9" Width="20" TextAlignment="Center" Text="7" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="163.6" Canvas.Top="115.1" Width="20" TextAlignment="Center" Text="8" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><TextBlock Canvas.Left="145.5" Canvas.Top="146.5" Width="20" TextAlignment="Center" Text="9" FontFamily="{DynamicResource HeadFont}" FontSize="13" Foreground="#FFE9EDF2"/><Polygon Points="194,106 106,112 86,106 106,100" Fill="{DynamicResource CloseEdge}"><Polygon.RenderTransform><RotateTransform CenterX="106" CenterY="106" Angle="135.0"/></Polygon.RenderTransform></Polygon><Ellipse Canvas.Left="95" Canvas.Top="95" Width="22" Height="22" Fill="#FF2B2F36" Stroke="#FF8D939C" StrokeThickness="2"/></Canvas></Viewbox>
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Center" MaxHeight="40"><TextBlock Text="Close All Apps" FontSize="19" FontWeight="Bold" Foreground="{DynamicResource CloseEdge}"/></Viewbox>
<TextBlock Text="Done for the day" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource CloseSim}" HorizontalAlignment="Center"/>
<TextBlock Text="Closes your racing apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Center" Margin="0,1,0,0"/>
              </StackPanel>
              
            </Grid>
          </Button>
        </Grid>
        <Border x:Name="LogPanel" Grid.Row="1" Margin="0,6,0,0">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="0,3,0,6">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Margin="6,0,0,0"/>
              </StackPanel>
              <TextBlock x:Name="StatusText" Text="Pick a mode" FontFamily="{DynamicResource HeadFont}" Foreground="{DynamicResource StatusInk}" FontSize="17"
                         VerticalAlignment="Center" TextTrimming="CharacterEllipsis" Margin="4,0,10,0"/>
            </DockPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" Margin="2,0,2,6" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="-1,-1,-1,0">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="3" VerticalAlignment="Top" Margin="1,1,-7,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="10,4,10,0"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="18">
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
        <DockPanel x:Name="Tools" Grid.Row="2" Margin="0,10,0,0" LastChildFill="False">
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
            <Border x:Name="VrPanel" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,10">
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
            <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,10">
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
          <Border x:Name="ScreenNote" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="18" Padding="14,4,6,4" Margin="0,8,0,0" MinHeight="40">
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
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="18" Padding="20,16">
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
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="8" Height="40" Padding="18,0" Margin="0,0,0,10">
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
        Background="{DynamicResource Panel}" CornerRadius="17" Height="34" Margin="0,0,6,4" Padding="18,0,10,0">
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
        Background="{DynamicResource Panel}" CornerRadius="18" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="8" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource Field}" CornerRadius="8" Height="30" Margin="6,0" Padding="12,0">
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
        Background="{DynamicResource Panel}" CornerRadius="18" Margin="0,0,6,5" Padding="18,8,10,8">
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
        Background="{DynamicResource TileBg}" BorderBrush="{DynamicResource TileEdge}" BorderThickness="1"
        CornerRadius="22" Height="44" Margin="0,0,8,8" Padding="14,0,8,0">
  <DockPanel>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <Border x:Name="Lamp" DockPanel.Dock="Left" Width="14" Height="14" CornerRadius="7" Background="{DynamicResource LampOff}" VerticalAlignment="Center" Margin="0,0,10,0"/>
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
            $script:Window.FontFamily = New-Object System.Windows.Media.FontFamily($base, './#DM Sans, Segoe UI')
            # .psobject.BaseObject: a resource list would otherwise keep PowerShell's wrapper, which WPF rejects.
            $script:Window.Resources['HeadFont'] = (New-Object System.Windows.Media.FontFamily($base, './#Archivo Black, Segoe UI')).psobject.BaseObject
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
    # the lit mode's needle is up in the revs
    $script:Window.FindName("${Name}Needle").Angle = $(if ($On) { 135 + 270 * 7.7 / 9 } else { 135 + 270 * 1.1 / 9 })
    $script:Window.FindName("${Name}Glow").Visibility = $(if ($On) { 'Visible' } else { 'Hidden' })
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
