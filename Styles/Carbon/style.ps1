# Race Mode style "Carbon": cut corners, carbon weave and italic lettering (the 3.0 look).
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Carbon 4.8.3'        # ends the names of this style's desktop icons
$PinLogHeight = 0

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
    <Style x:Key="Card" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CardFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CardEdge}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="5">
              <Canvas>
                <Path x:Name="Glow" Fill="#FF8CBF05" Visibility="Collapsed">
                  <Path.Effect><DropShadowEffect Color="#FF8CBF05" BlurRadius="22" ShadowDepth="0" Opacity="0.75"/></Path.Effect>
                </Path>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="2"/>
                <Path x:Name="Plate" Fill="{DynamicResource PlateFill}"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="2,40,0,114" Fill="{DynamicResource Stripe}"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Fill" Value="{DynamicResource CardOnFill}"/>
                <Setter TargetName="Face" Property="Stroke" Value="{DynamicResource CardOnEdge}"/>
                <Setter TargetName="Plate" Property="Fill" Value="{DynamicResource Bright}"/>
                <Setter TargetName="Stripe" Property="Fill" Value="#FFA9E015"/>
                <Setter TargetName="Glow" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="StrokeThickness" Value="3"/>
                <Setter TargetName="Root" Property="Margin" Value="2"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Margin" Value="7"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="Root" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="CloseCard" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
      <Setter Property="BorderBrush" Value="{DynamicResource CloseEdge}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="5">
              <Canvas>
                <Path x:Name="Glow" Fill="#FF8CBF05" Visibility="Collapsed">
                  <Path.Effect><DropShadowEffect Color="#FF8CBF05" BlurRadius="22" ShadowDepth="0" Opacity="0.75"/></Path.Effect>
                </Path>
                <Path x:Name="Face" Fill="{TemplateBinding Background}" Stroke="{TemplateBinding BorderBrush}" StrokeThickness="2"/>
                <Path x:Name="Plate" Fill="{DynamicResource ClosePlate}"/>
              </Canvas>
              <Rectangle x:Name="Stripe" Width="6" HorizontalAlignment="Left" Margin="2,40,0,114" Fill="{DynamicResource CloseStripe}"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Face" Property="StrokeThickness" Value="3"/>
                <Setter TargetName="Root" Property="Margin" Value="2"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="Root" Property="Margin" Value="7"/>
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
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left">
          <StackPanel Orientation="Horizontal" Margin="8,0,12,0" VerticalAlignment="Center">
            <StackPanel.RenderTransform><SkewTransform AngleX="-20"/></StackPanel.RenderTransform>
            <Rectangle Width="7" Height="28" Fill="#FF79A600"/>
            <Rectangle Width="5" Height="28" Fill="#FFB9D96A" Margin="4,0,0,0"/>
            <Rectangle Width="3" Height="28" Fill="{DynamicResource Stripe}" Margin="4,0,0,0"/>
          </StackPanel>
          <TextBlock FontSize="31" FontWeight="Bold" FontStyle="Italic" VerticalAlignment="Center">
            <Run Text="RACE "/><Run Text="MODE" Foreground="{DynamicResource Accent}"/>
          </TextBlock>
          <TextBlock Text="4.8.3" FontSize="14" FontWeight="SemiBold" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="14,3,0,0"/>
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
          <Button x:Name="UpdateButton" Style="{StaticResource Primary}" Height="30" FontSize="13.5" Margin="0,0,12,0" Visibility="Collapsed"/>
          <TextBlock x:Name="StyleLabel" Text="Style" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,8,0"/>
          <Button x:Name="StylePick" Style="{StaticResource Pill}" Height="30" FontSize="13.5" Padding="14,0" Margin="0,0,12,0"
                  VerticalAlignment="Center" ToolTip="See every style and pick one"/>
          <Button x:Name="MinButton" Style="{StaticResource Chrome}" Content="&#x2013;" ToolTip="Minimize"/>
          <Button x:Name="CloseButton" Style="{StaticResource Chrome}" Content="&#x2715;" ToolTip="Close"/>
        </StackPanel>
      </Grid>

      <!-- Home -->
      <Grid x:Name="HomePage" Grid.Row="1">
        <Grid.RowDefinitions>
          <RowDefinition Height="342"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Grid x:Name="Cards" Margin="-5,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Button x:Name="VrCard" Grid.Column="0" Style="{StaticResource Card}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="124"/></Grid.RowDefinitions>
              <Border x:Name="VrBadge" Background="{DynamicResource Bright}" Padding="14,2" Margin="0,10,18,0"
                      HorizontalAlignment="Right" VerticalAlignment="Top" Visibility="Hidden">
                <Border.RenderTransform><SkewTransform AngleX="-14"/></Border.RenderTransform>
                <TextBlock Text="LAST USED" FontSize="11" FontWeight="Bold" Foreground="{DynamicResource Ink}"/>
              </Border>
              <Image x:Name="VrImage" Grid.Row="1" MaxHeight="172" Margin="18,2"/>
              <StackPanel Grid.Row="2" Margin="20,16,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock x:Name="VrTitle" Text="VR Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <TextBlock x:Name="VrSimName" MinHeight="20" FontSize="16" FontWeight="SemiBold" TextWrapping="Wrap"/>
                <TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="13.5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Column="1" Style="{StaticResource Card}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="124"/></Grid.RowDefinitions>
              <Border x:Name="MonitorBadge" Background="{DynamicResource Bright}" Padding="14,2" Margin="0,10,18,0"
                      HorizontalAlignment="Right" VerticalAlignment="Top" Visibility="Hidden">
                <Border.RenderTransform><SkewTransform AngleX="-14"/></Border.RenderTransform>
                <TextBlock Text="LAST USED" FontSize="11" FontWeight="Bold" Foreground="{DynamicResource Ink}"/>
              </Border>
              <Image x:Name="MonitorImage" Grid.Row="1" MaxHeight="172" Margin="18,2"/>
              <StackPanel Grid.Row="2" Margin="20,16,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <TextBlock x:Name="MonitorSimName" MinHeight="20" FontSize="16" FontWeight="SemiBold" TextWrapping="Wrap"/>
                <TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="13.5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" Grid.Column="2" Style="{StaticResource Card}" ToolTip="Set your Monitor screen settings. No apps are opened or closed.">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="124"/></Grid.RowDefinitions>
              <Viewbox Grid.Row="1" StretchDirection="DownOnly" Margin="18,6"><Path Data="M3,9 H27 M20,2 L27,9 L20,16 M29,25 H5 M12,18 L5,25 L12,32" Stroke="{DynamicResource Lime}" StrokeThickness="2.8" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="92" Height="92" Stretch="Uniform" HorizontalAlignment="Center" VerticalAlignment="Center"/></Viewbox>
              <StackPanel Grid.Row="2" Margin="18,14,10,0">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="48">
                  <TextBlock Text="Switch VR&#10;to Monitor" FontSize="20" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <TextBlock Text="Screen only. No apps open or close." FontSize="12.5" TextWrapping="Wrap" Margin="0,5,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Column="3" Style="{StaticResource CloseCard}">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="34"/><RowDefinition Height="*"/><RowDefinition Height="124"/></Grid.RowDefinitions>
              <Image x:Name="CloseImage" Grid.Row="1" MaxHeight="112" MaxWidth="112" Margin="18,6"/>
              <StackPanel Grid.Row="2" Margin="20,16,10,0">
                <Viewbox Height="42" StretchDirection="DownOnly" HorizontalAlignment="Left">
                  <TextBlock Text="Close All Apps" FontSize="24" FontWeight="Bold" FontStyle="Italic" Padding="0,0,4,0"/>
                </Viewbox>
                <Border Height="20"/>
                <TextBlock Text="Done for the day" Foreground="{DynamicResource CloseDetail}" FontSize="14"/>
              </StackPanel>
            </Grid>
          </Button>
        </Grid>

        <Border x:Name="LogPanel" Grid.Row="1" Background="{DynamicResource Panel}" Margin="0,12,0,0">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="16,7,10,5">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Margin="6,0,0,0"/>
              </StackPanel>
              <Rectangle DockPanel.Dock="Left" Width="9" Height="9" Fill="{DynamicResource Lime}" Margin="0,1,10,0" VerticalAlignment="Center"/>
              <TextBlock x:Name="StatusText" Text="Pick a mode" Foreground="{DynamicResource Text}" FontSize="17" FontWeight="SemiBold"
                         VerticalAlignment="Center" TextTrimming="CharacterEllipsis" Margin="0,0,10,0"/>
            </DockPanel>
            <Grid DockPanel.Dock="Top" Height="3">
              <Rectangle Fill="{DynamicResource Accent}" Opacity="0.55"/>
              <ProgressBar x:Name="Progress" IsIndeterminate="True" Visibility="Hidden"
                           Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            </Grid>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto" Margin="14,8,6,6">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="3" VerticalAlignment="Top"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" Margin="2,4,0,0"/>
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

        <DockPanel x:Name="Tools" Grid.Row="2" Margin="0,14,0,0" LastChildFill="False">
          <Button x:Name="SetupButton" Style="{StaticResource Primary}" Content="Setup" Width="160"/>
          <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Content="Create desktop shortcuts" DockPanel.Dock="Right"/>
          <Button x:Name="CheckButton" Style="{StaticResource Pill}" Content="Check apps" DockPanel.Dock="Right" Margin="0,0,10,0"/>
          <Button x:Name="ReportButton" Style="{StaticResource Pill}" Content="Report a problem" DockPanel.Dock="Right" Margin="0,0,10,0"/>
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

        <DockPanel Margin="2,0,2,10">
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
              <ColumnDefinition Width="14"/>
              <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Border x:Name="VrPanel" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="14,10">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="84"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                <TextBlock Text="VR Gaming" Grid.ColumnSpan="2" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
                <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrScreen" Grid.Row="1" Grid.Column="1"/>
                <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrScale" Grid.Row="2" Grid.Column="1"/>
                <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="VrSim" Grid.Row="3" Grid.Column="1"/>
                <TextBlock x:Name="VrSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="2,0,0,0"/>
                <TextBlock x:Name="VrScreensLabel" Text="Screens" Grid.Row="5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,3,0,0"/>
                <UniformGrid x:Name="VrScreens" Grid.Row="5" Grid.Column="1" Rows="1" Columns="4" Margin="0,3,-5,0"/>
              </Grid>
            </Border>
            <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="14,10">
              <Grid>
                <Grid.ColumnDefinitions><ColumnDefinition Width="84"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
                <TextBlock Text="Monitor Gaming" Grid.ColumnSpan="2" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
                <TextBlock Text="Screen" Grid.Row="1" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorScreen" Grid.Row="1" Grid.Column="1"/>
                <TextBlock Text="Scaling" Grid.Row="2" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorScale" Grid.Row="2" Grid.Column="1"/>
                <TextBlock Text="Sim" Grid.Row="3" Foreground="{DynamicResource Soft}" VerticalAlignment="Center"/>
                <ComboBox x:Name="MonitorSim" Grid.Row="3" Grid.Column="1"/>
                <TextBlock x:Name="MonitorSimHint" Grid.Row="4" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="11" TextTrimming="CharacterEllipsis" Margin="2,0,0,0"/>
                <TextBlock x:Name="MonitorScreensLabel" Text="Screens" Grid.Row="5" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,3,0,0"/>
                <UniformGrid x:Name="MonitorScreens" Grid.Row="5" Grid.Column="1" Rows="1" Columns="4" Margin="0,3,-5,0"/>
              </Grid>
            </Border>
          </Grid>
          <Border x:Name="ScreenNote" BorderBrush="{DynamicResource Lime}" BorderThickness="5,0,0,0" Padding="14,4,6,4" Margin="0,8,0,0" MinHeight="40">
            <DockPanel>
              <Button x:Name="NumbersButton" Style="{StaticResource Pill}" Content="Show screen numbers" DockPanel.Dock="Right" Height="30" FontSize="12.5" Padding="14,0" Margin="12,0,0,0" VerticalAlignment="Center"/>
              <TextBlock x:Name="ScreenNoteText" Foreground="{DynamicResource Soft}" FontSize="11.5" TextWrapping="Wrap" VerticalAlignment="Center"/>
            </DockPanel>
          </Border>
        </StackPanel>

        <DockPanel Grid.Row="2" Margin="0,14,0,8" LastChildFill="False">
          <TextBlock Text="Your apps" FontSize="19" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Text}" VerticalAlignment="Center"/>
          <Button x:Name="AddButton" Style="{StaticResource Pill}" Content="+  Add app" DockPanel.Dock="Right" Height="34"/>
          <Button x:Name="FindButton" Style="{StaticResource Pill}" Content="Find installed apps" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0"/>
          <Button x:Name="HelpButton" Style="{StaticResource Pill}" Content="Can't find one?" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0"/>
          <Button x:Name="ProfilesButton" Style="{StaticResource Pill}" Content="App profiles" DockPanel.Dock="Right" Height="34" Margin="0,0,10,0" Visibility="Collapsed"/>
        </DockPanel>

        <Grid x:Name="AppHead" Grid.Row="3" Margin="14,0,30,4">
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
          <Button x:Name="SaveButton" Style="{StaticResource Primary}" Content="Save" Width="140" DockPanel.Dock="Right"/>
          <Button x:Name="CancelButton" Style="{StaticResource Pill}" Content="Cancel" DockPanel.Dock="Right" Margin="0,0,10,0"/>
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
          <TextBlock x:Name="SaveFirst" Text="Closed apps are force closed. Save your work first." FontSize="12" TextWrapping="Wrap" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="0,0,12,0"/>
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
          <TextBlock Text="App profiles" FontSize="23" FontStyle="Italic" FontWeight="Bold" Foreground="{DynamicResource Lime}" Margin="0,0,0,4"/>
          <TextBlock Foreground="{DynamicResource Soft}" TextWrapping="Wrap"
                     Text="Optional. Pick what each app loads in each mode. Type names exactly as the app shows them, or leave a box empty to change nothing. It applies to apps that open in that mode; keep Close on switch ticked so they restart with it."/>
        </StackPanel>
        <Grid Grid.Row="1" Margin="14,0,30,4">
          <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <TextBlock Text="App" Foreground="{DynamicResource Soft}" FontSize="12"/>
          <TextBlock Text="VR Gaming" Grid.Column="1" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
          <TextBlock Text="Monitor Gaming" Grid.Column="2" Foreground="{DynamicResource Soft}" FontSize="12" Margin="6,0"/>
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
        Background="{DynamicResource Panel}" Height="34" Margin="0,0,6,4" Padding="14,0,14,0">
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
        Background="{DynamicResource Panel}" Margin="0,0,6,5" Padding="14,6,8,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Margin="6,0" Padding="8,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource FieldBack}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="2" Height="30" Margin="6,0" Padding="8,0">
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

