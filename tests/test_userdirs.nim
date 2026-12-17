import std/[unittest, os]
import ../src/xdg

test "parses quoted HOME paths and ignores malformed entries":
  let dirs = parseUserDirs("# comment\n\nXDG_DOWNLOAD_DIR=\"$HOME/My Downloads\"\ninvalid\nXDG_DESKTOP_DIR=relative\n", "/tmp/user")
  check dirs.download == "/tmp/user/My Downloads"
  check dirs.desktop == "/tmp/user/Desktop"

test "directory list excludes empty and relative entries":
  when defined(windows):
    check parseDirectoryList("C:\\one;;relative;D:\\two").len == 2
  else:
    check parseDirectoryList("/one::relative:/two") == @["/one", "/two"]
