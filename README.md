# xdg

A dependency-free Nim library for resolving XDG Base Directory paths, parsing XDG user directories, and locating or preparing application files. Requires Nim 2.0 or newer and uses only the standard library.

> **Platform status:** Linux/POSIX behavior is implemented and tested. macOS and Windows have fallback path logic but have not been tested natively. Windows Known Folder API bindings are not implemented yet.

## Installation

Add `xdg` to your project's `requires` in its `.nimble` file, or install this package locally:

```sh
nimble install
```

Import the public API:

```nim
import xdg
```

## Resolve directories

`loadXdg()` reads the current environment and returns a snapshot of the resolved paths. Environment variables are evaluated on each call, so tests and applications can change them between calls.

```nim
import xdg

let paths = loadXdg()
echo paths.configHome
echo paths.dataHome
for dir in paths.dataDirs:
  echo dir

echo userDirs().download
```

Convenience accessors include `dataHome()`, `configHome()`, `stateHome()`, `cacheHome()`, `binHome()`, `runtimeDir()`, `dataDirs()`, `configDirs()`, and `userDirs()`.

On POSIX, the standard defaults include `$HOME/.config`, `$HOME/.local/share`, `$HOME/.local/state`, and `$HOME/.cache`. macOS and Windows use the fallback locations documented by the package specification. A configured path must be absolute; unset, empty, or relative XDG home values fall back to the platform default. `runtimeDir()` returns an empty string when no runtime directory is available.

On POSIX, `userDirs()` reads `user-dirs.dirs` under the resolved config home if present, expands `$HOME`, and otherwise uses conventional directories under the home directory. `parseUserDirs(contents, home)` is also available for parsing supplied content directly.

## File paths and searches

File helpers take a relative path. They return the path under the corresponding XDG home and create parent directories by default, but do not create the target file:

```nim
let settings = configFile("myapp/nested/settings.toml")
# Parent directories are created; settings.toml is not.
```

Available write/path helpers are `dataFile`, `configFile`, `stateFile`, `cacheFile`, and `runtimeFile`. Pass `createParents = false` to skip directory creation. Empty paths, absolute paths, and paths that traverse above the base directory raise `XdgError`. `runtimeFile` also raises `XdgError` if no runtime directory is available.

Search helpers return `Option[string]` and look in the home directory first. Data and config searches then check their system directory lists in order:

```nim
import std/options
import xdg

let found = searchConfigFile("myapp/settings.toml")
if found.isSome:
  echo found.get
```

The helpers are `searchDataFile`, `searchConfigFile`, `searchStateFile`, `searchCacheFile`, and `searchRuntimeFile`. `reload()` is provided as a no-op compatibility hook; paths are not cached.

## Tests

Run the unit suite with:

```sh
nimble test
```

## License

MIT License - Copyright (c) 2026 Antonio Ognio

Made with ❤️ from 🇵🇪. El Perú es clave 🔑.
