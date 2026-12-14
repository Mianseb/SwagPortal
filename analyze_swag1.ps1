Add-Type -AssemblyName System.Drawing
$file = Get-Item "assets/amazon_swag1.png"
$bmp = New-Object System.Drawing.Bitmap($file.FullName)

$minX = $bmp.Width
$maxX = 0
$minY = $bmp.Height
$maxY = 0

for ($y = 0; $y -lt $bmp.Height; $y += 5) {
    for ($x = 0; $x -lt $bmp.Width; $x += 5) {
        $p = $bmp.GetPixel($x, $y)
        if ($p.R -lt 240 -or $p.G -lt 240 -or $p.B -lt 240) {
            if ($x -lt $minX) { $minX = $x }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}

Write-Host "Non-white content bounds: X=[$minX, $maxX] (width=$($maxX - $minX)), Y=[$minY, $maxY] (height=$($maxY - $minY))"
$bmp.Dispose()
