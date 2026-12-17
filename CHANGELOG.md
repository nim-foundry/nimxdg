# Changelog

Notable changes to `xdg` are documented here. This project follows
[Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-12-17

Initial release.

### Added

- Resolve XDG data, config, state, cache, binary, and runtime paths from the
  environment with absolute-path validation and platform fallbacks.
- Expose data and config search directories, plus application and font paths.
- Parse XDG user-directory configuration and expand `$HOME` entries.
- Provide file path helpers that validate relative paths and create parent
  directories, and search helpers returning `Option[string]`.
- Add Linux tests, package documentation, an MIT license, and project logo.

### Limitations

- Windows Known Folder API bindings are not implemented; Windows currently
  uses environment-variable fallbacks.
- macOS and Windows behavior has not been verified on native systems.
- State, cache, and runtime searches currently search only their home paths.
