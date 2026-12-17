version       = "0.1.0"
author        = "Antonio Ognio"
description   = "Cross-platform XDG Base Directory and User Directories specification for Nim"
license       = "MIT"
srcDir        = "src"

requires "nim >= 2.0.0"

task test, "Run the unit test suite":
  exec "nim c -r tests/test_base.nim"
  exec "nim c -r tests/test_files.nim"
  exec "nim c -r tests/test_userdirs.nim"
