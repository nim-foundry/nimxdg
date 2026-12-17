import std/[unittest, os, options]
import ../src/xdg

test "creates parents without creating target file":
  let root = getTempDir() / "xdg-test-config"
  putEnv("XDG_CONFIG_HOME", root)
  let target = configFile("myapp/nested/settings.toml")
  check not fileExists(target)
  check dirExists(target.parentDir)

test "rejects absolute and traversal paths":
  expect XdgError: discard configFile("/etc/passwd")
  expect XdgError: discard configFile("../escape")

test "search prioritizes home before system directories":
  let root = getTempDir() / "xdg-search-test"
  let home = root / "home"
  let system = root / "system"
  createDir(home / "app")
  createDir(system / "app")
  writeFile(home / "app/config.toml", "home")
  writeFile(system / "app/config.toml", "system")
  putEnv("XDG_CONFIG_HOME", home)
  putEnv("XDG_CONFIG_DIRS", system)
  check searchConfigFile("app/config.toml").get == home / "app/config.toml"
  removeDir(root)
