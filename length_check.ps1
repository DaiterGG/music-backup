$csvPath = "..\download\mp3\Ahoy!.csv"
$folder  = "..\download\mp3\"

# Load CSV
$data = Import-Csv $csvPath

# Extract durations into an array
$durations = $data | ForEach-Object { [int]$_."Duration (ms)" }

$files = Get-ChildItem $folder -File |
    Where-Object { $_.Extension -in ".mp3",".flac",".wav",".ogg",".m4a",".aac" }

foreach ($f in $files) {

    # Get duration via ffprobe (seconds)
    $durSec = & ffprobe -v error -show_entries format=duration `
        -of default=noprint_wrappers=1:nokey=1 "$($f.FullName)"

    $durMs = [math]::Round([double]$durSec * 1000)

    # Check if ANY CSV duration is within ±3000 ms
    $match = $durations | Where-Object {
        [math]::Abs($_ - $durMs) -le 3000
    }

    if (-not $match) {
        Write-Host "NOT FOUND (±3s): $($f.Name) -> $durMs ms"
    }
}

$userInput = Read-Host -Prompt "Finish"
