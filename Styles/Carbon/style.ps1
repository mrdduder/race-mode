# Race Mode style "Carbon": cut corners, carbon weave and italic lettering (the 3.0 look).
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Carbon 5.5.1'        # ends the names of this style's desktop icons
$ModeCaps = $false              # mode names in capitals

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FF080A09"/>
  <SolidColorBrush x:Key="Panel" Color="#FF12170F"/>
  <SolidColorBrush x:Key="ButtonBack" Color="#FF1D2516"/>
  <SolidColorBrush x:Key="Hover" Color="#FF2A371D"/>
  <SolidColorBrush x:Key="Line" Color="#FF333F28"/>
  <SolidColorBrush x:Key="Lime" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="Text" Color="#FFF4F7EF"/>
  <SolidColorBrush x:Key="Soft" Color="#FFAAB8A0"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFC4E86A"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF080A09"/>
  <SolidColorBrush x:Key="Track" Color="#FF2C3524"/>
  <SolidColorBrush x:Key="Knob" Color="#FF8C9884"/>
  <SolidColorBrush x:Key="OnKnob" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF46553E"/>
  <SolidColorBrush x:Key="Pick" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="LogText" Color="#FFCDE8AA"/>
  <SolidColorBrush x:Key="PlateFill" Color="#FF202918"/>
  <SolidColorBrush x:Key="Stripe" Color="#FF6F8260"/>
  <SolidColorBrush x:Key="ClosePlate" Color="#FF331818"/>
  <SolidColorBrush x:Key="CloseStripe" Color="#FFFF5A5A"/>
  <SolidColorBrush x:Key="CloseDetail" Color="#FFE3C4C4"/>
  <LinearGradientBrush x:Key="Accent" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FFF4F7EF" Offset="0.65"/><GradientStop Color="#FFC2C8BD" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="Bright" StartPoint="0,0" EndPoint="1,0.4"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFE9F5C8" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FF56664A" Offset="0"/><GradientStop Color="#FF222B1A" Offset="0.5"/><GradientStop Color="#FF56664A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardOnEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFA9E015" Offset="0"/><GradientStop Color="#FF4D6A00" Offset="0.5"/><GradientStop Color="#FFF4F7EF" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFA33A3A" Offset="0"/><GradientStop Color="#FF3A1B1B" Offset="0.5"/><GradientStop Color="#FFA33A3A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF192012" Offset="0"/><GradientStop Color="#FF0D100C" Offset="0.75"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FF241212" Offset="0"/><GradientStop Color="#FF100C0C" Offset="0.75"/></LinearGradientBrush>
  <RadialGradientBrush x:Key="CardOnFill" Center="0.5,0.28" GradientOrigin="0.5,0.28" RadiusX="0.85" RadiusY="0.65"><GradientStop Color="#FF35500A" Offset="0"/><GradientStop Color="#FF10150C" Offset="1"/></RadialGradientBrush>
  <RadialGradientBrush x:Key="TopGlow" Center="0.14,-0.04" GradientOrigin="0.14,-0.04" RadiusX="0.65" RadiusY="0.45"><GradientStop Color="#5779A600" Offset="0"/><GradientStop Color="#0079A600" Offset="1"/></RadialGradientBrush>
  <DrawingBrush x:Key="Weave" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute" Viewbox="0,0,6,6" ViewboxUnits="Absolute">
    <DrawingBrush.Drawing><GeometryDrawing Geometry="M 0,6 L 6,0"><GeometryDrawing.Pen><Pen Brush="#0AFFFFFF" Thickness="1.4"/></GeometryDrawing.Pen></GeometryDrawing></DrawingBrush.Drawing>
  </DrawingBrush>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFEEF1EB"/>
  <SolidColorBrush x:Key="Panel" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="ButtonBack" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Hover" Color="#FFE4EFCB"/>
  <SolidColorBrush x:Key="Line" Color="#FFC5CEBB"/>
  <SolidColorBrush x:Key="Lime" Color="#FF4F6D00"/>
  <SolidColorBrush x:Key="Text" Color="#FF151A10"/>
  <SolidColorBrush x:Key="Soft" Color="#FF4D5645"/>
  <SolidColorBrush x:Key="Ink" Color="#FF0A0C0B"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF4F6D00"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF1D2A05"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFF6F8F3"/>
  <SolidColorBrush x:Key="Track" Color="#FFC3CBBA"/>
  <SolidColorBrush x:Key="Knob" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="OnKnob" Color="#FFFFFFFF"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFAEB9A2"/>
  <SolidColorBrush x:Key="Pick" Color="#FF8CBF05"/>
  <SolidColorBrush x:Key="LogText" Color="#FF3D5400"/>
  <SolidColorBrush x:Key="PlateFill" Color="#FFE3E8DC"/>
  <SolidColorBrush x:Key="Stripe" Color="#FFA9B59C"/>
  <SolidColorBrush x:Key="ClosePlate" Color="#FFF8E1E1"/>
  <SolidColorBrush x:Key="CloseStripe" Color="#FFD64545"/>
  <SolidColorBrush x:Key="CloseDetail" Color="#FF8A3A3A"/>
  <LinearGradientBrush x:Key="Accent" StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#FF4F6D00" Offset="0"/><GradientStop Color="#FF79A600" Offset="0.65"/><GradientStop Color="#FF7F8876" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="Bright" StartPoint="0,0" EndPoint="1,0.4"><GradientStop Color="#FF8CBF05" Offset="0"/><GradientStop Color="#FFCBE47E" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFC9D1C0" Offset="0"/><GradientStop Color="#FFDDE3D6" Offset="0.5"/><GradientStop Color="#FFC9D1C0" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardOnEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FF79A600" Offset="0"/><GradientStop Color="#FF4F6D00" Offset="0.5"/><GradientStop Color="#FFA9C75A" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseEdge" StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#FFDF9C9C" Offset="0"/><GradientStop Color="#FFF0CACA" Offset="0.5"/><GradientStop Color="#FFDF9C9C" Offset="1"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CardFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFFFFF" Offset="0"/><GradientStop Color="#FFF4F6F1" Offset="0.75"/></LinearGradientBrush>
  <LinearGradientBrush x:Key="CloseFill" StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFF8F8" Offset="0"/><GradientStop Color="#FFFDEEEE" Offset="0.75"/></LinearGradientBrush>
  <RadialGradientBrush x:Key="CardOnFill" Center="0.5,0.28" GradientOrigin="0.5,0.28" RadiusX="0.85" RadiusY="0.65"><GradientStop Color="#FFEAF6C6" Offset="0"/><GradientStop Color="#FFFFFFFF" Offset="1"/></RadialGradientBrush>
  <RadialGradientBrush x:Key="TopGlow" Center="0.14,-0.04" GradientOrigin="0.14,-0.04" RadiusX="0.65" RadiusY="0.45"><GradientStop Color="#3879A600" Offset="0"/><GradientStop Color="#0079A600" Offset="1"/></RadialGradientBrush>
  <DrawingBrush x:Key="Weave" TileMode="Tile" Viewport="0,0,6,6" ViewportUnits="Absolute" Viewbox="0,0,6,6" ViewboxUnits="Absolute">
    <DrawingBrush.Drawing><GeometryDrawing Geometry="M 0,6 L 6,0"><GeometryDrawing.Pen><Pen Brush="#09000000" Thickness="1.4"/></GeometryDrawing.Pen></GeometryDrawing></DrawingBrush.Drawing>
  </DrawingBrush>
