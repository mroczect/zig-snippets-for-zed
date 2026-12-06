
@echo off
setlocal EnableExtensions

set "RAW_URL=https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json"

if not defined APPDATA (
    echo ERROR: APPDATA is not set.
    echo Cannot determine the Zed configuration directory.
    exit /b 1
)

set "SNIPPET_DIR=%APPDATA%\Zed\snippets"
set "DESTINATION=%SNIPPET_DIR%\zig.json"
set "TEMP_DOWNLOAD=%TEMP%\zig-snippets-%RANDOM%-%RANDOM%.json"
set "TEMP_INSTALL=%SNIPPET_DIR%\.zig.json.tmp.%RANDOM%-%RANDOM%"

echo Downloading Zig snippets...

curl.exe -fL "%RAW_URL%" -o "%TEMP_DOWNLOAD%"
if errorlevel 1 (
    echo ERROR: Failed to download Zig snippets.
    goto :cleanup
)

echo Validating JSON and Zed snippet structure...

where python.exe >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is required for JSON validation.
    goto :cleanup
)

python.exe -c "import json,sys; d=json.load(open(sys.argv[1],encoding='utf-8')); assert isinstance(d,dict) and d, 'Expected a non-empty JSON object'; [(None if isinstance(v,dict) and 'body' in v and (isinstance(v['body'],str) or isinstance(v['body'],list) and all(isinstance(x,str) for x in v['body'])) else (_ for _ in ()).throw(ValueError('Invalid snippet: '+k))) for k,v in d.items()]" "%TEMP_DOWNLOAD%"

if errorlevel 1 (
    echo ERROR: Invalid JSON or snippet structure.
    goto :cleanup
)

if not exist "%SNIPPET_DIR%" (
    mkdir "%SNIPPET_DIR%"
    if errorlevel 1 (
        echo ERROR: Cannot create snippet directory.
        goto :cleanup
    )
)

if exist "%DESTINATION%" (
    for /f %%I in ('powershell.exe -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "TIMESTAMP=%%I"

    set "BACKUP=%DESTINATION%.backup.%TIMESTAMP%"

    copy /y "%DESTINATION%" "%BACKUP%" >nul
    if errorlevel 1 (
        echo ERROR: Failed to back up existing snippets.
        goto :cleanup
    )

    echo Existing file backed up to: %DESTINATION%.backup.%TIMESTAMP%
)

copy /y "%TEMP_DOWNLOAD%" "%TEMP_INSTALL%" >nul
if errorlevel 1 (
    echo ERROR: Failed to prepare installation.
    goto :cleanup
)

move /y "%TEMP_INSTALL%" "%DESTINATION%" >nul
if errorlevel 1 (
    echo ERROR: Failed to install snippets.
    goto :cleanup
)

echo.
echo Installed successfully: %DESTINATION%
echo Open a .zig file in Zed and try one of the snippet prefixes.
echo If snippets are not refreshed, run: zed: reload

goto :cleanup_success

:cleanup
set "EXIT_CODE=1"
goto :cleanup_files

:cleanup_success
set "EXIT_CODE=0"

:cleanup_files
if exist "%TEMP_DOWNLOAD%" del /q "%TEMP_DOWNLOAD%" >nul 2>&1
if exist "%TEMP_INSTALL%" del /q "%TEMP_INSTALL%" >nul 2>&1

exit /b %EXIT_CODE%