# One app on the main screen: a dot for running, and buttons for just that app.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource ButtonBack}" Height="32" Margin="0,0,6,6" Padding="10,0,2,0">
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
    foreach ($name in 'VrCard', 'MonitorCard') { Enable-Angle $script:Ui[$name] 30 124 }
    Enable-Angle $script:Ui.CloseCard 30 124
    Enable-Angle $script:Ui.SwitchCard 30 124
    foreach ($name in 'SetupButton', 'ShortcutButton', 'CheckButton', 'SaveButton', 'CancelButton', 'AddButton', 'FindButton',
            'HelpButton', 'ProfilesButton', 'ProfileDoneButton', 'AdminLeaveButton', 'AdminCloseButton', 'AdminFixButton',
            'AdminShowButton', 'BackButton', 'OtherButton', 'StyleBackButton', 'ReportButton') { Enable-Angle $script:Ui[$name] 10 }
    foreach ($name in 'StylePick', 'UpdateButton', 'AppsTab', 'LogTab', 'NumbersButton') { Enable-Angle $script:Ui[$name] 7 }
    foreach ($name in 'LogPanel', 'VrPanel', 'MonitorPanel', 'SearchPanel', 'AdminPanel') { Set-AngleClip $script:Ui[$name] }
}

# ---------------- cards ----------------