</ResourceDictionary>
'@
}

$MainXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Race Mode" Width="880" Height="700" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        FontFamily="Bahnschrift, Segoe UI" FontStretch="SemiCondensed" FontSize="13.5" UseLayoutRounding="True">
  <Window.Resources>
    <!-- The buttons down the side of the main screen -->
    <Style x:Key="Mode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="Height" Value="58"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1.5"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="1,15,0,1" Fill="{DynamicResource Stripe}"/>
              <Grid x:Name="Shade" Visibility="Collapsed" Margin="2,16,16,2" Background="{DynamicResource Track}" Opacity="0.35"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Fill" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource CardOnEdge}"/>
                <Setter TargetName="Stripe" Property="Fill" Value="#FFE4FF9A"/>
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
          <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="NewMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource DetailText}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="Height" Value="46"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1.5"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="1,15,0,1" Fill="{DynamicResource Stripe}"/>
              <Grid x:Name="Shade" Visibility="Collapsed" Margin="2,16,16,2" Background="{DynamicResource Track}" Opacity="0.35"/>
              <ContentPresenter/>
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
      <Setter Property="Foreground" Value="{DynamicResource DetailText}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="Height" Value="50"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1.5"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="1,15,0,1" Fill="{DynamicResource Stripe}"/>
              <Grid x:Name="Shade" Visibility="Collapsed" Margin="2,16,16,2" Background="{DynamicResource Track}" Opacity="0.35"/>
              <ContentPresenter/>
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
      <Setter Property="Foreground" Value="{DynamicResource DetailText}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="Height" Value="46"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1.5"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="1,15,0,1" Fill="{DynamicResource Stripe}"/>
              <Grid x:Name="Shade" Visibility="Collapsed" Margin="2,16,16,2" Background="{DynamicResource Track}" Opacity="0.35"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Fill" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource CardOnEdge}"/>
                <Setter TargetName="Stripe" Property="Fill" Value="#FFE4FF9A"/>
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
        <Trigger Property="Tag" Value="On"><Setter Property="Foreground" Value="{DynamicResource Ink}"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="CloseMode" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
      <Setter Property="BorderThickness" Value="1.5"/>
      <Setter Property="Height" Value="60"/>
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="VerticalContentAlignment" Value="Stretch"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1.5"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="1,15,0,1" Fill="{DynamicResource CloseStripe}"/>
              <Grid x:Name="Shade" Visibility="Collapsed" Margin="2,16,16,2" Background="{DynamicResource Track}" Opacity="0.35"/>
              <ContentPresenter/>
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
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource ButtonBack}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Line}"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="38"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent">
              <Canvas>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="1"/>
              </Canvas>
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource Lime}"/>
                <Setter TargetName="Face" Property="StrokeThickness" Value="2"/>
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
      <Setter Property="Background" Value="{DynamicResource Bright}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Bright}"/>
      <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
      <Setter Property="FontSize" Value="17"/>
      <Setter Property="FontWeight" Value="Bold"/>
    </Style>

    <Style x:Key="Tab" TargetType="Button" BasedOn="{StaticResource Pill}">
      <Setter Property="Height" Value="24"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Padding" Value="14,0"/>
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Background" Value="{DynamicResource Bright}"/>
          <Setter Property="BorderBrush" Value="{DynamicResource Bright}"/>
          <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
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
              <Border x:Name="Box" Width="18" Height="18" CornerRadius="2" BorderThickness="1.5"
                      BorderBrush="{DynamicResource Lime}" Background="{DynamicResource FieldBack}">
                <Path x:Name="Mark" Data="M 2,7 L 6,11 13,3" Stroke="{DynamicResource Ink}" StrokeThickness="2.5" Visibility="Hidden"/>
              </Border>
              <ContentPresenter Margin="7,0,0,0" VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Box" Property="Background" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Mark" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Box" Property="BorderThickness" Value="2.5"/>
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
      <Setter Property="FontSize" Value="16"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Face" Background="Transparent" CornerRadius="8">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource Hover}"/>
                <Setter Property="Foreground" Value="{DynamicResource Text}"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style TargetType="CheckBox">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
      <Setter Property="HorizontalAlignment" Value="Center"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <Grid Width="44" Height="24" Background="Transparent">
              <Path x:Name="Track" Data="M 0,1 L 44,1 44,23 0,23 Z" Fill="{DynamicResource Track}"/>
              <Path x:Name="Knob" Data="M 0,0 L 16,0 16,16 0,16 Z" Margin="3,0" Fill="{DynamicResource Knob}"
                    HorizontalAlignment="Left" VerticalAlignment="Center"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Track" Property="Fill" Value="{DynamicResource Accent}"/>
                <Setter TargetName="Knob" Property="HorizontalAlignment" Value="Right"/>
                <Setter TargetName="Knob" Property="Fill" Value="{DynamicResource OnKnob}"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Track" Property="Opacity" Value="0.85"/>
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
            <Border x:Name="Row" Background="Transparent" Padding="12,6">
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
                    <Border x:Name="Box" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2">
                      <Path Data="M 0 0 L 4 4 L 8 0" Stroke="{DynamicResource Lime}" StrokeThickness="2"
                            HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,12,0"/>
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="Box" Property="BorderBrush" Value="{DynamicResource Lime}"/>
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <ContentPresenter IsHitTestVisible="False" Margin="12,0,28,0" VerticalAlignment="Center"
                                Content="{TemplateBinding SelectionBoxItem}"/>
              <Popup x:Name="PART_Popup" Placement="Bottom" AllowsTransparency="True" Focusable="False"
                     IsOpen="{TemplateBinding IsDropDownOpen}">
                <Border Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="2" Padding="0,4"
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
                        <Border Background="{DynamicResource Thumb}" CornerRadius="1" Margin="2,0"/>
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="20"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Border Background="{DynamicResource Weave}" CornerRadius="19" IsHitTestVisible="False"/>
    <Border Background="{DynamicResource TopGlow}" CornerRadius="19" IsHitTestVisible="False"/>
    <Grid Margin="22,0,22,18">
      <Grid.RowDefinitions>
        <RowDefinition Height="70"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent">
        <StackPanel x:Name="HomeTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left">
          <StackPanel Orientation="Horizontal" Margin="8,0,12,0" VerticalAlignment="Center">
            <StackPanel.RenderTransform><SkewTransform AngleX="-20"/></StackPanel.RenderTransform>
            <Rectangle Width="7" Height="28" Fill="#FF79A600"/>
            <Rectangle Width="5" Height="28" Fill="#FFB9D96A" Margin="4,0,0,0"/>
            <Rectangle Width="3" Height="28" Fill="{DynamicResource Stripe}" Margin="4,0,0,0"/>
          </StackPanel>
          <TextBlock FontSize="31" FontWeight="Bold" FontStyle="Italic" VerticalAlignment="Center">
            <Run Text="RACE "/><Run Text="MODE" Foreground="{DynamicResource Accent}"/>
          </TextBlock>
          <TextBlock Text="5.5.1" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,3,0,0"/>
        </StackPanel>
        <StackPanel x:Name="SetupTitle" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="8,0,0,0" Visibility="Collapsed">
          <TextBlock Text="SETUP" FontSize="31" FontWeight="Bold" FontStyle="Italic" Foreground="{DynamicResource Text}" VerticalAlignment="Center"/>
          <TextBlock x:Name="SetupIntro" FontSize="13.5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,7,0,0" Visibility="{Binding Visibility, ElementName=SetupPage}"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <Button x:Name="UpdateButton" Style="{StaticResource Primary}" Height="30" FontSize="13.5" Margin="0,0,12,0" Visibility="Collapsed"/>
          <TextBlock x:Name="StyleLabel" Text="Style" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,8,0"/>
          <Button x:Name="StylePick" Style="{StaticResource Pill}" Height="30" FontSize="13.5" Padding="14,0" Margin="0,0,12,0"
                  VerticalAlignment="Center" ToolTip="See every style and pick one"/>
          <Button x:Name="OptionsButton" Style="{StaticResource Pill}" Content="Options" Height="30" FontSize="13" Padding="14,0" Margin="0,0,10,0" VerticalAlignment="Center"
                  ToolTip="Colors, updates and closing" Visibility="{Binding Visibility, ElementName=SetupPage}"/>
          <Button x:Name="MinButton" Style="{StaticResource Chrome}" Content="&#x2013;" ToolTip="Minimize"/>
          <Button x:Name="CloseButton" Style="{StaticResource Chrome}" Content="&#x2715;" ToolTip="Close"/>
        </StackPanel>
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
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M20 4V16M13.5 8.5A11 11 0 1 0 26.5 8.5" Stroke="{DynamicResource CloseStripe}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="Close All Apps" FontSize="21" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" DockPanel.Dock="Bottom" Style="{StaticResource SwitchMode}" Margin="0,8,0,0"
                  ToolTip="Closes your apps, then goes back to your main monitor">
            <Grid Margin="18,0,12,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M7 11H31M25 5L31 11L25 17M33 24H9M15 18L9 24L15 30" Stroke="{DynamicResource DetailText}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="Back to normal screen" FontSize="16.5" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
            </Grid>
          </Button>
          <Button x:Name="QuietCard" DockPanel.Dock="Bottom" Style="{StaticResource QuietMode}" Margin="0,8,0,0"
                  ToolTip="Closes background programs and turns on Do Not Disturb. Goes off again with Close All Apps, or when you change mode. Right-click to choose what it closes.">
            <Grid Margin="18,0,18,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M10 25H30L27.5 21V14A7.5 7.5 0 0 0 12.5 14V21ZM17.5 28.5A2.6 2.6 0 0 0 22.5 28.5M6 4L34 31" Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
              <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,8,0"><TextBlock Text="Quiet PC" FontSize="16.5" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
              <TextBlock x:Name="QuietState" Grid.Column="2" Text="Off" FontSize="16.5" FontWeight="Bold" FontStyle="Italic" VerticalAlignment="Center"/>
            </Grid>
          </Button>
          <ScrollViewer x:Name="ModeScroll" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Focusable="False">
            <StackPanel>
              <StackPanel x:Name="ModeList"/>
              <Button x:Name="NewCard" Style="{StaticResource NewMode}" Margin="0"
                      ToolTip="Make a mode of your own, with its own screen, sim and apps">
                <Grid Margin="18,0,12,0">
                  <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                  <Viewbox Width="30" Height="26" VerticalAlignment="Center"><Canvas Width="40" Height="34"><Path Data="M20 7V27M10 17H30" Stroke="{DynamicResource DetailText}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/></Canvas></Viewbox>
                  <Viewbox Grid.Column="1" StretchDirection="DownOnly" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="14,0,0,0"><TextBlock Text="New mode" FontSize="17" FontWeight="Bold" FontStyle="Italic"/></Viewbox>
                </Grid>
              </Button>
            </StackPanel>
          </ScrollViewer>
        </DockPanel>

        <!-- Your apps -->
        <Border x:Name="LogPanel" Grid.Column="2" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Thumb}" BorderThickness="0,2,0,0" CornerRadius="0" Padding="18,16,18,18">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="0,0,0,9">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center" Margin="10,0,0,0">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On" Height="26" Padding="13,0"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Height="26" Padding="13,0" Margin="6,0,0,0"/>
              </StackPanel>
              <StackPanel VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="StatusText" Text="Pick a mode" FontSize="23" FontWeight="Bold" FontStyle="Italic" Foreground="{DynamicResource Text}"/></Viewbox>
                <TextBlock x:Name="StatusDetail" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
              </StackPanel>
            </DockPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" Margin="0,0,0,8" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <DockPanel x:Name="Tools" DockPanel.Dock="Bottom" Margin="0,12,0,0" LastChildFill="False">
              <Button x:Name="CheckButton" Style="{StaticResource Pill}" Content="Check apps" Height="42" FontSize="14.5" Padding="15,0" ToolTip="Looks for every app and tells you what is running. Changes nothing."/>
              <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Content="Desktop shortcuts" Height="42" FontSize="14.5" Padding="15,0" Margin="7,0,0,0" ToolTip="Puts an icon on your desktop for every mode"/>
              <Button x:Name="ReportButton" Style="{StaticResource Pill}" Content="Report a problem" Height="42" FontSize="14.5" Padding="15,0" Margin="7,0,0,0"/>
              <Button x:Name="SetupButton" Style="{StaticResource Primary}" Content="Setup" Height="42" FontSize="17" Padding="20,0" DockPanel.Dock="Right"/>
            </DockPanel>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="-1,-1,-1,0">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="2" VerticalAlignment="Top" Margin="1,1,-5,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" TextWrapping="Wrap" Margin="2,4,10,0"/>
                  <TextBlock x:Name="QuietNote" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,4,10,4" Visibility="Collapsed"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed">
                <Grid>
                  <Grid.RowDefinitions>
                    <RowDefinition x:Name="LogRow" Height="*"/>
                    <RowDefinition Height="Auto"/>
                  </Grid.RowDefinitions>
                  <TextBox x:Name="LogBox" Visibility="Collapsed" IsReadOnly="True" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource LogText}"
                           FontFamily="Consolas" FontStretch="Normal" FontSize="12" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Margin="12,6,8,8"/>
                  <StackPanel x:Name="PinHelp" Grid.Row="1" Visibility="Collapsed" Margin="14,0,14,6">
                    <TextBlock Text="Now that your shortcuts have been created, to make this run as a 1-click option:" FontSize="16.5" FontWeight="Bold"
                               Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="0,0,0,3"/>
                    <TextBlock FontSize="13.5" Foreground="{DynamicResource Text}" Margin="4,2,0,2"><Run Text="1.  Right-click a Race Mode icon on your desktop."/></TextBlock>
                    <TextBlock FontSize="13.5" Foreground="{DynamicResource Text}" Margin="4,2,0,2"><Run Text="2.  Click "/><Run Text="Show more options" FontWeight="Bold"/><Run Text=" (Windows 11)."/></TextBlock>
                    <TextBlock FontSize="13.5" Foreground="{DynamicResource Text}" Margin="4,2,0,2"><Run Text="3.  Click "/><Run Text="Pin to taskbar" FontWeight="Bold"/><Run Text="."/></TextBlock>
                    <TextBlock Text="Repeat for each mode you want. Once pinned, you can delete the desktop icon." FontSize="13.5" Foreground="{DynamicResource Text}" TextWrapping="Wrap" Margin="0,3,0,0"/>
                  </StackPanel>
                </Grid>
              </Border>
            </Grid>
          </DockPanel>
        </Border>
      </Grid>

      <!-- Setup -->
      <Grid x:Name="SetupPage" Grid.Row="1" Visibility="Collapsed">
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
          <Border x:Name="ModePanel" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="18,9,18,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="62"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Grid.ColumnSpan="2" Margin="0,0,0,5">
                <CheckBox x:Name="HeadsetBox" Style="{StaticResource Tick}" Content="Uses a VR headset" DockPanel.Dock="Right" VerticalAlignment="Center"
                          ToolTip="With this on, your headset apps stay open in this mode. Without it, they are closed."/>
                <TextBlock Text="This mode" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
              </DockPanel>
              <TextBlock Text="Name" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
              <Border Grid.Row="1" Grid.Column="1" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Padding="8,0" Margin="0,2">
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
          <Border x:Name="ScreenPanel" Grid.Column="2" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="18,9,18,8">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="100"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <DockPanel Grid.ColumnSpan="2" Margin="0,0,0,5">
                <Button x:Name="NumbersButton" Style="{StaticResource Pill}" Content="Show screen numbers" DockPanel.Dock="Right" Height="24" FontSize="11.5" Padding="11,0" VerticalAlignment="Center"/>
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" Margin="0,0,10,0"><TextBlock x:Name="ScreenTitle" Text="Screen settings" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/></Viewbox>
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
                <Button x:Name="TriplesButton" Grid.Column="2" Style="{StaticResource Pill}" Height="32" FontSize="13" Padding="9,0">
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
        <Border x:Name="SoundPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="18,6,12,6">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock Text="Sound" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" VerticalAlignment="Center" Margin="0,0,20,0"/>
            <TextBlock Text="Speakers" Grid.Column="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,10,0"/>
            <ComboBox x:Name="SoundOut" Grid.Column="2"/>
            <TextBlock Text="Microphone" Grid.Column="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="18,0,10,0"/>
            <ComboBox x:Name="SoundIn" Grid.Column="4"/>
          </Grid>
        </Border>
        <Border x:Name="QuietPanel" Margin="0,8,0,0" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="18,7,12,7">
          <DockPanel LastChildFill="False">
            <TextBlock Text="Quiet PC" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" VerticalAlignment="Center" DockPanel.Dock="Left"/>
            <CheckBox x:Name="QuietAuto" Style="{StaticResource Tick}" Content="Turn on Quiet PC with this mode" DockPanel.Dock="Left" VerticalAlignment="Center" Margin="20,1,0,0"
                      ToolTip="Closes background programs and turns on Do Not Disturb when this mode starts. Close All Apps puts everything back."/>
            <Button x:Name="QuietButton" Style="{StaticResource Pill}" Content="Choose what it closes" DockPanel.Dock="Right" Height="30" FontSize="12.5" Padding="14,0" VerticalAlignment="Center"
                    ToolTip="See what was found on this PC, and pick what Quiet PC may close"/>
          </DockPanel>
        </Border>
        </StackPanel>

        <DockPanel Grid.Row="4" Margin="0,10,0,6" LastChildFill="False">
          <TextBlock Text="Your apps" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Text}" VerticalAlignment="Center" Margin="0"/>
          <Button x:Name="AddButton" Style="{StaticResource Pill}" Content="+  Add app" DockPanel.Dock="Right" Padding="16,0"/>
          <Button x:Name="FindButton" Style="{StaticResource Pill}" Content="Find installed apps" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0"/>
          <Button x:Name="HelpButton" Style="{StaticResource Pill}" Content="Can't find one?" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0"/>
          <Button x:Name="ProfilesButton" Style="{StaticResource Pill}" Content="App profiles" DockPanel.Dock="Right" Padding="16,0" Margin="0,0,8,0" Visibility="Collapsed"
                  ToolTip="Pick which profile an app loads in this mode"/>
        </DockPanel>

        <Grid x:Name="AppHead" Grid.Row="5" Margin="14,0,30,4">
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
      <Grid x:Name="OptionsPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <TextBlock Text="Options for every mode" FontSize="24" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="10,0,10,12"/>
        <Border x:Name="OptionsPanel" Grid.Row="1" VerticalAlignment="Top" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="20,14">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="30"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <StackPanel>
              <TextBlock Text="Colors" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
              <WrapPanel Margin="0,7,0,20">
                <CheckBox x:Name="LightBox" Style="{StaticResource Tick}" Content="Light mode" Margin="0,0,26,0"/>
                <CheckBox x:Name="MatchBox" Style="{StaticResource Tick}" Content="Match Windows" ToolTip="Switch between light and dark automatically, following the Windows app color setting"/>
              </WrapPanel>
              <TextBlock Text="Your main monitor" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
              <ComboBox x:Name="NormalPick" Margin="0,7,0,0"/>
              <Grid Margin="0,6,0,0">
                <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="140"/></Grid.ColumnDefinitions>
                <ComboBox x:Name="NormalScreen"/>
                <ComboBox x:Name="NormalScale" Grid.Column="1" Margin="6,0,0,0"/>
              </Grid>
              <Button x:Name="NormalNow" Style="{StaticResource Pill}" Content="Use my screen as it is now" HorizontalAlignment="Left" Height="32" FontSize="13" Padding="14,0" Margin="0,8,0,0"/>
              <CheckBox x:Name="NormalSides" Style="{StaticResource Tick}" Content="Turn the side screens off" HorizontalAlignment="Left" Margin="0,8,0,0"/>
              <TextBlock Text="Back to normal screen closes your apps, then puts this screen back, with your Windows default sound." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,6,0,20"/>
              <TextBlock Text="Race Mode in VR" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,7"/>
              <Button x:Name="VrKeyButton" Style="{StaticResource Pill}" MinWidth="190" HorizontalAlignment="Left" Height="34" Padding="10,0" VerticalAlignment="Center" ToolTip="Click, then press the keys you want"/>
              <TextBlock x:Name="VrKeyNote" ToolTip="Your button box, wheel, dash or Stream Deck:&#x0a;1. Pick keys here. F13 to F24 are on no keyboard, so nothing else uses them.&#x0a;2. In its own software, or with SimHub's keyboard emulator, let a button send the same keys.&#x0a;3. On a Stream Deck you can also open the Race Mode in VR desktop icon instead.&#x0a;4. Press Done, then Save. SteamVR has to be running when you press the button." ToolTipService.ShowDuration="60000" Background="Transparent" Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,6,0,0"/>
              <TextBlock Text="Updates" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,20,0,0"/>
              <CheckBox x:Name="UpdateBox" Style="{StaticResource Tick}" Content="Check for new versions" Margin="0,7,0,2" ToolTip="Asks GitHub for the newest Race Mode release each time it opens"/>
            </StackPanel>
            <StackPanel Grid.Column="2">
              <TextBlock Text="Closing and switching" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
              <CheckBox x:Name="AiBox" Style="{StaticResource Tick}" Content="Close AI apps" Margin="0,7,0,0" ToolTip="When you change mode, and on Close All. Closes Claude, ChatGPT, Gemini, Copilot, Perplexity, Ollama, LM Studio and Jan"/>
              <CheckBox x:Name="VrBox" Style="{StaticResource Tick}" Content="Close VR apps in modes without a headset" Margin="0,8,0,0" ToolTip="Also on Close All. Closes Bigscreen Beyond, SteamVR, Pimax Play, Meta Quest Link, Virtual Desktop, PICO Connect, VIVE, Varjo and ALVR"/>
              <TextBlock Text="Closed apps are force closed. Save your work first." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,8,0,20"/>
              <TextBlock Text="Separate graphics for VR and monitor" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
              <UniformGrid Columns="2" Margin="0,1,0,0">
                <CheckBox x:Name="LmuBox" Style="{StaticResource Tick}" Content="Le Mans Ultimate" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxAc" Style="{StaticResource Tick}" Content="Assetto Corsa" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxAcc" Style="{StaticResource Tick}" Content="AC Competizione" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
                <CheckBox x:Name="GfxR3e" Style="{StaticResource Tick}" Content="RaceRoom" Margin="0,6,0,0" ToolTip="Keeps this sim's graphics for your VR modes and for your other modes, and swaps them when you switch. A backup is made each time."/>
              </UniformGrid>
              <TextBlock Text="iRacing and Automobilista 2 already keep them apart themselves." Foreground="{DynamicResource Soft}" FontSize="12.5" TextWrapping="Wrap" Margin="2,8,0,20"/>
              <TextBlock Text="Backup and share" FontSize="18" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}"/>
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
      <Grid x:Name="QuietPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Margin="10,0,10,6">
          <TextBlock Text="Quiet PC" FontSize="24" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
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
      <Grid x:Name="ProfilePage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Margin="2,0,2,12">
          <TextBlock x:Name="ProfileTitle" Text="App profiles" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Optional. Pick what each app loads in this mode. Type names exactly as the app shows them, or leave a box empty to change nothing. It applies to apps that open in this mode; keep Close on switch ticked so they restart with it."/>
        </StackPanel>
        <Grid Grid.Row="1" Margin="14,0,30,4">
          <Grid.ColumnDefinitions><ColumnDefinition Width="280"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="Loads in this mode" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
        </Grid>
        <ScrollViewer Grid.Row="2" VerticalScrollBarVisibility="Visible">
          <StackPanel x:Name="ProfileList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <TextBlock Text="Press Done, then Save." Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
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
        <TextBlock x:Name="AdminTitle" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" TextWrapping="Wrap" Margin="2,0,2,12"/>
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" Padding="18,14">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel>
              <TextBlock x:Name="AdminText" TextWrapping="Wrap" FontSize="14" LineHeight="22"/>
              <TextBlock x:Name="AdminFixNote" TextWrapping="Wrap" Foreground="{DynamicResource Lime}" Margin="0,14,0,0"/>
            </StackPanel>
          </ScrollViewer>
        </Border>
        <DockPanel Grid.Row="2" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="AdminLeaveButton" Style="{StaticResource Pill}" Content="Leave it as is"/>
          <Button x:Name="AdminCloseButton" Style="{StaticResource Pill}" Content="Back" Margin="10,0,0,0"/>
          <Button x:Name="AdminFixButton" Style="{StaticResource Primary}" Content="Fix it for me" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="AdminShowButton" Style="{StaticResource Pill}" Content="Show me the file" DockPanel.Dock="Right" Margin="0,0,10,0"/>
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
        <StackPanel Margin="2,0,2,10">
          <TextBlock Text="Can't find an app?" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Easiest: open the app, go back, and press Find installed apps. Or pick it below and Browse opens the best folder to start in. Still lost? Right-click its Start menu icon and choose Open file location, or pick its desktop shortcut."/>
        </StackPanel>
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Height="36" Padding="12,0" Margin="0,0,0,10">
          <Grid>
            <TextBlock x:Name="SearchHint" Text="Type to search" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="2,0"/>
            <TextBox x:Name="SearchBox" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" FontSize="14" VerticalAlignment="Center"/>
          </Grid>
        </Border>
        <ScrollViewer x:Name="FindScroll" Grid.Row="2" VerticalScrollBarVisibility="Auto">
          <StackPanel x:Name="FindList"/>
        </ScrollViewer>
        <DockPanel Grid.Row="3" Margin="0,12,0,0" LastChildFill="False">
          <Button x:Name="BackButton" Style="{StaticResource Pill}" Content="Back" Width="140"/>
          <Button x:Name="OtherButton" Style="{StaticResource Pill}" Content="Browse for any other program" DockPanel.Dock="Right"/>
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
  <Grid Margin="20,0,12,0">
    <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Viewbox Grid.Column="0" Width="41" Height="29" VerticalAlignment="Center">
      <Canvas Width="48" Height="34">
        <Path x:Name="Icon" StrokeThickness="2.8" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource Ink}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
        <Path x:Name="IconFine" StrokeThickness="2.2" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round"><Path.Style><Style TargetType="Path"><Setter Property="Stroke" Value="{DynamicResource Text}"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="Stroke" Value="{DynamicResource Ink}"/></DataTrigger></Style.Triggers></Style></Path.Style></Path>
      </Canvas>
    </Viewbox>
    <StackPanel Grid.Column="1" VerticalAlignment="Center" Margin="12,0,0,0">
      <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock x:Name="Title" FontWeight="Bold" FontStyle="Italic"><TextBlock.Style><Style TargetType="TextBlock"><Setter Property="FontSize" Value="19"/><Style.Triggers><DataTrigger Binding="{Binding Tag, RelativeSource={RelativeSource AncestorType=Button}}" Value="On"><Setter Property="FontSize" Value="24"/></DataTrigger></Style.Triggers></Style></TextBlock.Style></TextBlock></Viewbox>
      <TextBlock x:Name="Badge" Text="Last used" FontSize="12" Foreground="{DynamicResource Ink}" Margin="0,1,0,0" Visibility="Collapsed"/>
    </StackPanel>
  </Grid>
