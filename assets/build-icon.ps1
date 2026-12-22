# Render the WPF source at each shell size and wrap its PNG frames in one ICO.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationCore,PresentationFramework,WindowsBase
$source = Get-Content -LiteralPath "$PSScriptRoot/cloud-pig.xaml" -Raw -Encoding UTF8
$sizes = @(256,128,96,80,64,48,40,32,24,20,16)
$output = [IO.MemoryStream]::new()
$writer = [IO.BinaryWriter]::new($output)
try {
    $writer.Write([uint16]0)
    $writer.Write([uint16]1)
    $writer.Write([uint16]$sizes.Count)
    $offset = 6 + 16*$sizes.Count
    $frames = @()
    foreach($n in $sizes) {
        $canvas = [Windows.Markup.XamlReader]::Parse($source)
        if($n -le 32) {
            $canvas.FindName("Glints").Visibility='Collapsed'
            $canvas.FindName("Pig").RenderTransform=[Windows.Media.ScaleTransform]::new(1.08,1.08,64,60)
            foreach($id in 'Eyes','Nose') {
                $shape=$canvas.FindName($id)
                $shape.Stroke=$shape.Fill
                $shape.StrokeThickness=1.5
            }
        }
        if ($n -le 24) {
            foreach($id in 'Paws','Smile','Spark') { $canvas.FindName($id).Visibility='Collapsed' }
        }
        $canvas.Measure([Windows.Size]::new(128,128))
        $canvas.Arrange([Windows.Rect]::new(0,0,128,128))
        $canvas.UpdateLayout()
        $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new($n,$n,($n*0.75),($n*0.75),[Windows.Media.PixelFormats]::Pbgra32)
        $bmp.Render($canvas)
        $encoder = [Windows.Media.Imaging.PngBitmapEncoder]::new()
        $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
        $png = [IO.MemoryStream]::new()
        $encoder.Save($png)
        $frames += ,($png.ToArray())
        $writer.Write([byte]($n%256))
        $writer.Write([byte]($n%256))
        $writer.Write([uint16]0)
        $writer.Write([uint16]1)
        $writer.Write([uint16]32)
        $writer.Write([uint32]$png.Length)
        $writer.Write([uint32]$offset)
        $offset += $png.Length
        $png.Dispose()
    }
    foreach($frame in $frames) { $writer.Write([byte[]]$frame) }
    [IO.File]::WriteAllBytes("$PSScriptRoot/cloud-pig.ico",$output.ToArray())
} finally { $writer.Dispose() }
