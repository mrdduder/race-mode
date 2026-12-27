# Race Mode style "Lap Data": live telemetry traces under three lap-data rows.
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Lap Data 4.8.3'     # ends the names of this style's desktop icons
$PinLogHeight = 0               # the log takes what the pin steps leave
$LitWidth = 0                   # how much wider the last used card is; 0 = cards do not change width
$LightLit = ' Light'            # picture for the lit card in light mode
$DarkLit = ' Lit'               # picture for the lit card in dark mode

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FF0A0C0E"/>
  <SolidColorBrush x:Key="Edge" Color="#FF232A30"/>
  <SolidColorBrush x:Key="Panel" Color="#FF101417"/>
  <SolidColorBrush x:Key="Field" Color="#FF1B2126"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF0A0C0E"/>
  <SolidColorBrush x:Key="Line" Color="#FF232A30"/>
  <SolidColorBrush x:Key="Text" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="Soft" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="Ink" Color="#FF03150C"/>
  <SolidColorBrush x:Key="Lime" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="Fill" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="Track" Color="#FF232A30"/>
  <SolidColorBrush x:Key="Knob" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF232A30"/>
  <SolidColorBrush x:Key="LogText" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FF171011"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="Head" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="CardBg" Color="#FF101417"/>
  <SolidColorBrush x:Key="CardEdge" Color="#FF232A30"/>
  <SolidColorBrush x:Key="LitBg" Color="#FF0F1B16"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="LitText" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="LitSim" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFFF4D45"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFFF7A73"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FF35C8F5"/>
  <SolidColorBrush x:Key="TileBg" Color="#FF101417"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF232A30"/>
  <SolidColorBrush x:Key="RunBg" Color="#FF101417"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FF232A30"/>
  <SolidColorBrush x:Key="RunText" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="OffText" Color="#FF97A2AB"/>
  <SolidColorBrush x:Key="Lamp" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF3A444C"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FF14181C"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF2B333A"/>
  <SolidColorBrush x:Key="BtnText" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="MainBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MainText" Color="#FF0A0C0E"/>
  <SolidColorBrush x:Key="TabBg" Color="#00000000"/>
  <SolidColorBrush x:Key="TabEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="TabText" Color="#FFC5CDD3"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#00000000"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FF2EE58A"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FF03150C"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFEEF2F4"/>
  <SolidColorBrush x:Key="Extra" Color="#FFB98BFF"/>
  <SolidColorBrush x:Key="Extra2" Color="#FF232A30"/>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFF4F6F8"/>
  <SolidColorBrush x:Key="Edge" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Field" Color="#FFEDF1F4"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFF4F6F8"/>
  <SolidColorBrush x:Key="Line" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="Text" Color="#FF111619"/>
  <SolidColorBrush x:Key="Soft" Color="#FF56616A"/>
  <SolidColorBrush x:Key="Ink" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Lime" Color="#FF06824A"/>
  <SolidColorBrush x:Key="Fill" Color="#FF06824A"/>
  <SolidColorBrush x:Key="Track" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="Knob" Color="#FF56616A"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="LogText" Color="#FF111619"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF56616A"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF56616A"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FFFDF0EF"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF111619"/>
  <SolidColorBrush x:Key="Head" Color="#FF111619"/>
  <SolidColorBrush x:Key="CardBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="CardEdge" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="LitBg" Color="#FFE4F6EC"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FF06824A"/>
  <SolidColorBrush x:Key="LitText" Color="#FF111619"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF56616A"/>
  <SolidColorBrush x:Key="LitSim" Color="#FF06824A"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFC9281F"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFC9281F"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FF06824A"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FF06749A"/>
  <SolidColorBrush x:Key="TileBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="RunBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="RunText" Color="#FF111619"/>
  <SolidColorBrush x:Key="OffText" Color="#FF56616A"/>
  <SolidColorBrush x:Key="Lamp" Color="#FF06824A"/>
  <SolidColorBrush x:Key="LampOff" Color="#FFC5CDD3"/>
  <SolidColorBrush x:Key="BtnBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FFD3DAE0"/>
  <SolidColorBrush x:Key="BtnText" Color="#FF111619"/>
  <SolidColorBrush x:Key="MainBg" Color="#FF111619"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FF111619"/>
  <SolidColorBrush x:Key="MainText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabBg" Color="#00000000"/>
  <SolidColorBrush x:Key="TabEdge" Color="#00000000"/>
  <SolidColorBrush x:Key="TabText" Color="#FF37424A"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#00000000"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FF06824A"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF06824A"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FF06824A"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FF111619"/>
  <SolidColorBrush x:Key="Extra" Color="#FF6B3FC4"/>
  <SolidColorBrush x:Key="Extra2" Color="#FFD3DAE0"/>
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
            <Grid x:Name="Root" Background="Transparent" Margin="0,0,0,7">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                      BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10"/>
              <Border x:Name="Bar" Width="5" HorizontalAlignment="Left" Background="{DynamicResource LitEdge}" Visibility="Collapsed"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" CornerRadius="10" Opacity="0.55" Visibility="Collapsed"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource LitBg}"/>
                <Setter TargetName="Face" Property="BorderBrush" Value="{DynamicResource LitEdge}"/>
                <Setter TargetName="Bar" Property="Visibility" Value="Visible"/>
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
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="19" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="19" Margin="0,0"/>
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
      <Setter Property="BorderThickness" Value="0,0,0,2"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="32"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="0" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="0" Margin="0,0"/>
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
            <Border x:Name="Row" Background="Transparent" CornerRadius="10" Padding="10,6" Margin="5,0">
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
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="10">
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
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="10" Padding="0,8"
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
            <Border Background="{DynamicResource Panel}" CornerRadius="10" Padding="14,8,8,8">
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="18"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Grid Margin="17,0,17,14">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent" Height="60" Margin="0">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0">
          <Ellipse Width="10" Height="10" Fill="{DynamicResource Lime}" VerticalAlignment="Center" Margin="0,2,12,0"/>
          <TextBlock Text="R&#x2009;A&#x2009;C&#x2009;E&#x2009;&#x2002;M&#x2009;O&#x2009;D&#x2009;E" FontFamily="{DynamicResource HeadFont}" FontSize="24" Foreground="{DynamicResource Head}" VerticalAlignment="Center" FontWeight="Bold"/>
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

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <DockPanel Margin="0,0,0,7" Height="28">
          <TextBlock Text="DELTA" Width="52" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource Extra}" VerticalAlignment="Center"/>
          <Grid>
            <Path Data="M0.0,14.2 L26.0,13.5 L52.0,10.8 L78.0,14.6 L104.0,10.6 L130.0,11.2 L156.0,15.2 L182.0,12.0 L208.0,13.0 L234.0,14.5 L260.0,10.9 L286.0,10.3 L312.0,12.6 L338.0,12.7 L364.0,15.2 L390.0,12.6 L416.0,10.8 L442.0,7.8 L468.0,8.3 L494.0,12.6 L520.0,14.0 L546.0,16.9 L572.0,16.4 L598.0,19.1 L624.0,16.0 L650.0,14.6 L676.0,16.7 L702.0,19.2 L728.0,19.0 L754.0,15.8 L780.0,14.2 L780,28 L0,28 Z" Stretch="Fill" Fill="{DynamicResource Extra}" Opacity="0.18"/>
            <Path Data="M0.0,14.2 L26.0,13.5 L52.0,10.8 L78.0,14.6 L104.0,10.6 L130.0,11.2 L156.0,15.2 L182.0,12.0 L208.0,13.0 L234.0,14.5 L260.0,10.9 L286.0,10.3 L312.0,12.6 L338.0,12.7 L364.0,15.2 L390.0,12.6 L416.0,10.8 L442.0,7.8 L468.0,8.3 L494.0,12.6 L520.0,14.0 L546.0,16.9 L572.0,16.4 L598.0,19.1 L624.0,16.0 L650.0,14.6 L676.0,16.7 L702.0,19.2 L728.0,19.0 L754.0,15.8 L780.0,14.2" Stretch="Fill" Stroke="{DynamicResource Extra}" StrokeThickness="1.8" Margin="0,5,0,5"/>
          </Grid>
        </DockPanel>
        <Grid x:Name="Cards" Grid.Row="1" >
          <Grid.RowDefinitions><RowDefinition Height="92"/><RowDefinition Height="92"/><RowDefinition Height="52"/><RowDefinition Height="92"/></Grid.RowDefinitions>
          <Button x:Name="VrCard" Grid.Row="0" Style="{StaticResource Card}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="308"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="74"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Image x:Name="VrImage" Width="38" Height="38" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock x:Name="VrTitle" Text="VR Gaming" FontFamily="{DynamicResource HeadFont}" FontSize="19" /></Viewbox>
