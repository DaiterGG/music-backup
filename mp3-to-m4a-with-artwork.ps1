$inputDir = "..\download\mp3"
$outputDir = "..\download\m4a"

Get-ChildItem -Path $inputDir -Filter "*.mp3" | ForEach-Object {

    $inFile = $_.FullName
    $baseName = $_.BaseName
    $outFile = Join-Path $outputDir "$baseName.m4a"

    # skip if already exists
    if (Test-Path $outFile) {
        Write-Host "Skipping: $baseName (already exists)"
        return
    }

    # detect if embedded artwork exists
    $hasArt = & ffprobe -v error `
        -select_streams v:0 `
        -show_entries stream=codec_type `
        -of csv=p=0 `
        "$inFile"

    if ($hasArt) {
        ffmpeg -y -i "$inFile" `
            -map 0:a:0 `
            -map 0:v? `
            -c:a aac -q:a 2 `
            -c:v copy `
            -map_metadata 0 `
            -map_chapters 0 `
            -disposition:v:0 attached_pic `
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
}

$userInput = Read-Host -Prompt "Finish"