</Button>
'@

# One line in the app list.
$RowXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" Height="34" Margin="0,0,6,4" Padding="14,0,14,0">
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
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,6,8,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="280"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="ValueFrame" Grid.Column="1" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Margin="6,0" Padding="8,0">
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
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,8">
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
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,8">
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

# One app on the main screen: a dot for running, and buttons for just that app.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource ButtonBack}" Height="44" Margin="0,0,6,6" Padding="10,0,2,0">
  <DockPanel>
    <Ellipse x:Name="Dot" DockPanel.Dock="Left" Width="10" Height="10" Margin="0,0,9,0" VerticalAlignment="Center" Fill="{DynamicResource Thumb}"/>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <TextBlock x:Name="TileName" Foreground="{DynamicResource Text}" FontSize="13.5" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
  </DockPanel>
</Border>
'@

# ---------------- angled shapes ----------------

# The outline used all over the app: top left and bottom right corners cut off.
function Get-AngleShape([int]$Width, [int]$Height, [int]$Cut, [int]$Inset) {
    if ($Width -le (2 * $Cut) -or $Height -le $Cut) { return $null }
    $right = $Width - $Inset
    $bottom = $Height - $Inset
    return [System.Windows.Media.Geometry]::Parse("M $Cut,$Inset L $right,$Inset $right,$($Height - $Cut) $($Width - $Cut),$bottom $Inset,$bottom $Inset,$Cut Z")
}

