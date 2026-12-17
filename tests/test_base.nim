import std/[unittest, os]
import ../src/xdg

test "ignores relative home override and resolves an absolute fallback":
  let old = getEnv("XDG_CONFIG_HOME")
  putEnv("XDG_CONFIG_HOME", "relative/path")
  let p = loadXdg()
  check p.configHome.isAbsolute
  check p.configHome != "relative/path"
  if old.len == 0: delEnv("XDG_CONFIG_HOME") else: putEnv("XDG_CONFIG_HOME", old)

test "filters empty and relative directory entries":
  let got = parseDirectoryList("/one::relative:/two")
  check got == @["/one", "/two"]
