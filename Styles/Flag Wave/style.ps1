# Race Mode style "Flag Wave": a waving checkered flag behind the title and cards.
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Flag Wave 5.5.1'    # ends the names of this style's desktop icons
$ModeCaps = $false              # mode names in capitals

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FF08080A"/>
  <SolidColorBrush x:Key="Edge" Color="#FF3A3A44"/>
  <SolidColorBrush x:Key="Board" Color="#F20D0D11"/>
  <SolidColorBrush x:Key="Panel" Color="#FF17171C"/>
  <SolidColorBrush x:Key="Field" Color="#FF26262E"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF08080A"/>
  <SolidColorBrush x:Key="Line" Color="#FF3A3A44"/>
  <SolidColorBrush x:Key="Text" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Soft" Color="#FFB7B7C2"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="Lime" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Fill" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Track" Color="#FF3A3A44"/>
  <SolidColorBrush x:Key="Knob" Color="#FF8A8A96"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF55555F"/>
  <SolidColorBrush x:Key="LogText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFB7B7C2"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF45454E"/>
  <SolidColorBrush x:Key="CloseFill" Color="#E628060A"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Head" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="CardBg" Color="#D80A0A0D"/>
  <SolidColorBrush x:Key="CardEdge" Color="#47FFFFFF"/>
  <SolidColorBrush x:Key="LitBg" Color="#F2FFFFFF"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="LitText" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FF45454E"/>
  <SolidColorBrush x:Key="LitSim" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFFF3340"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFFF8B93"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TileBg" Color="#EB1E1E24"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FF2E2E37"/>
  <SolidColorBrush x:Key="RunBg" Color="#EB1E1E24"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FF2E2E37"/>
  <SolidColorBrush x:Key="RunText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="OffText" Color="#FFB7B7C2"/>
  <SolidColorBrush x:Key="Lamp" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="LampOff" Color="#FF4A4A55"/>
  <SolidColorBrush x:Key="BtnBg" Color="#F21E1E24"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FF33333D"/>
  <SolidColorBrush x:Key="BtnText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MainBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="MainText" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="TabBg" Color="#F21E1E24"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FF33333D"/>
  <SolidColorBrush x:Key="TabText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FFFFFFFF"/>
  <LinearGradientBrush x:Key="Extra" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#0D08080A" Offset="0"/><GradientStop Color="#8C08080A" Offset="0.36"/><GradientStop Color="#F008080A" Offset="0.66"/></LinearGradientBrush>
  <SolidColorBrush x:Key="Extra2" Color="#FF08080A"/>
  <FontFamily x:Key="HeadFont">Segoe UI</FontFamily>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFF4F4F1"/>
  <SolidColorBrush x:Key="Edge" Color="#FFB9B9B2"/>
  <SolidColorBrush x:Key="Board" Color="#F2FFFFFF"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Field" Color="#FFEDEDE8"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Line" Color="#FFC9C9C2"/>
  <SolidColorBrush x:Key="Text" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="Soft" Color="#FF53535B"/>
  <SolidColorBrush x:Key="Ink" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Lime" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="Fill" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="Track" Color="#FFC9C9C2"/>
  <SolidColorBrush x:Key="Knob" Color="#FF6E6E76"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFB0B0A9"/>
  <SolidColorBrush x:Key="LogText" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF53535B"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FFC9C9D2"/>
  <SolidColorBrush x:Key="CloseFill" Color="#F2FFF0F0"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="Head" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="CardBg" Color="#EBFFFFFF"/>
  <SolidColorBrush x:Key="CardEdge" Color="#59000000"/>
  <SolidColorBrush x:Key="LitBg" Color="#F20B0B0D"/>
  <SolidColorBrush x:Key="LitEdge" Color="#FF0B0B0D"/>
  <SolidColorBrush x:Key="LitText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="LitDetail" Color="#FFC9C9D2"/>
  <SolidColorBrush x:Key="LitSim" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="CloseEdge" Color="#FFD3101D"/>
  <SolidColorBrush x:Key="CloseSim" Color="#FFA80C17"/>
  <SolidColorBrush x:Key="VrAccent" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="MonAccent" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="TileBg" Color="#F0FFFFFF"/>
  <SolidColorBrush x:Key="TileEdge" Color="#FFD5D5CE"/>
  <SolidColorBrush x:Key="RunBg" Color="#F0FFFFFF"/>
  <SolidColorBrush x:Key="RunEdge" Color="#FFD5D5CE"/>
  <SolidColorBrush x:Key="RunText" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="OffText" Color="#FF53535B"/>
  <SolidColorBrush x:Key="Lamp" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="LampOff" Color="#FFC9C9C2"/>
  <SolidColorBrush x:Key="BtnBg" Color="#F2FFFFFF"/>
  <SolidColorBrush x:Key="BtnEdge" Color="#FFC9C9C2"/>
  <SolidColorBrush x:Key="BtnText" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="MainBg" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="MainEdge" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="MainText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="TabBg" Color="#F2FFFFFF"/>
  <SolidColorBrush x:Key="TabEdge" Color="#FFC9C9C2"/>
  <SolidColorBrush x:Key="TabText" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="TabOnBg" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="TabOnEdge" Color="#FF0F0F12"/>
  <SolidColorBrush x:Key="TabOnText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="BadgeBg" Color="#FFD3101D"/>
  <SolidColorBrush x:Key="BadgeText" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="StatusInk" Color="#FF0F0F12"/>
  <LinearGradientBrush x:Key="Extra" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#26F4F4F1" Offset="0"/><GradientStop Color="#A6F4F4F1" Offset="0.36"/><GradientStop Color="#F5F4F4F1" Offset="0.66"/></LinearGradientBrush>
  <SolidColorBrush x:Key="Extra2" Color="#FFF4F4F1"/>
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
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="58"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Margin="0" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12"/>
              <Border x:Name="Shade" Margin="0" Background="{DynamicResource Overlay}" CornerRadius="12" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="0"/>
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
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Height" Value="74"/>
          <Setter Property="Foreground" Value="{DynamicResource LitText}"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="NewMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Lime}"/>
      <Setter Property="Background" Value="{DynamicResource CardBg}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="46"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Margin="0" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12"/>
              <Border x:Name="Shade" Margin="0" Background="{DynamicResource Overlay}" CornerRadius="12" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="0"/>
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
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="50"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Margin="0" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12"/>
              <Border x:Name="Shade" Margin="0" Background="{DynamicResource Overlay}" CornerRadius="12" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="0"/>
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
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="46"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Margin="0" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12"/>
              <Border x:Name="Shade" Margin="0" Background="{DynamicResource Overlay}" CornerRadius="12" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="0"/>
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
      <Style.Triggers>
        <Trigger Property="Tag" Value="On"><Setter Property="Foreground" Value="{DynamicResource LitText}"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="CloseMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource CloseInk}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Height" Value="60"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Border x:Name="Face" Margin="0" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="12"/>
              <Border x:Name="Shade" Margin="0" Background="{DynamicResource Overlay}" CornerRadius="12" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter Margin="0"/>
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
              <Border x:Name="Face" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="16" Margin="0,0"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" Visibility="Collapsed" CornerRadius="16" Margin="0,0"/>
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
            <Border x:Name="Row" Background="Transparent" CornerRadius="13" Padding="10,6" Margin="5,0">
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
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="14">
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
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="14" Padding="0,8"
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Edge}" BorderThickness="1" CornerRadius="20"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Canvas Visibility="{Binding Visibility, ElementName=HomePage}" IsHitTestVisible="False">
      <Canvas.Clip><RectangleGeometry Rect="0,0,878,698" RadiusX="19" RadiusY="19"/></Canvas.Clip>
      <Canvas Canvas.Left="-30" Canvas.Top="-46">
        <Path Data="M0.0,3.7 L16.0,5.3 L32.0,6.7 L48.0,7.7 L64.0,8.2 L80.0,8.1 L96.0,7.4 L112.0,6.1 L128.0,4.2 L144.0,1.7 L160.0,-1.1 L176.0,-4.0 L192.0,-6.9 L208.0,-9.4 L224.0,-11.5 L240.0,-12.8 L256.0,-13.3 L272.0,-12.9 L288.0,-11.5 L304.0,-9.1 L320.0,-6.0 L336.0,-2.2 L352.0,2.0 L368.0,6.2 L384.0,10.3 L400.0,13.8 L416.0,16.4 L432.0,18.1 L448.0,18.5 L464.0,17.5 L480.0,15.3 L496.0,11.9 L512.0,7.5 L528.0,2.3 L544.0,-3.2 L560.0,-8.7 L576.0,-13.9 L592.0,-18.2 L608.0,-21.5 L624.0,-23.3 L640.0,-23.5 L656.0,-22.1 L672.0,-19.0 L688.0,-14.5 L704.0,-8.8 L720.0,-2.2 L736.0,4.6 L752.0,11.1 L768.0,16.9 L784.0,21.4 L800.0,24.5 L816.0,25.9 L832.0,25.5 L848.0,23.4 L864.0,19.6 L880.0,14.4 L896.0,8.3 L912.0,1.6 L928.0,-5.3 L944.0,-11.7 L960.0,-17.4 L960.0,381.3 L944.0,374.6 L928.0,368.6 L912.0,363.7 L896.0,360.1 L880.0,358.3 L864.0,358.2 L848.0,359.9 L832.0,363.3 L816.0,368.1 L800.0,374.0 L784.0,380.6 L768.0,387.4 L752.0,394.0 L736.0,399.9 L720.0,404.7 L704.0,407.7 L688.0,409.0 L672.0,408.4 L656.0,406.3 L640.0,402.6 L624.0,397.9 L608.0,392.3 L592.0,386.4 L576.0,380.5 L560.0,375.1 L544.0,370.5 L528.0,367.1 L512.0,364.9 L496.0,364.2 L480.0,364.8 L464.0,366.7 L448.0,369.7 L432.0,373.6 L416.0,378.0 L400.0,382.6 L384.0,387.1 L368.0,391.1 L352.0,394.5 L336.0,396.9 L320.0,398.3 L304.0,398.7 L288.0,398.0 L272.0,396.4 L256.0,394.0 L240.0,391.1 L224.0,387.9 L208.0,384.6 L192.0,381.5 L176.0,378.8 L160.0,376.7 L144.0,375.2 L128.0,374.5 L112.0,374.5 L96.0,375.1 L80.0,376.3 L64.0,378.0 L48.0,379.9 L32.0,381.9 L16.0,383.8 L0.0,385.5Z" Fill="#FFF2F2F0"/>
        <Path Data="M0.0,69.4 L10.7,70.2 L21.3,70.9 L32.0,71.4 L42.7,71.6 L53.3,71.6 L64.0,71.3 L64.0,133.4 L53.3,134.2 L42.7,134.7 L32.0,135.0 L21.3,135.0 L10.7,134.8 L0.0,134.4Z M0.0,198.4 L10.7,198.4 L21.3,198.1 L32.0,197.6 L42.7,196.8 L53.3,195.9 L64.0,194.7 L64.0,255.6 L53.3,257.0 L42.7,258.3 L32.0,259.4 L21.3,260.3 L10.7,261.0 L0.0,261.5Z M0.0,323.8 L10.7,322.9 L21.3,321.9 L32.0,320.7 L42.7,319.4 L53.3,318.0 L64.0,316.5 L64.0,378.0 L53.3,379.2 L42.7,380.6 L32.0,381.9 L21.3,383.2 L10.7,384.4 L0.0,385.5Z M64.0,8.2 L74.7,8.2 L85.3,8.0 L96.0,7.4 L106.7,6.6 L117.3,5.5 L128.0,4.2 L128.0,64.5 L117.3,66.1 L106.7,67.6 L96.0,68.9 L85.3,70.0 L74.7,70.8 L64.0,71.3Z M64.0,133.4 L74.7,132.4 L85.3,131.1 L96.0,129.7 L106.7,128.1 L117.3,126.4 L128.0,124.7 L128.0,185.4 L117.3,187.0 L106.7,188.6 L96.0,190.2 L85.3,191.8 L74.7,193.3 L64.0,194.7Z M64.0,255.6 L74.7,254.1 L85.3,252.5 L96.0,251.0 L106.7,249.6 L117.3,248.2 L128.0,247.1 L128.0,310.1 L117.3,310.6 L106.7,311.5 L96.0,312.5 L85.3,313.8 L74.7,315.1 L64.0,316.5Z M128.0,64.5 L138.7,62.7 L149.3,60.8 L160.0,59.0 L170.7,57.2 L181.3,55.5 L192.0,54.1 L192.0,116.5 L181.3,117.3 L170.7,118.4 L160.0,119.7 L149.3,121.3 L138.7,123.0 L128.0,124.7Z M128.0,185.4 L138.7,184.0 L149.3,182.7 L160.0,181.7 L170.7,181.0 L181.3,180.6 L192.0,180.6 L192.0,246.3 L181.3,245.6 L170.7,245.2 L160.0,245.2 L149.3,245.5 L138.7,246.2 L128.0,247.1Z M128.0,310.1 L138.7,309.8 L149.3,309.8 L160.0,310.2 L170.7,311.0 L181.3,312.0 L192.0,313.4 L192.0,381.5 L181.3,379.7 L170.7,378.1 L160.0,376.7 L149.3,375.6 L138.7,374.9 L128.0,374.5Z M192.0,-6.9 L202.7,-8.6 L213.3,-10.2 L224.0,-11.5 L234.7,-12.5 L245.3,-13.1 L256.0,-13.3 L256.0,52.2 L245.3,51.5 L234.7,51.3 L224.0,51.4 L213.3,52.0 L202.7,52.9 L192.0,54.1Z M192.0,116.5 L202.7,116.0 L213.3,115.9 L224.0,116.2 L234.7,116.9 L245.3,118.0 L256.0,119.4 L256.0,187.9 L245.3,185.9 L234.7,184.1 L224.0,182.7 L213.3,181.6 L202.7,180.9 L192.0,180.6Z M192.0,246.3 L202.7,247.4 L213.3,248.8 L224.0,250.5 L234.7,252.5 L245.3,254.7 L256.0,257.0 L256.0,326.0 L245.3,323.7 L234.7,321.4 L224.0,319.2 L213.3,317.0 L202.7,315.1 L192.0,313.4Z M256.0,52.2 L266.7,53.3 L277.3,54.7 L288.0,56.6 L298.7,58.7 L309.3,61.1 L320.0,63.7 L320.0,133.4 L309.3,130.8 L298.7,128.2 L288.0,125.7 L277.3,123.3 L266.7,121.2 L256.0,119.4Z M256.0,187.9 L266.7,190.2 L277.3,192.6 L288.0,195.1 L298.7,197.6 L309.3,200.1 L320.0,202.3 L320.0,269.7 L309.3,268.2 L298.7,266.3 L288.0,264.1 L277.3,261.8 L266.7,259.4 L256.0,257.0Z M256.0,326.0 L266.7,328.2 L277.3,330.2 L288.0,331.9 L298.7,333.4 L309.3,334.5 L320.0,335.1 L320.0,398.3 L309.3,398.7 L298.7,398.6 L288.0,398.0 L277.3,397.0 L266.7,395.7 L256.0,394.0Z M320.0,-6.0 L330.7,-3.5 L341.3,-0.8 L352.0,2.0 L362.7,4.8 L373.3,7.6 L384.0,10.3 L384.0,78.5 L373.3,76.6 L362.7,74.3 L352.0,71.8 L341.3,69.1 L330.7,66.4 L320.0,63.7Z M320.0,133.4 L330.7,136.0 L341.3,138.3 L352.0,140.5 L362.7,142.3 L373.3,143.7 L384.0,144.7 L384.0,208.4 L373.3,208.6 L362.7,208.2 L352.0,207.3 L341.3,206.0 L330.7,204.3 L320.0,202.3Z M320.0,269.7 L330.7,270.9 L341.3,271.7 L352.0,272.0 L362.7,271.7 L373.3,271.0 L384.0,269.8 L384.0,329.1 L373.3,331.3 L362.7,333.0 L352.0,334.3 L341.3,335.1 L330.7,335.3 L320.0,335.1Z M384.0,78.5 L394.7,80.1 L405.3,81.2 L416.0,81.8 L426.7,81.8 L437.3,81.3 L448.0,80.2 L448.0,139.5 L437.3,141.7 L426.7,143.4 L416.0,144.5 L405.3,145.1 L394.7,145.2 L384.0,144.7Z M384.0,208.4 L394.7,207.8 L405.3,206.6 L416.0,204.9 L426.7,202.7 L437.3,200.1 L448.0,197.2 L448.0,254.1 L437.3,257.3 L426.7,260.4 L416.0,263.3 L405.3,265.9 L394.7,268.0 L384.0,269.8Z M384.0,329.1 L394.7,326.6 L405.3,323.8 L416.0,320.7 L426.7,317.6 L437.3,314.4 L448.0,311.3 L448.0,369.7 L437.3,372.2 L426.7,375.0 L416.0,378.0 L405.3,381.1 L394.7,384.2 L384.0,387.1Z M448.0,18.5 L458.7,18.0 L469.3,17.0 L480.0,15.3 L490.7,13.2 L501.3,10.5 L512.0,7.5 L512.0,63.9 L501.3,67.4 L490.7,70.7 L480.0,73.7 L469.3,76.3 L458.7,78.5 L448.0,80.2Z M448.0,139.5 L458.7,136.9 L469.3,133.9 L480.0,130.7 L490.7,127.2 L501.3,123.7 L512.0,120.2 L512.0,177.7 L501.3,180.7 L490.7,183.9 L480.0,187.2 L469.3,190.6 L458.7,194.0 L448.0,197.2Z M448.0,254.1 L458.7,250.8 L469.3,247.6 L480.0,244.5 L490.7,241.7 L501.3,239.3 L512.0,237.3 L512.0,299.6 L501.3,300.3 L490.7,301.6 L480.0,303.4 L469.3,305.7 L458.7,308.4 L448.0,311.3Z M512.0,63.9 L522.7,60.2 L533.3,56.6 L544.0,53.2 L554.7,50.0 L565.3,47.1 L576.0,44.7 L576.0,106.1 L565.3,107.2 L554.7,108.9 L544.0,111.1 L533.3,113.8 L522.7,116.9 L512.0,120.2Z M512.0,177.7 L522.7,175.2 L533.3,173.1 L544.0,171.5 L554.7,170.6 L565.3,170.3 L576.0,170.6 L576.0,238.3 L565.3,236.5 L554.7,235.4 L544.0,234.9 L533.3,235.1 L522.7,235.9 L512.0,237.3Z M512.0,299.6 L522.7,299.6 L533.3,300.1 L544.0,301.4 L554.7,303.2 L565.3,305.6 L576.0,308.6 L576.0,380.5 L565.3,376.8 L554.7,373.5 L544.0,370.5 L533.3,368.1 L522.7,366.2 L512.0,364.9Z M576.0,-13.9 L586.7,-16.9 L597.3,-19.5 L608.0,-21.5 L618.7,-22.8 L629.3,-23.5 L640.0,-23.5 L640.0,43.7 L629.3,42.1 L618.7,41.2 L608.0,41.0 L597.3,41.6 L586.7,42.8 L576.0,44.7Z M576.0,106.1 L586.7,105.6 L597.3,105.9 L608.0,106.9 L618.7,108.6 L629.3,110.9 L640.0,113.8 L640.0,186.0 L629.3,182.2 L618.7,178.7 L608.0,175.8 L597.3,173.4 L586.7,171.7 L576.0,170.6Z M576.0,238.3 L586.7,240.7 L597.3,243.7 L608.0,247.1 L618.7,250.9 L629.3,254.9 L640.0,259.1 L640.0,331.7 L629.3,327.8 L618.7,323.7 L608.0,319.7 L597.3,315.7 L586.7,312.0 L576.0,308.6Z M640.0,43.7 L650.7,45.9 L661.3,48.8 L672.0,52.3 L682.7,56.2 L693.3,60.4 L704.0,64.9 L704.0,138.4 L693.3,134.0 L682.7,129.6 L672.0,125.3 L661.3,121.1 L650.7,117.2 L640.0,113.8Z M640.0,186.0 L650.7,190.1 L661.3,194.4 L672.0,198.7 L682.7,202.9 L693.3,206.8 L704.0,210.4 L704.0,279.7 L693.3,277.4 L682.7,274.5 L672.0,271.1 L661.3,267.3 L650.7,263.3 L640.0,259.1Z M640.0,331.7 L650.7,335.3 L661.3,338.6 L672.0,341.3 L682.7,343.4 L693.3,344.9 L704.0,345.6 L704.0,407.7 L693.3,408.7 L682.7,409.0 L672.0,408.4 L661.3,407.2 L650.7,405.2 L640.0,402.6Z M704.0,-8.8 L714.7,-4.5 L725.3,0.0 L736.0,4.6 L746.7,9.0 L757.3,13.1 L768.0,16.9 L768.0,87.0 L757.3,84.6 L746.7,81.5 L736.0,77.8 L725.3,73.8 L714.7,69.4 L704.0,64.9Z M704.0,138.4 L714.7,142.5 L725.3,146.1 L736.0,149.1 L746.7,151.4 L757.3,153.0 L768.0,153.9 L768.0,216.9 L757.3,217.8 L746.7,217.9 L736.0,217.2 L725.3,215.8 L714.7,213.4 L704.0,210.4Z M704.0,279.7 L714.7,281.3 L725.3,282.0 L736.0,281.7 L746.7,280.7 L757.3,278.9 L768.0,276.4 L768.0,332.8 L757.3,336.6 L746.7,339.8 L736.0,342.5 L725.3,344.4 L714.7,345.5 L704.0,345.6Z M768.0,87.0 L778.7,88.8 L789.3,89.8 L800.0,90.0 L810.7,89.4 L821.3,88.0 L832.0,85.8 L832.0,142.9 L821.3,146.4 L810.7,149.4 L800.0,151.6 L789.3,153.2 L778.7,153.9 L768.0,153.9Z M768.0,216.9 L778.7,215.3 L789.3,212.9 L800.0,209.8 L810.7,206.2 L821.3,202.2 L832.0,197.9 L832.0,252.0 L821.3,256.5 L810.7,261.1 L800.0,265.4 L789.3,269.5 L778.7,273.2 L768.0,276.4Z M768.0,332.8 L778.7,328.7 L789.3,324.2 L800.0,319.7 L810.7,315.1 L821.3,310.7 L832.0,306.6 L832.0,363.3 L821.3,366.3 L810.7,369.9 L800.0,374.0 L789.3,378.3 L778.7,382.9 L768.0,387.4Z M832.0,25.5 L842.7,24.3 L853.3,22.3 L864.0,19.6 L874.7,16.3 L885.3,12.5 L896.0,8.3 L896.0,62.4 L885.3,67.0 L874.7,71.5 L864.0,75.7 L853.3,79.6 L842.7,83.0 L832.0,85.8Z M832.0,142.9 L842.7,139.0 L853.3,134.7 L864.0,130.2 L874.7,125.6 L885.3,121.1 L896.0,116.8 L896.0,172.8 L885.3,176.2 L874.7,180.1 L864.0,184.3 L853.3,188.8 L842.7,193.4 L832.0,197.9Z M832.0,252.0 L842.7,247.5 L853.3,243.4 L864.0,239.6 L874.7,236.3 L885.3,233.6 L896.0,231.7 L896.0,294.0 L885.3,294.3 L874.7,295.4 L864.0,297.2 L853.3,299.8 L842.7,302.9 L832.0,306.6Z M896.0,62.4 L906.7,57.9 L917.3,53.6 L928.0,49.6 L938.7,46.0 L949.3,43.0 L960.0,40.6 L960.0,102.1 L949.3,102.8 L938.7,104.3 L928.0,106.5 L917.3,109.4 L906.7,112.9 L896.0,116.8Z M896.0,172.8 L906.7,170.1 L917.3,168.0 L928.0,166.6 L938.7,166.0 L949.3,166.2 L960.0,167.3 L960.0,236.1 L949.3,233.5 L938.7,231.5 L928.0,230.4 L917.3,230.0 L906.7,230.4 L896.0,231.7Z M896.0,294.0 L906.7,294.5 L917.3,295.8 L928.0,297.9 L938.7,300.6 L949.3,303.9 L960.0,307.8 L960.0,381.3 L949.3,376.8 L938.7,372.5 L928.0,368.6 L917.3,365.2 L906.7,362.3 L896.0,360.1Z" Fill="#FF0D0D10"/>
        <Path Data="M0.0,3.7 L16.0,5.3 L32.0,6.7 L48.0,7.7 L64.0,8.2 L80.0,8.1 L96.0,7.4 L112.0,6.1 L128.0,4.2 L144.0,1.7 L160.0,-1.1 L176.0,-4.0 L192.0,-6.9 L208.0,-9.4 L224.0,-11.5 L240.0,-12.8 L256.0,-13.3 L272.0,-12.9 L288.0,-11.5 L304.0,-9.1 L320.0,-6.0 L336.0,-2.2 L352.0,2.0 L368.0,6.2 L384.0,10.3 L400.0,13.8 L416.0,16.4 L432.0,18.1 L448.0,18.5 L464.0,17.5 L480.0,15.3 L496.0,11.9 L512.0,7.5 L528.0,2.3 L544.0,-3.2 L560.0,-8.7 L576.0,-13.9 L592.0,-18.2 L608.0,-21.5 L624.0,-23.3 L640.0,-23.5 L656.0,-22.1 L672.0,-19.0 L688.0,-14.5 L704.0,-8.8 L720.0,-2.2 L736.0,4.6 L752.0,11.1 L768.0,16.9 L784.0,21.4 L800.0,24.5 L816.0,25.9 L832.0,25.5 L848.0,23.4 L864.0,19.6 L880.0,14.4 L896.0,8.3 L912.0,1.6 L928.0,-5.3 L944.0,-11.7 L960.0,-17.4 L960.0,381.3 L944.0,374.6 L928.0,368.6 L912.0,363.7 L896.0,360.1 L880.0,358.3 L864.0,358.2 L848.0,359.9 L832.0,363.3 L816.0,368.1 L800.0,374.0 L784.0,380.6 L768.0,387.4 L752.0,394.0 L736.0,399.9 L720.0,404.7 L704.0,407.7 L688.0,409.0 L672.0,408.4 L656.0,406.3 L640.0,402.6 L624.0,397.9 L608.0,392.3 L592.0,386.4 L576.0,380.5 L560.0,375.1 L544.0,370.5 L528.0,367.1 L512.0,364.9 L496.0,364.2 L480.0,364.8 L464.0,366.7 L448.0,369.7 L432.0,373.6 L416.0,378.0 L400.0,382.6 L384.0,387.1 L368.0,391.1 L352.0,394.5 L336.0,396.9 L320.0,398.3 L304.0,398.7 L288.0,398.0 L272.0,396.4 L256.0,394.0 L240.0,391.1 L224.0,387.9 L208.0,384.6 L192.0,381.5 L176.0,378.8 L160.0,376.7 L144.0,375.2 L128.0,374.5 L112.0,374.5 L96.0,375.1 L80.0,376.3 L64.0,378.0 L48.0,379.9 L32.0,381.9 L16.0,383.8 L0.0,385.5Z"><Path.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Offset="0.0000" Color="#3AFFFFFF"/><GradientStop Offset="0.0312" Color="#20FFFFFF"/><GradientStop Offset="0.0625" Color="#02000000"/><GradientStop Offset="0.0938" Color="#44000000"/><GradientStop Offset="0.1250" Color="#76000000"/><GradientStop Offset="0.1562" Color="#8B000000"/><GradientStop Offset="0.1875" Color="#7F000000"/><GradientStop Offset="0.2188" Color="#54000000"/><GradientStop Offset="0.2500" Color="#15000000"/><GradientStop Offset="0.2812" Color="#17FFFFFF"/><GradientStop Offset="0.3125" Color="#35FFFFFF"/><GradientStop Offset="0.3438" Color="#45FFFFFF"/><GradientStop Offset="0.3750" Color="#45FFFFFF"/><GradientStop Offset="0.4062" Color="#34FFFFFF"/><GradientStop Offset="0.4375" Color="#16FFFFFF"/><GradientStop Offset="0.4688" Color="#17000000"/><GradientStop Offset="0.5000" Color="#56000000"/><GradientStop Offset="0.5312" Color="#80000000"/><GradientStop Offset="0.5625" Color="#8B000000"/><GradientStop Offset="0.5938" Color="#75000000"/><GradientStop Offset="0.6250" Color="#42000000"/><GradientStop Offset="0.6562" Color="#00000000"/><GradientStop Offset="0.6875" Color="#21FFFFFF"/><GradientStop Offset="0.7188" Color="#3BFFFFFF"/><GradientStop Offset="0.7500" Color="#47FFFFFF"/><GradientStop Offset="0.7812" Color="#41FFFFFF"/><GradientStop Offset="0.8125" Color="#2CFFFFFF"/><GradientStop Offset="0.8438" Color="#0CFFFFFF"/><GradientStop Offset="0.8750" Color="#2C000000"/><GradientStop Offset="0.9062" Color="#66000000"/><GradientStop Offset="0.9375" Color="#87000000"/><GradientStop Offset="0.9688" Color="#88000000"/><GradientStop Offset="1.0000" Color="#68000000"/></LinearGradientBrush></Path.Fill></Path>
      </Canvas>
      <Rectangle Width="878" Height="698" Fill="{DynamicResource Extra}"/>
    </Canvas>
    <Grid Margin="17,0,17,14">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent" Height="72" Margin="0">
        <StackPanel x:Name="HomeTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0">
          <Border Background="{DynamicResource Extra2}" Padding="14,3" VerticalAlignment="Center"><Border.RenderTransform><SkewTransform AngleX="-10"/></Border.RenderTransform><StackPanel Orientation="Horizontal"><TextBlock Text="RACE MODE" FontFamily="{DynamicResource HeadFont}" FontSize="27" Foreground="{DynamicResource Head}" VerticalAlignment="Center" FontStyle="Italic"/><TextBlock Text="5.5.1" FontSize="13" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,5,0,0"/></StackPanel></Border>
        </StackPanel>
        <StackPanel x:Name="SetupTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="4,0,0,0" Visibility="Collapsed">
          <TextBlock Text="SETUP" FontFamily="{DynamicResource HeadFont}" FontSize="27" FontStyle="Italic" Foreground="{DynamicResource Head}" VerticalAlignment="Center"/>
          <TextBlock x:Name="SetupIntro" FontSize="13.5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,7,0,0" Visibility="{Binding Visibility, ElementName=SetupPage}"/>
        </StackPanel>
        <Border Background="{DynamicResource Extra2}" CornerRadius="8" Padding="8,5" HorizontalAlignment="Right" VerticalAlignment="Center">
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
        <Grid.ColumnDefinitions><ColumnDefinition Width="288"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

        <!-- The modes -->
        <DockPanel x:Name="Cards" Margin="0">
          <Button x:Name="CloseCard" DockPanel.Dock="Bottom" Style="{StaticResource CloseMode}" Margin="0,8,0,0"
                  ToolTip="Closes your racing apps when you are done for the day">
            <Grid Margin="18,0,12,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M20 4V16M13.5 8.5A11 11 0 1 0 26.5 8.5" Stroke="{DynamicResource CloseSim}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="Close All Apps" FontSize="16.5" FontWeight="Bold"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" DockPanel.Dock="Bottom" Style="{StaticResource SwitchMode}" Margin="0,8,0,0"
                  ToolTip="Closes your apps, then goes back to your main monitor">
            <Grid Margin="18,0,12,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M7 11H31M25 5L31 11L25 17M33 24H9M15 18L9 24L15 30" Stroke="{DynamicResource Lime}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="Back to normal screen" FontSize="13.5" FontWeight="Bold"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="QuietCard" DockPanel.Dock="Bottom" Style="{StaticResource QuietMode}" Margin="0,8,0,0"
                  ToolTip="Closes background programs and turns on Do Not Disturb. Goes off again with Close All Apps, or when you change mode. Right-click to choose what it closes.">
            <Grid Margin="18,0,18,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M10 25H30L27.5 21V14A7.5 7.5 0 0 0 12.5 14V21ZM17.5 28.5A2.6 2.6 0 0 0 22.5 28.5M6 4L34 31" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,8,0"><TextBlock Text="Quiet PC" FontSize="13.5" FontWeight="Bold"/></Viewbox>
              <TextBlock x:Name="QuietState" Grid.Column="2" Text="Off" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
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
                  <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="New mode" FontSize="14" FontWeight="Bold"/></Viewbox>
                </Grid>
              </Button>
            </StackPanel>
          </ScrollViewer>
        </DockPanel>

        <!-- Your apps -->
        <Border x:Name="LogPanel" Grid.Column="2" Background="{DynamicResource Board}" BorderBrush="{DynamicResource TileEdge}" BorderThickness="1" CornerRadius="14" Padding="18,16,18,18">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="0,0,0,9">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0,0,0">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On" Height="32" Padding="13,0"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Height="32" Padding="13,0" Margin="6,0,0,0"/>
              </StackPanel>
              <StackPanel VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="StatusText" Text="Pick a mode" FontSize="20" FontWeight="Bold" Foreground="{DynamicResource StatusInk}"/></Viewbox>
                <TextBlock x:Name="StatusDetail" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
              </StackPanel>
            </DockPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" Margin="0,0,0,8" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <DockPanel x:Name="Tools" DockPanel.Dock="Bottom" Margin="0,12,0,0" LastChildFill="False">
              <Button x:Name="CheckButton" Style="{StaticResource Pill}" Content="Check apps" Height="42" FontSize="13" Padding="13,0" ToolTip="Looks for every app and tells you what is running. Changes nothing."/>
              <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Content="Desktop shortcuts" Height="42" FontSize="13" Padding="13,0" Margin="7,0,0,0" ToolTip="Puts an icon on your desktop for every mode"/>
              <Button x:Name="ReportButton" Style="{StaticResource Pill}" Content="Report a problem" Height="42" FontSize="13" Padding="13,0" Margin="7,0,0,0"/>
              <Button x:Name="SetupButton" Style="{StaticResource Primary}" Content="Setup" Height="42" FontSize="14" Padding="20,0" DockPanel.Dock="Right"/>
            </DockPanel>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="-1,-1,-1,0">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="2" VerticalAlignment="Top" Margin="1,1,-7,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="2,4,10,0"/>
                  <TextBlock x:Name="QuietNote" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,4,10,4" Visibility="Collapsed"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="14">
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
          <Border x:Name="ModePanel" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,9,18,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="62"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Grid.ColumnSpan="2" Margin="0,0,0,5">
                <CheckBox x:Name="HeadsetBox" Style="{StaticResource Tick}" Content="Uses a VR headset" DockPanel.Dock="Right" VerticalAlignment="Center"
                          ToolTip="With this on, your headset apps stay open in this mode. Without it, they are closed."/>
                <TextBlock Text="This mode" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}"/>
              </DockPanel>
              <TextBlock Text="Name" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <Border Grid.Row="1" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="14" Height="30" Padding="12,0" Margin="0,2">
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
          <Border x:Name="ScreenPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,9,18,8">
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
        <Border x:Name="SoundPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,6,12,6">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock Text="Sound" FontSize="18" FontWeight="Medium" Foreground="{DynamicResource Lime}" VerticalAlignment="Center" Margin="0,0,20,0"/>
            <TextBlock Text="Speakers" Grid.Column="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,10,0"/>
            <ComboBox x:Name="SoundOut" Grid.Column="2"/>
            <TextBlock Text="Microphone" Grid.Column="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="18,0,10,0"/>
            <ComboBox x:Name="SoundIn" Grid.Column="4"/>
          </Grid>
        </Border>
        <Border x:Name="QuietPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" CornerRadius="18" Padding="18,7,12,7">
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
        <Border x:Name="OptionsPanel" Grid.Row="1" VerticalAlignment="Top" Background="{DynamicResource Panel}" CornerRadius="18" Padding="20,14">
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
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="14" Height="40" Padding="18,0" Margin="0,0,0,10">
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
        Margin="0,0,0,8">
  <Grid Margin="16,0,12,0">
    <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Viewbox Grid.Column="0" Width="41" Height="29" VerticalAlignment="Center">
      <Canvas Width="48" Height="34">
        <Path x:Name="Icon" StrokeThickness="2.8" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource LitText}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
        <Path x:Name="IconFine" StrokeThickness="2.2" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource LitText}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
      </Canvas>
    </Viewbox>
    <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="12,0,0,0">
      <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="Title" FontWeight="Bold"><TextBlock.Style><Style TargetType="TextBlock"><Setter Property="FontSize" Value="15.5"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="FontSize" Value="18.5"/></DataTrigger></Style.Triggers></Style></TextBlock.Style></TextBlock></Viewbox>
      <TextBlock x:Name="Badge" Text="Last used" FontSize="12" Foreground="{DynamicResource LitText}" Margin="0,1,0,0" Visibility="Collapsed"/>
    </StackPanel>
  </Grid>
</Button>
'@

# One line in the app list.
$RowXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="17" Height="34" Margin="0,0,6,4" Padding="18,0,10,0">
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
        Background="{DynamicResource Panel}" CornerRadius="18" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="280"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="ValueFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="14" Height="30" Margin="6,0" Padding="12,0">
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

# One program on the Quiet PC screen.
$PickXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="18" Margin="0,0,6,5" Padding="18,8,10,8">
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
        Background="{DynamicResource TileBg}" BorderBrush="{DynamicResource TileEdge}" BorderThickness="1"
        CornerRadius="12" Height="44" Margin="0,0,8,8" Padding="14,0,8,0">
  <DockPanel>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <Border x:Name="Lamp" DockPanel.Dock="Left" Width="9" Height="9" CornerRadius="5" Background="{DynamicResource LampOff}" VerticalAlignment="Center" Margin="0,0,10,0"/>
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
            $script:Window.FontFamily = New-Object System.Windows.Media.FontFamily($base, './#Poppins, Segoe UI')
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

function Set-HomeLook([string]$Id) { }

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