<TextBlock x:Name="VrSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource VrAccent}" MinHeight="20" MaxWidth="200" HorizontalAlignment="Left" TextWrapping="Wrap"/>
<TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                </StackPanel>
                <Border CornerRadius="4" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=VrBadge}" Grid.Column="1" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,7,7,0"><TextBlock x:Name="VrBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
              </Grid>
              <Canvas Grid.Column="1" Width="534" Height="88" HorizontalAlignment="Left" ClipToBounds="True" IsHitTestVisible="False"><Path Data="M0,0 V88" Stroke="{DynamicResource Line}" StrokeThickness="1"/><Path Data="M0,22 H534 M0,50 H534 M0,78 H534" Stroke="{DynamicResource Line}" StrokeThickness="1" Opacity="0.5"/><Path Data="M0.0,22.0 L22.0,22.0 L28.0,78.0 L48.0,78.0 L62.0,22.0 L122.0,22.0 L128.0,78.0 L144.0,78.0 L160.0,22.0 L190.0,22.0 L195.0,78.0 L207.0,78.0 L221.0,22.0 L273.0,22.0 L279.0,78.0 L299.0,78.0 L313.0,22.0 L373.0,22.0 L379.0,78.0 L395.0,78.0 L411.0,22.0 L441.0,22.0 L446.0,78.0 L458.0,78.0 L472.0,22.0 L524.0,22.0 L530.0,78.0 L534.0,78.0 L534,84 L0,84 Z" Fill="{DynamicResource VrAccent}" Opacity="0.16"/><Path Data="M0.0,22.0 L28.0,22.0 L34.0,78.0 L54.0,78.0 L68.0,22.0 L128.0,22.0 L134.0,78.0 L150.0,78.0 L166.0,22.0 L196.0,22.0 L201.0,78.0 L213.0,78.0 L227.0,22.0 L279.0,22.0 L285.0,78.0 L305.0,78.0 L319.0,22.0 L379.0,22.0 L385.0,78.0 L401.0,78.0 L417.0,22.0 L447.0,22.0 L452.0,78.0 L464.0,78.0 L478.0,22.0 L530.0,22.0 L534.0,78.0" Stroke="{DynamicResource Soft}" StrokeThickness="1" StrokeDashArray="3,3"/><Path Data="M0.0,22.0 L22.0,22.0 L28.0,78.0 L48.0,78.0 L62.0,22.0 L122.0,22.0 L128.0,78.0 L144.0,78.0 L160.0,22.0 L190.0,22.0 L195.0,78.0 L207.0,78.0 L221.0,22.0 L273.0,22.0 L279.0,78.0 L299.0,78.0 L313.0,22.0 L373.0,22.0 L379.0,78.0 L395.0,78.0 L411.0,22.0 L441.0,22.0 L446.0,78.0 L458.0,78.0 L472.0,22.0 L524.0,22.0 L530.0,78.0 L534.0,78.0" Stroke="{DynamicResource VrAccent}" StrokeThickness="2" StrokeLineJoin="Round"/><Path Data="M336,2 V86" Stroke="{DynamicResource Soft}" StrokeThickness="1" StrokeDashArray="4,3"/><Ellipse Canvas.Left="331" Canvas.Top="17.0" Width="10" Height="10" Fill="{DynamicResource VrAccent}" Stroke="{DynamicResource Text}" StrokeThickness="1.5"/><Border Canvas.Left="346" Canvas.Top="8" Background="{DynamicResource Back}" CornerRadius="5" Padding="7,2"><TextBlock x:Name="VrChip" Text="-- Hz" FontSize="12.5" FontWeight="Bold" Foreground="{DynamicResource VrAccent}"/></Border><TextBlock Canvas.Left="7" Canvas.Top="3" Text="THROTTLE" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource VrAccent}"/></Canvas>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Row="1" Style="{StaticResource Card}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="308"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="74"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Image x:Name="MonitorImage" Width="32" Height="32" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontFamily="{DynamicResource HeadFont}" FontSize="19" /></Viewbox>