# Redraws a button's outline (and a card's name plate) to fit its size.
function Update-Angle($Root) {
    $set = $Root.Tag
    $w = [int]$Root.ActualWidth
    $h = [int]$Root.ActualHeight
    $shape = Get-AngleShape $w $h $set.Cut 1
    if (-not $shape) { return }
    $set.Face.Data = $shape
    if ($set.Glow) { $set.Glow.Data = $shape }
    if ($set.Plate -and $h -gt $set.PlateHeight) {
        $top = $h - $set.PlateHeight
        $set.Plate.Data = [System.Windows.Media.Geometry]::Parse("M 1,$($top + 18) L $($w - 1),$top $($w - 1),$($h - $set.Cut) $($w - $set.Cut),$($h - 1) 1,$($h - 1) Z")
    }
}

function Enable-Angle($Button, [int]$Cut, [int]$PlateHeight = 0) {
    [void]$Button.ApplyTemplate()
    $root = $Button.Template.FindName('Root', $Button)
    if (-not $root) { return }
    $root.Tag = @{
        Cut = $Cut; PlateHeight = $PlateHeight
        Face = $Button.Template.FindName('Face', $Button)
        Glow = $Button.Template.FindName('Glow', $Button)
        Plate = $Button.Template.FindName('Plate', $Button)
    }
    $root.Add_SizeChanged({ param($source, $evt) try { Update-Angle $source } catch { } })
}

