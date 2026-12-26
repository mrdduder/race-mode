# Race Mode style "Minimalist": rounded tiles and the Roboto font (the 4.0 look).
# A style is only how Race Mode looks. What every button does is in RaceMode.ps1.

$IconTag = 'Minimalist 4.6'          # ends the names of this style's desktop icons
$PinLogHeight = 110

$ThemeXaml = @{
    Dark = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FF101209"/>
  <SolidColorBrush x:Key="Panel" Color="#FF2A2E21"/>
  <SolidColorBrush x:Key="Field" Color="#FF3A3F2E"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FF101209"/>
  <SolidColorBrush x:Key="Line" Color="#FF3A3F2E"/>
  <SolidColorBrush x:Key="Text" Color="#FFE4E3D8"/>
  <SolidColorBrush x:Key="Soft" Color="#FFB4B8A5"/>
  <SolidColorBrush x:Key="Ink" Color="#FF1A2600"/>
  <SolidColorBrush x:Key="Lime" Color="#FFC3E65A"/>
  <SolidColorBrush x:Key="Fill" Color="#FFC3E65A"/>
  <SolidColorBrush x:Key="Track" Color="#FF45493A"/>
  <SolidColorBrush x:Key="Knob" Color="#FF979B88"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FF55604A"/>
  <SolidColorBrush x:Key="LogText" Color="#FFD3E8A0"/>
  <SolidColorBrush x:Key="DetailText" Color="#FFB4B8A5"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF3D4A17"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FFE03A34"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF160000"/>
</ResourceDictionary>
'@
    Light = @'
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <SolidColorBrush x:Key="Back" Color="#FFF9FAEF"/>
  <SolidColorBrush x:Key="Panel" Color="#FFE7EAD6"/>
  <SolidColorBrush x:Key="Field" Color="#FFF9FAEF"/>
  <SolidColorBrush x:Key="FieldBack" Color="#FFF9FAEF"/>
  <SolidColorBrush x:Key="Line" Color="#FFCDD1BC"/>
  <SolidColorBrush x:Key="Text" Color="#FF1A1D12"/>
  <SolidColorBrush x:Key="Soft" Color="#FF5C604F"/>
  <SolidColorBrush x:Key="Ink" Color="#FF1A2600"/>
  <SolidColorBrush x:Key="Lime" Color="#FF4C6700"/>
  <SolidColorBrush x:Key="Fill" Color="#FFC3E65A"/>
  <SolidColorBrush x:Key="Track" Color="#FFCDD1BC"/>
  <SolidColorBrush x:Key="Knob" Color="#FF6F7462"/>
  <SolidColorBrush x:Key="Overlay" Color="#2E808080"/>
  <SolidColorBrush x:Key="Thumb" Color="#FFAEB39A"/>
  <SolidColorBrush x:Key="LogText" Color="#FF3D5400"/>
  <SolidColorBrush x:Key="DetailText" Color="#FF5C604F"/>
  <SolidColorBrush x:Key="PlateInk" Color="#FF3D4A17"/>
  <SolidColorBrush x:Key="CloseFill" Color="#FFE03A34"/>
  <SolidColorBrush x:Key="CloseInk" Color="#FF160000"/>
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
      <Setter Property="Background" Value="{DynamicResource Panel}"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Grid x:Name="Root" Background="Transparent" Margin="5">
              <Border x:Name="Face" Background="{TemplateBinding Background}" CornerRadius="36"/>
              <Border x:Name="Shade" Background="{DynamicResource Overlay}" CornerRadius="36" Opacity="0.6" Visibility="Collapsed"/>
              <ContentPresenter/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="Tag" Value="On">
                <Setter TargetName="Face" Property="Background" Value="{DynamicResource Fill}"/>
                <Setter TargetName="Face" Property="CornerRadius" Value="30"/>
                <Setter TargetName="Shade" Property="CornerRadius" Value="30"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="Shade" Property="Visibility" Value="Visible"/>
              </Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True">
                <Setter TargetName="Face" Property="BorderBrush" Value="{DynamicResource Text}"/>
                <Setter TargetName="Face" Property="BorderThickness" Value="2"/>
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

    <Style x:Key="CloseCard" TargetType="Button" BasedOn="{StaticResource Card}">
      <Setter Property="Foreground" Value="{DynamicResource CloseInk}"/>
      <Setter Property="Background" Value="{DynamicResource CloseFill}"/>
    </Style>

    <!-- Pill buttons. The code rounds the ends to match the height. -->
    <Style x:Key="Pill" TargetType="Button">
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="{DynamicResource Panel}"/>
      <Setter Property="Padding" Value="18,0"/>
      <Setter Property="Height" Value="36"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="FontWeight" Value="Medium"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Root" Background="{TemplateBinding Background}" CornerRadius="18">
              <Grid>
                <Border x:Name="Shade" Background="{DynamicResource Overlay}" CornerRadius="{Binding CornerRadius, ElementName=Root}" Visibility="Collapsed"/>
                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" Margin="{TemplateBinding Padding}"/>
              </Grid>
            </Border>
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
      <Setter Property="Background" Value="{DynamicResource Fill}"/>
      <Setter Property="Foreground" Value="{DynamicResource Ink}"/>
      <Setter Property="Height" Value="44"/>
      <Setter Property="FontSize" Value="15.5"/>
    </Style>

    <Style x:Key="Tab" TargetType="Button" BasedOn="{StaticResource Pill}">
      <Setter Property="Height" Value="36"/>
      <Setter Property="FontSize" Value="13.5"/>
      <Style.Triggers>
        <Trigger Property="Tag" Value="On">
          <Setter Property="Background" Value="{DynamicResource Fill}"/>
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
      <Setter Property="FontSize" Value="16"/>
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
                <Setter TargetName="Row" Property="Background" Value="{DynamicResource Overlay}"/>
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
                    <Border x:Name="Box" Background="{DynamicResource Field}" BorderBrush="Transparent" BorderThickness="1.5" CornerRadius="15">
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
                <Border Background="{DynamicResource Field}" BorderBrush="{DynamicResource Lime}" BorderThickness="1" CornerRadius="16" Padding="0,8"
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
            <Border Background="{DynamicResource Panel}" CornerRadius="24" Padding="14,12,8,12">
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

  <Border Background="{DynamicResource Back}" BorderBrush="{DynamicResource Line}" BorderThickness="1" CornerRadius="28"
          TextElement.Foreground="{DynamicResource Text}">
    <Grid x:Name="Surface" RenderOptions.BitmapScalingMode="HighQuality">
    <Grid Margin="18,0,18,16">
      <Grid.RowDefinitions>
        <RowDefinition Height="76"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <Grid x:Name="TitleBar" Background="Transparent">
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Left" Margin="10,0,0,0">
          <TextBlock Text="Race Mode" FontSize="38" FontWeight="Light" VerticalAlignment="Center"/>
          <TextBlock Text="4.6" FontSize="14" Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="12,9,0,0"/>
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
          <RowDefinition Height="134"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Grid x:Name="Cards" Margin="-5,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <Button x:Name="VrCard" Grid.Column="0" Style="{StaticResource Card}">
            <Grid Margin="12,0,8,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Image x:Name="VrImage" Width="38" Height="38" Margin="0,0,9,0" VerticalAlignment="Center"/>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40">
                  <TextBlock x:Name="VrTitle" Text="VR Gaming" FontSize="17" FontWeight="Medium"/>
                </Viewbox>
                <StackPanel Orientation="Horizontal" Height="19" Margin="0,3,0,0">
                  <TextBlock x:Name="VrSimName" FontSize="14" TextTrimming="CharacterEllipsis"/>
                  <TextBlock x:Name="VrBadge" Text="Last used" FontSize="14" Visibility="Hidden"/>
                </StackPanel>
                <TextBlock x:Name="VrDetail" Foreground="{DynamicResource DetailText}" FontSize="12" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="MonitorCard" Grid.Column="1" Style="{StaticResource Card}">
            <Grid Margin="12,0,8,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Image x:Name="MonitorImage" Width="30" Height="30" Margin="0,0,9,0" VerticalAlignment="Center"/>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40">
                  <TextBlock x:Name="MonitorTitle" Text="Monitor Gaming" FontSize="17" FontWeight="Medium"/>
                </Viewbox>
                <StackPanel Orientation="Horizontal" Height="19" Margin="0,3,0,0">
                  <TextBlock x:Name="MonitorSimName" FontSize="14" TextTrimming="CharacterEllipsis"/>
                  <TextBlock x:Name="MonitorBadge" Text="Last used" FontSize="14" Visibility="Hidden"/>
                </StackPanel>
                <TextBlock x:Name="MonitorDetail" Foreground="{DynamicResource DetailText}" FontSize="12" TextWrapping="Wrap" MaxHeight="34" TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
          <Button x:Name="SwitchCard" Grid.Column="2" Style="{StaticResource Card}" ToolTip="Set your Monitor screen settings. No apps are opened or closed." Background="{DynamicResource Back}">
            <Grid>
              <Border CornerRadius="36" BorderBrush="{DynamicResource Lime}" BorderThickness="2"/>
              <Grid Margin="12,0,8,0">
                <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                <Path Data="M3,9 H27 M20,2 L27,9 L20,16 M29,25 H5 M12,18 L5,25 L12,32" Stroke="{DynamicResource Lime}" StrokeThickness="3" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Width="26" Height="26" Stretch="Uniform" HorizontalAlignment="Center" VerticalAlignment="Center" Margin="0,0,9,0"/>
                <StackPanel Grid.Column="1" VerticalAlignment="Center">
                  <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="48"><TextBlock Text="Switch VR&#10;to Monitor" FontSize="17" TextAlignment="Left" Foreground="{DynamicResource Lime}" FontWeight="Medium"/></Viewbox>
                  <TextBlock Text="Screen settings only" FontSize="12.5" TextWrapping="Wrap" Margin="0,3,0,0"/>
                  <TextBlock Text="Doesn't open or close any apps" FontSize="12" Foreground="{DynamicResource DetailText}" TextWrapping="Wrap" Margin="0,1,0,0"/>
                </StackPanel>
              </Grid>
            </Grid>
          </Button>
          <Button x:Name="CloseCard" Grid.Column="3" Style="{StaticResource CloseCard}">
            <Grid Margin="12,0,8,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Image x:Name="CloseImage" Width="30" Height="30" Margin="0,0,9,0" VerticalAlignment="Center"/>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <Viewbox StretchDirection="DownOnly" HorizontalAlignment="Left" MaxHeight="40">
                  <TextBlock Text="Close All Apps" FontSize="17" FontWeight="Medium"/>
                </Viewbox>
                <TextBlock Text="Done for the day" FontSize="12.5" FontWeight="Medium" Margin="0,3,0,0"/>
              </StackPanel>
            </Grid>
          </Button>
        </Grid>

        <Border x:Name="LogPanel" Grid.Row="1" Margin="0,8,0,0">
          <DockPanel>
            <DockPanel DockPanel.Dock="Top" Margin="0,4,0,5">
              <StackPanel DockPanel.Dock="Right" Orientation="Horizontal">
                <Button x:Name="AppsTab" Style="{StaticResource Tab}" Content="Apps" Tag="On"/>
                <Button x:Name="LogTab" Style="{StaticResource Tab}" Content="Activity" Margin="8,0,0,0"/>
              </StackPanel>
              <TextBlock x:Name="StatusText" Text="Pick a mode" Foreground="{DynamicResource Text}" FontSize="20"
                         VerticalAlignment="Center" TextTrimming="CharacterEllipsis" Margin="10,0,10,0"/>
            </DockPanel>
            <ProgressBar x:Name="Progress" DockPanel.Dock="Top" Height="3" Margin="10,0,10,6" IsIndeterminate="True" Visibility="Hidden"
                         Background="{DynamicResource Track}" Foreground="{DynamicResource Lime}" BorderThickness="0"/>
            <Grid>
              <ScrollViewer x:Name="StatusScroll" VerticalScrollBarVisibility="Auto">
                <StackPanel>
                  <UniformGrid x:Name="StatusList" Columns="3" VerticalAlignment="Top" Margin="0,0,-8,0"/>
                  <TextBlock x:Name="StatusEmpty" Text="Your apps show here once they are added in Setup." Foreground="{DynamicResource Soft}" Margin="10,4,0,0"/>
                </StackPanel>
              </ScrollViewer>
              <Border x:Name="LogCard" Visibility="Collapsed" Background="{DynamicResource Panel}" CornerRadius="24">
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
                    <TextBlock Text="1.  Right-click a Race Mode icon on your desktop." FontSize="14" Foreground="{DynamicResource Text}" Margin="6,3,0,3"/>
                    <TextBlock FontSize="14" Foreground="{DynamicResource Text}" Margin="6,3,0,3"><Run Text="2.  Click "/><Run Text="Show more options" FontWeight="Bold"/><Run Text=" (Windows 11)."/></TextBlock>
                    <TextBlock FontSize="14" Foreground="{DynamicResource Text}" Margin="6,3,0,3"><Run Text="3.  Click "/><Run Text="Pin to taskbar" FontWeight="Bold"/><Run Text="."/></TextBlock>
                    <TextBlock Text="Repeat for each mode you want. Once pinned, you can delete the desktop icon." FontSize="14" Foreground="{DynamicResource Text}" TextWrapping="Wrap" Margin="0,8,0,0"/>
                  </StackPanel>
                </Grid>
              </Border>
            </Grid>
          </DockPanel>
        </Border>

        <DockPanel x:Name="Tools" Grid.Row="2" Margin="0,10,0,0" LastChildFill="False">
          <Button x:Name="CheckButton" Style="{StaticResource Pill}" Height="52" Padding="22,0">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE73E;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,9,0"/>
              <TextBlock Text="Check apps" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
          <Button x:Name="ShortcutButton" Style="{StaticResource Pill}" Height="52" Padding="22,0" Margin="8,0,0,0">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="&#xE8A7;" FontFamily="Segoe MDL2 Assets" VerticalAlignment="Center" Margin="0,0,9,0"/>
              <TextBlock Text="Create desktop shortcuts" VerticalAlignment="Center"/>
            </StackPanel>
          </Button>
          <Button x:Name="ReportButton" Style="{StaticResource Pill}" Height="52" Padding="22,0" Margin="8,0,0,0" Content="Report a problem"/>
          <Button x:Name="SetupButton" Style="{StaticResource Primary}" Height="52" Width="170" FontSize="16" DockPanel.Dock="Right">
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
            <Border x:Name="VrPanel" Background="{DynamicResource Panel}" CornerRadius="24" Padding="18,10">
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
            <Border x:Name="MonitorPanel" Grid.Column="2" Background="{DynamicResource Panel}" CornerRadius="24" Padding="18,10">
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
          <TextBlock Text="Closed apps are force closed. Save first." TextTrimming="CharacterEllipsis" ToolTip="Apps set to close are force closed. Save your work first." Foreground="{DynamicResource Soft}" VerticalAlignment="Center" Margin="10,0,0,0"/>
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
        <Border x:Name="AdminPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="24" Padding="20,16">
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
        <Border x:Name="SearchPanel" Grid.Row="1" Background="{DynamicResource Panel}" CornerRadius="20" Height="40" Padding="18,0" Margin="0,0,0,10">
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
        Background="{DynamicResource Panel}" CornerRadius="21" Height="42" Margin="0,0,6,5" Padding="18,0,10,0">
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
    <CheckBox x:Name="Min" Grid.Column="5" ToolTip="Minimize this app when Race Mode starts it. Some apps do not allow it."/>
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
        Background="{DynamicResource Panel}" CornerRadius="22" Margin="0,0,6,5" Padding="18,6,12,6">
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="220"/><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <StackPanel VerticalAlignment="Center">
      <TextBlock x:Name="FieldApp" Foreground="{DynamicResource Text}" FontSize="14"/>
      <TextBlock x:Name="FieldName" Foreground="{DynamicResource Soft}" FontSize="11"/>
    </StackPanel>
    <Border x:Name="VrFrame" Grid.Column="1" Background="{DynamicResource Field}" CornerRadius="15" Height="30" Margin="6,0" Padding="12,0">
      <TextBox x:Name="VrText" Background="Transparent" BorderThickness="0" Foreground="{DynamicResource Text}" CaretBrush="{DynamicResource Lime}" VerticalAlignment="Center" MaxLength="120"/>
    </Border>
    <ComboBox x:Name="VrPick" Grid.Column="1" Margin="6,0" Visibility="Collapsed"/>
    <Border x:Name="MonitorFrame" Grid.Column="2" Background="{DynamicResource Field}" CornerRadius="15" Height="30" Margin="6,0" Padding="12,0">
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
        Background="{DynamicResource Panel}" CornerRadius="22" Margin="0,0,6,5" Padding="18,8,10,8">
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

# One app on the main screen: a tile that is filled while the app runs, with buttons for just that app.
$TileXaml = @'
<Border xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Background="{DynamicResource Panel}" CornerRadius="32" Height="64" Margin="0,0,8,8" Padding="20,0,10,0">
  <DockPanel>
    <Button x:Name="Stop" DockPanel.Dock="Right" Content="&#xE711;"/>
    <Button x:Name="Go" DockPanel.Dock="Right" Content="&#xE768;"/>
    <TextBlock x:Name="TileName" Foreground="{DynamicResource Text}" FontSize="14" FontWeight="Medium" VerticalAlignment="Center" TextTrimming="CharacterEllipsis"/>
  </DockPanel>
</Border>
'@

# ---------------- rounded buttons ----------------

# Keeps the ends of a pill button fully round at whatever height it is.
function Enable-Round($Button) {
    [void]$Button.ApplyTemplate()
    $root = $Button.Template.FindName('Root', $Button)
    if (-not $root) { return }
    $root.Add_SizeChanged({ param($source, $evt)
        try { $source.CornerRadius = New-Object System.Windows.CornerRadius($source.ActualHeight / 2) } catch { } })
}

# Run once, when the window has been made.
function Initialize-StyleWindow {
    # Roboto, the Android font, comes with this style. Windows' own font is used if it cannot be read.
    try {
        $fonts = Join-Path $StyleDir 'Fonts'
        if (Test-Path -LiteralPath (Join-Path $fonts 'Roboto-Regular.ttf')) {
            $script:Window.FontFamily = New-Object System.Windows.Media.FontFamily((New-Object System.Uri("$fonts\")), './#Roboto, Segoe UI')
        }
    } catch { }
    foreach ($name in 'SetupButton', 'ShortcutButton', 'CheckButton', 'SaveButton', 'CancelButton', 'AddButton', 'FindButton',
            'HelpButton', 'ProfilesButton', 'ProfileDoneButton', 'AdminLeaveButton', 'AdminCloseButton', 'AdminFixButton',
            'AdminShowButton', 'BackButton', 'OtherButton', 'StylePick', 'StyleBackButton', 'UpdateButton', 'AppsTab', 'LogTab') { Enable-Round $script:Ui[$name] }
}

# ---------------- cards ----------------

# The VR and Monitor pictures are dark on light colors and on the lit card, pale otherwise.
function Set-CardPictures {
    foreach ($pair in @(@{ Ui = 'Vr'; File = 'VR' }, @{ Ui = 'Monitor'; File = 'Monitor' })) {
        $suffix = ''
        if ($script:Theme -eq 'Light' -or $script:Ui["$($pair.Ui)Card"].Tag -eq 'On') { $suffix = ' Light' }
        $script:Ui["$($pair.Ui)Image"].Source = Get-Picture "Card $($pair.File)$suffix.png"
    }
}

# The card for the last used mode is wider and lit up.
function Set-CardLook([string]$Name, [int]$Column, [bool]$On) {
    $card = $script:Ui["${Name}Card"]
    $card.Tag = $(if ($On) { 'On' } else { '' })
    $width = $(if ($On) { 1.5 } else { 1 })
    $script:Ui.Cards.ColumnDefinitions[$Column].Width = New-Object System.Windows.GridLength($width, [System.Windows.GridUnitType]::Star)
    $card.SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($On) { 'Ink' } else { 'Text' }))
    $script:Ui["${Name}Detail"].SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($On) { 'PlateInk' } else { 'DetailText' }))
    $script:Ui["${Name}Title"].FontSize = $(if ($On) { 28 } else { 17 })
    $size = $(if ($On) { 46 } else { 26 })
    if ($Name -eq 'Vr') { $size += 8 }          # the headset is wide, and "VR" in it has to stay readable
    $script:Ui["${Name}Image"].Width = $size
    $script:Ui["${Name}Image"].Height = $size
    $script:Ui["${Name}SimName"].MaxWidth = $(if ($On) { 180 } else { 125 })
    Set-CardPictures
}

