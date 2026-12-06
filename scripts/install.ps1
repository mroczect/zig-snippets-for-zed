$ErrorActionPreference = 'Stop'

# Install the Zig snippets from the pinned GitHub Gist revision.
$RawUrl = 'https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json'

if ([string]::IsNullOrWhiteSpace($env:APPDATA)) {
    throw 'APPDATA is not set. Cannot determine the Zed configuration directory.'
}

$SnippetDir = Join-Path $env:APPDATA 'Zed\snippets'
$Destination = Join-Path $SnippetDir 'zig.json'
$TempDownload = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString() + '.json')
$TempInstall = Join-Path $SnippetDir ('.zig.json.tmp.' + [System.Guid]::NewGuid().ToString())

try {
    Write-Host 'Downloading Zig snippets...'
    Invoke-WebRequest -Uri $RawUrl -OutFile $TempDownload

    Write-Host 'Validating JSON and Zed snippet structure...'
    $Content = Get-Content -LiteralPath $TempDownload -Raw -Encoding UTF8
    $Data = $Content | ConvertFrom-Json

    if ($null -eq $Data -or $Data -is [string] -or $Data -is [array]) {
        throw 'Invalid snippet file: expected a JSON object.'
    }

    $Entries = @($Data.PSObject.Properties)
    if ($Entries.Count -eq 0) {
        throw 'Invalid snippet file: the JSON object is empty.'
    }

    foreach ($Entry in $Entries) {
        $Snippet = $Entry.Value
        if ($null -eq $Snippet -or $null -eq $Snippet.PSObject.Properties['body']) {
            throw "Snippet '$($Entry.Name)' is missing required 'body'."
        }

        $Body = $Snippet.body
        if ($Body -isnot [string] -and $Body -isnot [array]) {
            throw "Snippet '$($Entry.Name)' has an invalid 'body'."
        }

        if ($Body -is [array]) {
            foreach ($Line in $Body) {
                if ($Line -isnot [string]) {
                    throw "Snippet '$($Entry.Name)' body must contain only strings."
                }
            }
        }
    }

    New-Item -ItemType Directory -Force -Path $SnippetDir | Out-Null

    if (Test-Path -LiteralPath $Destination) {
        $Timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $Backup = "$Destination.backup.$Timestamp"
        Copy-Item -LiteralPath $Destination -Destination $Backup
        Write-Host "Existing file backed up to: $Backup"
    }

    Copy-Item -LiteralPath $TempDownload -Destination $TempInstall
    Move-Item -LiteralPath $TempInstall -Destination $Destination -Force

    Write-Host "Installed successfully: $Destination"
    Write-Host 'Open a .zig file in Zed and try one of the snippet prefixes.'
    Write-Host 'If snippets are not refreshed, run: zed: reload'
}
finally {
    Remove-Item -LiteralPath $TempDownload -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $TempInstall -Force -ErrorAction SilentlyContinue
}