<TextBlock x:Name="MonitorSimName" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource MonAccent}" MinHeight="20" MaxWidth="200" HorizontalAlignment="Left" TextWrapping="Wrap"/>
<TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="12" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,1,0,0"/>
                </StackPanel>
                <Border CornerRadius="4" Background="{DynamicResource BadgeBg}" Padding="7,2" Visibility="{Binding Visibility, ElementName=MonitorBadge}" Grid.Column="1" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,7,7,0"><TextBlock x:Name="MonitorBadge" Text="LAST USED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource BadgeText}" Visibility="Hidden"/></Border>
              </Grid>
              <Canvas Grid.Column="1" Width="534" Height="88" HorizontalAlignment="Left" ClipToBounds="True" IsHitTestVisible="False"><Path Data="M0,0 V88" Stroke="{DynamicResource Line}" StrokeThickness="1"/><Path Data="M0,22 H534 M0,50 H534 M0,78 H534" Stroke="{DynamicResource Line}" StrokeThickness="1" Opacity="0.5"/><Path Data="M0.0,60.0 L0.4,49.8 L10.7,45.3 L20.9,41.4 L31.1,37.9 L41.3,34.6 L51.6,31.6 L61.8,28.7 L80.0,70.0 L86.0,66.0 L97.6,55.3 L109.1,49.8 L120.7,45.3 L132.2,41.4 L143.8,37.9 L155.3,34.6 L166.9,31.6 L178.4,28.7 L198.0,70.0 L204.0,66.0 L213.6,55.3 L223.1,49.8 L232.7,45.3 L242.2,41.4 L251.8,37.9 L261.3,34.6 L270.9,31.6 L280.4,28.7 L298.0,70.0 L304.0,66.0 L316.2,55.3 L328.4,49.8 L340.7,45.3 L352.9,41.4 L365.1,37.9 L377.3,34.6 L389.6,31.6 L401.8,28.7 L422.0,70.0 L428.0,66.0 L438.7,55.3 L449.3,49.8 L460.0,45.3 L470.7,41.4 L481.3,37.9 L492.0,34.6 L502.7,31.6 L513.3,28.7 L532.0,70.0 L534,84 L0,84 Z" Fill="{DynamicResource MonAccent}" Opacity="0.16"/><Path Data="M0.0,60.0 L7.4,49.8 L17.7,45.3 L27.9,41.4 L38.1,37.9 L48.3,34.6 L58.6,31.6 L68.8,28.7 L87.0,70.0 L93.0,66.0 L104.6,55.3 L116.1,49.8 L127.7,45.3 L139.2,41.4 L150.8,37.9 L162.3,34.6 L173.9,31.6 L185.4,28.7 L205.0,70.0 L211.0,66.0 L220.6,55.3 L230.1,49.8 L239.7,45.3 L249.2,41.4 L258.8,37.9 L268.3,34.6 L277.9,31.6 L287.4,28.7 L305.0,70.0 L311.0,66.0 L323.2,55.3 L335.4,49.8 L347.7,45.3 L359.9,41.4 L372.1,37.9 L384.3,34.6 L396.6,31.6 L408.8,28.7 L429.0,70.0 L435.0,66.0 L445.7,55.3 L456.3,49.8 L467.0,45.3 L477.7,41.4 L488.3,37.9 L499.0,34.6 L509.7,31.6 L520.3,28.7 L534.0,70.0" Stroke="{DynamicResource Soft}" StrokeThickness="1" StrokeDashArray="3,3"/><Path Data="M0.0,60.0 L0.4,49.8 L10.7,45.3 L20.9,41.4 L31.1,37.9 L41.3,34.6 L51.6,31.6 L61.8,28.7 L80.0,70.0 L86.0,66.0 L97.6,55.3 L109.1,49.8 L120.7,45.3 L132.2,41.4 L143.8,37.9 L155.3,34.6 L166.9,31.6 L178.4,28.7 L198.0,70.0 L204.0,66.0 L213.6,55.3 L223.1,49.8 L232.7,45.3 L242.2,41.4 L251.8,37.9 L261.3,34.6 L270.9,31.6 L280.4,28.7 L298.0,70.0 L304.0,66.0 L316.2,55.3 L328.4,49.8 L340.7,45.3 L352.9,41.4 L365.1,37.9 L377.3,34.6 L389.6,31.6 L401.8,28.7 L422.0,70.0 L428.0,66.0 L438.7,55.3 L449.3,49.8 L460.0,45.3 L470.7,41.4 L481.3,37.9 L492.0,34.6 L502.7,31.6 L513.3,28.7 L532.0,70.0" Stroke="{DynamicResource MonAccent}" StrokeThickness="2" StrokeLineJoin="Round"/><Path Data="M336,2 V86" Stroke="{DynamicResource Soft}" StrokeThickness="1" StrokeDashArray="4,3"/><Ellipse Canvas.Left="331" Canvas.Top="42.0" Width="10" Height="10" Fill="{DynamicResource MonAccent}" Stroke="{DynamicResource Text}" StrokeThickness="1.5"/><Border Canvas.Left="346" Canvas.Top="8" Background="{DynamicResource Back}" CornerRadius="5" Padding="7,2"><TextBlock x:Name="MonitorChip" Text="-- Hz" FontSize="12.5" FontWeight="Bold" Foreground="{DynamicResource MonAccent}"/></Border><TextBlock Canvas.Left="7" Canvas.Top="3" Text="SPEED" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource MonAccent}"/></Canvas>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" Grid.Row="2" Style="{StaticResource Card}" ToolTip="Set your Monitor screen settings. No apps are opened or closed.">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="74"/><ColumnDefinition Width="234"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Path Data="M3,9 H27 M20,2 L27,9 L20,16 M29,25 H5 M12,18 L5,25 L12,32" Stroke="{DynamicResource Lime}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="30" Height="30" Stretch="Uniform" HorizontalAlignment="Center" VerticalAlignment="Center"/>
              <Grid Grid.Column="1"><Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="48"><TextBlock Text="Switch VR to Monitor" FontSize="18" TextAlignment="Left" Foreground="{DynamicResource Lime}" FontFamily="{DynamicResource HeadFont}" VerticalAlignment="Center"/></Viewbox></Grid>
              <StackPanel Grid.Column="2" VerticalAlignment="Center" Margin="14,0,8,0">