# The same cut corners for panels and list rows.
function Set-AngleClip($Element) {
    $Element.Add_SizeChanged({ param($source, $evt)
        try { $source.Clip = Get-AngleShape ([int]$source.ActualWidth) ([int]$source.ActualHeight) 12 0 } catch { } })
}

# Run once, when the window has been made.
function Initialize-StyleWindow {
    foreach ($name in 'NewCard', 'QuietCard', 'SwitchCard', 'CloseCard') { Enable-Angle $script:Ui[$name] 14 }
    foreach ($name in 'SetupButton', 'ShortcutButton', 'CheckButton', 'ReportButton', 'SaveButton', 'CancelButton', 'AddButton',
            'FindButton', 'HelpButton', 'ProfilesButton', 'ProfileDoneButton', 'OptionsDoneButton', 'QuietAddButton', 'QuietBackButton',
            'QuietDoneButton', 'CopyModeButton', 'DeleteModeButton', 'MoveUpButton', 'MoveDownButton', 'UseNowButton', 'NormalNow', 'AdminLeaveButton',
            'AdminCloseButton', 'AdminFixButton', 'AdminShowButton', 'BackButton', 'OtherButton', 'StyleBackButton') { Enable-Angle $script:Ui[$name] 10 }
    foreach ($name in 'StylePick', 'UpdateButton', 'QuietButton', 'VrKeyButton', 'TriplesButton', 'BackupButton', 'RestoreButton', 'ShareButton', 'OptionsButton', 'NumbersButton', 'AppsTab', 'LogTab') { Enable-Angle $script:Ui[$name] 7 }
    foreach ($name in 'LogPanel', 'ModePanel', 'ScreenPanel', 'QuietPanel', 'OptionsPanel', 'TriplesTop', 'TriplesLeft', 'TriplesRight', 'TriplesStrip', 'SearchPanel', 'AdminPanel') { Set-AngleClip $script:Ui[$name] }
}