# "Last used" follows the sim name.
function Set-CardBadge([string]$Name, [string]$Sim) {
    $badge = 'Last used'
    if ($Sim) { $badge = " $([char]0x00B7) Last used" }
    $script:Ui["${Name}Badge"].Text = $badge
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
    # A running app's tile is filled and squarer; a closed one is a plain pill.
    $tile.SetResourceReference([System.Windows.Controls.Border]::BackgroundProperty, $(if ($running) { 'Fill' } else { 'Panel' }))
    $tile.CornerRadius = New-Object System.Windows.CornerRadius($(if ($running) { 24 } else { 32 }))
    $tile.FindName('TileName').SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty, $(if ($running) { 'Ink' } else { 'Text' }))
    foreach ($name in 'Go', 'Stop') {
        $tile.FindName($name).SetResourceReference([System.Windows.Controls.Control]::ForegroundProperty, $(if ($running) { 'Ink' } else { 'Soft' }))
    }
}

function Initialize-Row($row) { }

# The two looks of a screen button: on ($yes) and off ($no).
function Initialize-Dialog($buttons) { }

function Initialize-Chip($yes, $no) {
    $no.SetResourceReference([System.Windows.Controls.Control]::BackgroundProperty, 'Field')
    foreach ($button in $yes, $no) { Enable-Round $button }
}

function Initialize-FindRow($row, $browse) {
    $browse.Style = $script:Window.FindResource('Pill')
    $browse.Padding = New-Object System.Windows.Thickness(16, 0, 16, 0)
    $browse.SetResourceReference([System.Windows.Controls.Control]::BackgroundProperty, 'Field')
    Enable-Round $browse
}