<TextBlock Text="Screen settings only" FontSize="13" FontWeight="SemiBold" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap"/>
<TextBlock Text="Doesn't open or close any apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Left" TextAlignment="Left" TextWrapping="Wrap" Margin="0,1,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Row="3" Style="{StaticResource CloseCard}">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="308"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="74"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Image x:Name="CloseImage" Width="30" Height="30" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                <StackPanel Grid.Column="1" VerticalAlignment="Center">
<Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40"><TextBlock Text="Close All Apps" FontFamily="{DynamicResource HeadFont}" FontSize="19" /></Viewbox>
<TextBlock Text="Done for the day" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource CloseSim}" HorizontalAlignment="Left"/>
<TextBlock Text="Closes your racing apps" FontSize="12" Opacity="0.75" HorizontalAlignment="Left" Margin="0,1,0,0"/>
                </StackPanel>
                
              </Grid>
              <Canvas Grid.Column="1" Width="534" Height="88" HorizontalAlignment="Left" ClipToBounds="True" IsHitTestVisible="False"><Path Data="M0,0 V88" Stroke="{DynamicResource Line}" StrokeThickness="1"/><Path Data="M0,22 H534 M0,50 H534 M0,78 H534" Stroke="{DynamicResource Line}" StrokeThickness="1" Opacity="0.5"/><Path Data="M0.0,78.0 L30.0,78.0 L30.0,78.0 L39.0,48.0 L56.0,63.0 L75.0,78.0 L96.0,78.0 L105.0,33.0 L122.0,55.5 L141.0,78.0 L170.0,78.0 L179.0,42.0 L196.0,60.0 L215.0,78.0 L250.0,78.0 L259.0,24.0 L276.0,51.0 L295.0,78.0 L332.0,78.0 L341.0,18.0 L358.0,48.0 L377.0,78.0 L534.0,78.0 L534,84 L0,84 Z" Fill="{DynamicResource CloseEdge}" Opacity="0.16"/><Path Data="M0.0,78.0 L30.0,78.0 L30.0,78.0 L39.0,48.0 L56.0,63.0 L75.0,78.0 L96.0,78.0 L105.0,33.0 L122.0,55.5 L141.0,78.0 L170.0,78.0 L179.0,42.0 L196.0,60.0 L215.0,78.0 L250.0,78.0 L259.0,24.0 L276.0,51.0 L295.0,78.0 L332.0,78.0 L341.0,18.0 L358.0,48.0 L377.0,78.0 L534.0,78.0" Stroke="{DynamicResource CloseEdge}" StrokeThickness="2" StrokeLineJoin="Round"/><Path Data="M336,2 V86" Stroke="{DynamicResource Soft}" StrokeThickness="1" StrokeDashArray="4,3"/><Ellipse Canvas.Left="331" Canvas.Top="46.3" Width="10" Height="10" Fill="{DynamicResource CloseEdge}" Stroke="{DynamicResource Text}" StrokeThickness="1.5"/><Border Canvas.Left="346" Canvas.Top="8" Background="{DynamicResource Back}" CornerRadius="5" Padding="7,2"><TextBlock Text="STOP" FontSize="12.5" FontWeight="Bold" Foreground="{DynamicResource CloseEdge}"/></Border><TextBlock Canvas.Left="7" Canvas.Top="3" Text="BRAKE" FontSize="10" FontWeight="Bold" Foreground="{DynamicResource CloseEdge}"/></Canvas>
            </Grid>
          </Button>
        </Grid>
        <Border x:Name="LogPanel" Grid.Row="2" Margin="0,6,0,0">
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
                  <UniformGrid x:Name="StatusList" Columns="3" VerticalAlignment="Top" Margin="1,1,-6,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="10,4,10,0"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="10">
                <Grid>
                  <Grid.RowDefinitions>
                    <RowDefinition x:Name="LogRow" Height="*"/>
                    <RowDefinition Height="Auto"/>
                  </Grid.RowDefinitions>
                  <TextBox x:Name="LogBox" Style="{StaticResource LogStyle}" Visibility="Collapsed" IsReadOnly="True" Foreground="{DynamicResource LogText}"
                           FontFamily="Consolas" FontSize="12" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/>
                  <StackPanel x:Name="PinHelp" Grid.Row="1" Visibility="Collapsed" Margin="14,2,14,5">
                    <TextBlock Text="Now that your shortcuts have been created, to make this run as a 1-click option:" FontSize="16.5" FontWeight="Bold"
                               Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="0,0,0,3"/>
                    <TextBlock Text="1.  Right-click a Race Mode icon on your desktop." FontSize="14" TextWrapping="Wrap" Margin="6,0,0,0"/>
                    <TextBlock FontSize="14" TextWrapping="Wrap" Margin="6,0,0,0"><Run Text="2.  Click "/><Run Text="Show more options" FontWeight="Bold"/><Run Text=" (Windows 11)."/></TextBlock>
                    <TextBlock FontSize="14" TextWrapping="Wrap" Margin="6,0,0,0"><Run Text="3.  Click "/><Run Text="Pin to taskbar" FontWeight="Bold"/><Run Text="."/></TextBlock>
                    <TextBlock Text="Repeat for each mode you want. Once pinned, you can delete the desktop icon." FontSize="14" TextWrapping="Wrap" Margin="0,4,0,0"/>
                  </StackPanel>
                </Grid>
              </Border>
            </Grid>
          </DockPanel>
        </Border>
        <DockPanel x:Name="Tools" Grid.Row="3" Margin="0,10,0,0" LastChildFill="False">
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
            <Border x:Name="VrPanel" Background="{DynamicResource Panel}" CornerRadius="10" Padding="18,10">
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
            <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="10" Padding="18,10">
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
          <Border x:Name="ScreenNote" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="10" Padding="14,4,6,4" Margin="0,8,0,0" MinHeight="40">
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
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="10" Padding="20,16">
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
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="10" Height="40" Padding="18,0" Margin="0,0,0,10">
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
        Background="{DynamicResource Panel}" CornerRadius="10" Height="34" Margin="0,0,6,4" Padding="18,0,10,0">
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
        Background="{DynamicResource Panel}" CornerRadius="10" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="10" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource Field}" CornerRadius="10" Height="30" Margin="6,0" Padding="12,0">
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
        Background="{DynamicResource Panel}" CornerRadius="10" Margin="0,0,6,5" Padding="18,8,10,8">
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
        CornerRadius="8" Height="42" Margin="0,0,7,7" Padding="14,0,8,0">
  <DockPanel>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <Border x:Name="Lamp" DockPanel.Dock="Left" Width="14" Height="3" CornerRadius="2" Background="{DynamicResource LampOff}" VerticalAlignment="Center" Margin="0,0,10,0"/>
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
            $script:Window.Resources['HeadFont'] = (New-Object System.Windows.Media.FontFamily($base, './#DM Sans, Segoe UI')).psobject.BaseObject
        }
    } catch { }
}

# The refresh rate Setup has for a mode, or 0 if it has none.
function Get-CardHz([string]$Name) {
    if (-not $script:Configured -or -not $Screens[$Name].Screen) { return 0 }
    return [int][double]($Screens[$Name].Screen.Split(',')[2])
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
    $hz = Get-CardHz $Name
    $script:Window.FindName("${Name}Chip").Text = $(if ($hz) { "$hz Hz" } else { '-- Hz' })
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
