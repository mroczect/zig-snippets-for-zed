# Zig Snippets for Zed

A collection of Zig code snippets for [Zed](https://zed.dev), designed to make writing Zig code faster with reusable templates and placeholders.

The snippets are maintained in [`src/snippets.json`](https://github.com/mroczect/zig-snippets-for-zed/blob/master/src/snippets.json) and installed as `zig.json` in Zed's user snippets directory.

## Installation

Clone the repository:

```bash
git clone https://github.com/mroczect/zig-snippets-for-zed.git
cd zig-snippets-for-zed
```

### Linux

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

### macOS

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

### Windows (CMD)

```cmd
scripts\install.bat
```

### Windows (PowerShell)

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\install.ps1
```

## Manual Installation

Download [`snippets.json`](https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json) and save it as `zig.json` in Zed's snippets directory.

Linux:

```bash
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/zed/snippets"
curl -fL https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json \
  -o "${XDG_CONFIG_HOME:-$HOME/.config}/zed/snippets/zig.json"
```

Windows:

```cmd
mkdir "%APPDATA%\Zed\snippets" 2>nul
curl -fL https://raw.githubusercontent.com/mroczect/zig-snippets-for-zed/master/src/snippets.json -o "%APPDATA%\Zed\snippets\zig.json"
```

## Usage

Open a `.zig` file in Zed, type a snippet prefix, and expand it using `Tab`. Use `Tab` to navigate between placeholders.

If the snippets are not immediately available, run `zed: reload` from the Command Palette.

## License

[MIT](LICENSE)
