Add-Type -AssemblyName System.Drawing

$imageDir = "C:\Projects\agrokshaai\assets\images"
$maxWidth = 300
$files = Get-ChildItem -Path $imageDir -Filter "*.png"

$totalOriginal = 0
$totalNew = 0

foreach ($file in $files) {
    $originalSize = $file.Length
    $totalOriginal += $originalSize

    try {
        $img = [System.Drawing.Image]::FromFile($file.FullName)
        
        if ($img.Width -gt $maxWidth) {
            $ratio = $maxWidth / $img.Width
            $newHeight = [math]::Round($img.Height * $ratio)
            
            $newImg = New-Object System.Drawing.Bitmap($maxWidth, $newHeight)
            $graphics = [System.Drawing.Graphics]::FromImage($newImg)
            $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $graphics.DrawImage($img, 0, 0, $maxWidth, $newHeight)
            
            $img.Dispose()
            
            # Save to temporary file first
            $tempPath = $file.FullName + ".tmp"
            $newImg.Save($tempPath, [System.Drawing.Imaging.ImageFormat]::Png)
            $newImg.Dispose()
            $graphics.Dispose()
            
            # Replace original
            Remove-Item $file.FullName -Force
            Rename-Item $tempPath $file.Name
            
            $newSize = (Get-Item $file.FullName).Length
            $totalNew += $newSize
            Write-Host "Compressed $($file.Name): $([math]::Round($originalSize/1KB)) KB -> $([math]::Round($newSize/1KB)) KB"
        } else {
            $img.Dispose()
            $totalNew += $originalSize
        }
    } catch {
        Write-Host "Error processing $($file.Name): $_"
    }
}

Write-Host "`n--- Summary ---"
Write-Host "Original total size: $([math]::Round($totalOriginal / 1MB, 2)) MB"
Write-Host "New total size: $([math]::Round($totalNew / 1MB, 2)) MB"
Write-Host "Saved: $([math]::Round(($totalOriginal - $totalNew) / 1MB, 2)) MB"