function Set-CardPictures {
    $suffix = ''
    if ($script:Theme -eq 'Light') { $suffix = ' Light' }
    $script:Ui.VrImage.Source = Get-Picture "Card VR$suffix.png"
    $script:Ui.MonitorImage.Source = Get-Picture "Card Monitor$suffix.png"
}

# The card for the last used mode is wider and lit up.
function Set-CardLook([string]$Name, [int]$Column, [bool]$On) {
    $card = $script:Ui["${Name}Card"]
    $card.Tag = $(if ($On) { 'On' } else { '' })
    $width = $(if ($On) { 1.5 } else { 1 })
    $script:Ui.Cards.ColumnDefinitions[$Column].Width = New-Object System.Windows.GridLength($width, [System.Windows.GridUnitType]::Star)
    $card.SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($On) { 'Ink' } else { 'Text' }))
    $script:Ui["${Name}Detail"].SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($On) { 'PlateInk' } else { 'DetailText' }))
    $script:Ui["${Name}Title"].FontSize = $(if ($On) { 32 } else { 24 })
}

# The badge in this style always reads the same.
function Set-CardBadge([string]$Name, [string]$Sim) { }

# ---------------- app tiles and list rows ----------------

function Initialize-Tile($tile) {
    foreach ($name in 'Go', 'Stop') {
        $button = $tile.FindName($name)
        $button.Style = $script:Window.FindResource('Chrome')
        $button.FontFamily = New-Object System.Windows.Media.FontFamily('Segoe MDL2 Assets')
        $button.FontSize = 11
        $button.Width = 28
        $button.Height = 26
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
