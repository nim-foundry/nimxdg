# xdg

<img src="https://raw.githubusercontent.com/nim-foundry/nimxdg/wip/assets/logo/nimxdg-logo.png" width="200" align="right" alt="xdg logo">

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Nim Version](https://img.shields.io/badge/nim-2.0%2B-orange.svg)](https://nim-lang.org)

[Source repository](https://github.com/nim-foundry/nimxdg)

A Nim library for resolving XDG Base Directory paths, parsing XDG user directories, and locating or preparing application files. It uses only the Nim standard library.

> **Platform status:** Linux/POSIX path resolution is implemented and tested. macOS and Windows fallback paths are present but have not been tested natively. Windows Known Folder API integration is not implemented yet.

## Contents

- [Quick Start](#quick-start)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [API Reference](#api-reference)
- [Implementation Notes](#implementation-notes)
- [Roadmap](#roadmap)
- [Testing](#testing)
- [Changelog](CHANGELOG.md)
- [References](#references)
- [License](#license)

## Quick Start

```nim
import std/options
import xdg

# Read the resolved directory snapshot.
let paths = loadXdg()
echo paths.configHome
echo paths.dataHome

# Resolve a config file path and create its parent directories.
let settingsPath = configFile("myapp/settings.toml")

# Search config home first, then configured system config directories.
let existing = searchConfigFile("myapp/settings.toml")
if existing.isSome:
  echo existing.get
```

## Features

- **Standard library only:** No external Nim dependencies.
- **Environment-aware:** Reads XDG environment variables when resolving paths; relative home overrides are ignored.
- **File helpers:** Builds paths under the relevant home directory and creates parent directories by default.
- **Search helpers:** Returns `Option[string]` and searches user paths before applicable system paths.
- **User directories:** Parses POSIX `user-dirs.dirs` data, including `$HOME` expansion.
- **Nim 2:** Targets Nim 2.0 and newer.

### Directory values

| Value | Environment override | Typical POSIX default |
|---|---|---|
| Data home | `XDG_DATA_HOME` | `$HOME/.local/share` |
| Config home | `XDG_CONFIG_HOME` | `$HOME/.config` |
| State home | `XDG_STATE_HOME` | `$HOME/.local/state` |
| Cache home | `XDG_CACHE_HOME` | `$HOME/.cache` |
| Binary home | `XDG_BIN_HOME` | `$HOME/.local/bin` |
| Runtime directory | `XDG_RUNTIME_DIR` | Unset if unavailable |
| Data directories | `XDG_DATA_DIRS` | `/usr/local/share`, `/usr/share` |
| Config directories | `XDG_CONFIG_DIRS` | `/etc/xdg` |

On macOS and Windows, platform fallback values are used when the corresponding XDG home override is unset, empty, or relative. Windows currently uses environment-variable fallbacks rather than localized Known Folder APIs.

## Installation

### With Nimble

```sh
nimble install xdg
```

### Local development

Clone the repository and import from its `src` directory:

```sh
git clone https://github.com/nim-foundry/nimxdg.git
cd nimxdg
nim c --path:src your_program.nim
```

### Requirements

- Nim 2.0 or later
- No external dependencies

## Usage

### Resolve directories

`loadXdg()` reads the environment and returns an `XdgPaths` snapshot. Module-level accessors such as `configHome()` and `dataDirs()` resolve paths on demand; paths are not cached, so `reload()` is a no-op compatibility hook.

```nim
import xdg

let paths = loadXdg()
echo paths.configHome
for directory in paths.dataDirs:
  echo directory

echo userDirs().download
```

Available accessors are `dataHome()`, `configHome()`, `stateHome()`, `cacheHome()`, `binHome()`, `runtimeDir()`, `dataDirs()`, `configDirs()`, and `userDirs()`.

When no runtime directory is configured, `runtimeDir()` returns an empty string. A call to `runtimeFile()` in that state raises `XdgError`.

### Build file paths

File helpers accept a relative path, return its resolved location, and create parent directories by default. They do not create the target file.

```nim
import xdg

let path = configFile("myapp/nested/settings.toml")
# The parent directories are created; the file itself is not.
```

The helpers are `dataFile`, `configFile`, `stateFile`, `cacheFile`, and `runtimeFile`. Set `createParents = false` to skip directory creation. Empty, absolute, and directory-traversing paths raise `XdgError`.

### Search for files

Search functions return `Option[string]`. Data and config searches check the corresponding home directory before system directories, in order. State, cache, and runtime searches currently check only their home directory.

```nim
import std/options
import xdg

let found = searchConfigFile("myapp/settings.toml")
if found.isSome:
  echo found.get
```

Available functions: `searchDataFile`, `searchConfigFile`, `searchStateFile`, `searchCacheFile`, and `searchRuntimeFile`.

### User directories

On POSIX, `userDirs()` reads `user-dirs.dirs` from the resolved config home when that file exists. It recognizes the standard directory keys, expands `$HOME`, and uses conventional home subdirectories for unset entries. Use `parseUserDirs(contents, home)` to parse supplied content directly.

```nim
import xdg

let dirs = parseUserDirs(
  "XDG_DOWNLOAD_DIR=\"$HOME/My Downloads\"\n", "/home/alex")
echo dirs.download # /home/alex/My Downloads
```

## API Reference

### Types

- `XdgPaths`: resolved home directories, search lists, and user directories.
- `XdgUserDirs`: desktop, download, documents, music, pictures, videos, templates, and public-share paths.
- `XdgError`: error raised for invalid file-helper inputs or path creation failures.

### Core functions

| Function | Description |
|---|---|
| `loadXdg(): XdgPaths` | Resolve paths from the current environment and platform defaults. |
| `parseDirectoryList(value): seq[string]` | Split a platform path list and filter empty or relative entries. |
| `parseUserDirs(contents, home): XdgUserDirs` | Parse user-directory configuration text. |
| `reload()` | Compatibility hook; no cache is maintained. |

### File and search helpers

| Category | Functions |
|---|---|
| Build path | `dataFile`, `configFile`, `stateFile`, `cacheFile`, `runtimeFile` |
| Search | `searchDataFile`, `searchConfigFile`, `searchStateFile`, `searchCacheFile`, `searchRuntimeFile` |

## Implementation Notes

- Home-directory XDG environment values must be absolute to be accepted.
- Directory-list entries that are empty or relative are discarded.
- File helper paths must be relative and cannot contain a `..` segment.
- POSIX-created parent directories are assigned user-only read, write, and execute permissions.
- Environment resolution happens on each call; there is no mutable global cache.

## Roadmap

- Add and test Windows `SHGetKnownFolderPath` bindings.
- Verify macOS and Windows behavior on native platforms.
- Extract platform-specific resolution into dedicated modules.
- Define and implement additional search paths for state, cache, and runtime files where appropriate.

## Testing

Run the test suite from the repository root:

```sh
nimble test
```

The tests cover relative override rejection, directory-list filtering, file path validation and creation, search precedence, and user-directory parsing.

## References

- [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/)
- [XDG User Directories](https://www.freedesktop.org/wiki/Software/xdg-user-dirs/)

## License

MIT License - Copyright (c) 2026 Antonio Ognio. See [LICENSE](LICENSE).

Made with ❤️ from 🇵🇪. El Perú es clave 🔑.