# ---------------- modes on the main screen ----------------

# Run once for each mode, when its button is made.
function Initialize-Mode($card, [int]$Index) { Enable-Angle $card 14 }

# Run when a mode becomes the one in use, or no longer is. The button itself follows its Tag.
function Set-ModeLook($card, [string]$Id, [bool]$On) { }

function Set-HomeLook([string]$Id) { }

# Buttons that are not in this file.
function Initialize-Button($button) { Enable-Angle $button 8 }

# The mode tabs and pictures in Setup.
function Initialize-Tab($Tab) { Enable-Angle $Tab 7 }

# ---------------- app tiles and list rows ----------------

function Initialize-Tile($tile) {
    foreach ($name in 'Go', 'Stop') {
        $button = $tile.FindName($name)
        $button.Style = $script:Window.FindResource('Chrome')
        $button.FontFamily = New-Object System.Windows.Media.FontFamily('Segoe MDL2 Assets')
        $button.FontSize = 11
        $button.Width = 30
        $button.Height = 30
        $button.Tag = $tile
    }
    Set-AngleClip $tile
}

function Set-TileLook($tile, [bool]$running) {
    $tile.FindName('Dot').SetResourceReference([System.Windows.Shapes.Shape]::FillProperty, $(if ($running) { 'Lime' } else { 'Thumb' }))
    $tile.FindName('TileName').Opacity = $(if ($running) { 1 } else { 0.65 })
}

function Initialize-Row($row) { Set-AngleClip $row }

# The two looks of a screen button: on ($yes) and off ($no).
# The buttons of the Close All question get the same cut corners.
function Initialize-Dialog($buttons) {
    foreach ($button in $buttons) { Enable-Angle $button 10 }
}

function Initialize-Chip($yes, $no) {
    foreach ($button in $yes, $no) { Enable-Angle $button 8 }
}

function Initialize-FindRow($row, $browse) {
    $browse.Style = $script:Window.FindResource('Pill')
    Enable-Angle $browse 8
    Set-AngleClip $row
}
