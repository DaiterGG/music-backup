$inputDir = "..\download\flac"
$outputDir = "..\download\m4a"

# Create output directory if it doesn't exist
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

Get-ChildItem -Path $inputDir -Filter "*.flac" | ForEach-Object {

    $inFile = $_.FullName
    $baseName = $_.BaseName
    $outFile = Join-Path $outputDir "$baseName.m4a"

    # Skip if already exists
    if (Test-Path $outFile) {
        Write-Host "Skipping: $baseName (already exists)"
        return
    }

    # Check if the FLAC has embedded artwork
    $hasArt = (& ffprobe -v error `
        -select_streams v `
        -show_entries stream=codec_type `
        -of csv=p=0 `
        "$inFile")

    if ($hasArt) {
        ffmpeg -y -i "$inFile" `
            -map 0:a:0 `
            -map 0:v:0 `
            -c:a aac -q:a 2 `
            -c:v copy `
            -disposition:v:0 attached_pic `
            -map_metadata 0 `
            -map_chapters 0 `
            "$outFile"
    }
    else {
        ffmpeg -y -i "$inFile" `
            -map 0:a:0 `
            -c:a aac -q:a 2 `
            -map_metadata 0 `
            -map_chapters 0 `
            "$outFile"
    }

    Write-Host "Converted: $baseName"
}

Read-Host -Prompt "Finish"