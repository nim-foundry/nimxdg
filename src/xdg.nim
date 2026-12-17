import std/[os, strutils, options, sequtils]
import xdg/types
export types, options

proc absoluteEnv(name, fallback: string): string =
  let value = getEnv(name)
  if value.len > 0 and isAbsolute(value): value else: fallback

proc parseDirectoryList*(value: string): seq[string] =
  when defined(windows):
    const separator = ';'
  else:
    const separator = ':'
  for entry in value.split(separator):
    if entry.len > 0 and isAbsolute(entry): result.add(entry)

proc defaultUserDirs(home: string): XdgUserDirs =
  XdgUserDirs(desktop: home / "Desktop", download: home / "Downloads",
    documents: home / "Documents", music: home / "Music", pictures: home / "Pictures",
    videos: home / "Videos", templates: home / "Templates", publicShare: home / "Public")

proc parseUserDirs*(contents, home: string): XdgUserDirs =
  result = defaultUserDirs(home)
  for line in contents.splitLines:
    let item = line.strip
    if item.len == 0 or item[0] == '#': continue
    let equalAt = item.find('=')
    if equalAt < 0: continue
    let key = item[0 ..< equalAt].strip
    if not key.startsWith("XDG_") or not key.endsWith("_DIR"): continue
    var value = item[equalAt + 1 .. ^1].strip
    if value.len < 2 or value[0] notin {'"', '\''} or value[^1] != value[0]: continue
    value = value[1 .. ^2].replace("$HOME", home).replace("${HOME}", home)
    if not isAbsolute(value): continue
    case key
    of "XDG_DESKTOP_DIR": result.desktop = value
    of "XDG_DOWNLOAD_DIR": result.download = value
    of "XDG_DOCUMENTS_DIR": result.documents = value
    of "XDG_MUSIC_DIR": result.music = value
    of "XDG_PICTURES_DIR": result.pictures = value
    of "XDG_VIDEOS_DIR": result.videos = value
    of "XDG_TEMPLATES_DIR": result.templates = value
    of "XDG_PUBLICSHARE_DIR": result.publicShare = value
    else: discard

proc loadXdg*(): XdgPaths =
  let home = getHomeDir().expandFilename
  when defined(macosx):
    let support = home / "Library" / "Application Support"
    let cache = home / "Library" / "Caches"
    result.dataDirs = @[support, "/Library/Application Support"]
    result.configDirs = @[home / "Library/Preferences", "/Library/Preferences"]
  elif defined(windows):
    let local = getEnv("LOCALAPPDATA", home)
    let roaming = getEnv("APPDATA", home)
    let programData = getEnv("PROGRAMDATA", "C:/ProgramData")
    let support = local
    let cache = local / "cache"
    result.dataDirs = @[roaming, programData]
    result.configDirs = @[roaming, programData]
  else:
    let support = home / ".local/share"
    let cache = home / ".cache"
    result.dataDirs = @["/usr/local/share", "/usr/share"]
    result.configDirs = @["/etc/xdg"]
  when defined(macosx) or defined(windows):
    result.dataHome = absoluteEnv("XDG_DATA_HOME", support)
    result.configHome = absoluteEnv("XDG_CONFIG_HOME", support)
    result.stateHome = absoluteEnv("XDG_STATE_HOME", support)
    result.cacheHome = absoluteEnv("XDG_CACHE_HOME", cache)
    result.binHome = absoluteEnv("XDG_BIN_HOME", home / ".local/bin")
    result.runtimeDir = absoluteEnv("XDG_RUNTIME_DIR", support)
  else:
    result.dataHome = absoluteEnv("XDG_DATA_HOME", home / ".local/share")
    result.configHome = absoluteEnv("XDG_CONFIG_HOME", home / ".config")
    result.stateHome = absoluteEnv("XDG_STATE_HOME", home / ".local/state")
    result.cacheHome = absoluteEnv("XDG_CACHE_HOME", home / ".cache")
    result.binHome = absoluteEnv("XDG_BIN_HOME", home / ".local/bin")
    result.runtimeDir = absoluteEnv("XDG_RUNTIME_DIR", "")
  result.dataDirs = if getEnv("XDG_DATA_DIRS").len > 0: parseDirectoryList(getEnv("XDG_DATA_DIRS")) else: result.dataDirs
  result.configDirs = if getEnv("XDG_CONFIG_DIRS").len > 0: parseDirectoryList(getEnv("XDG_CONFIG_DIRS")) else: result.configDirs
  result.applicationDirs = result.dataDirs.mapIt(it / "applications")
  result.fontDirs = result.dataDirs.mapIt(it / "fonts")
  result.userDirs = defaultUserDirs(home)
  when not defined(windows) and not defined(macosx):
    let conf = result.configHome / "user-dirs.dirs"
    if fileExists(conf): result.userDirs = parseUserDirs(readFile(conf), home)

proc dataHome*(): string = loadXdg().dataHome
proc configHome*(): string = loadXdg().configHome
proc stateHome*(): string = loadXdg().stateHome
proc cacheHome*(): string = loadXdg().cacheHome
proc binHome*(): string = loadXdg().binHome
proc runtimeDir*(): string = loadXdg().runtimeDir
proc dataDirs*(): seq[string] = loadXdg().dataDirs
proc configDirs*(): seq[string] = loadXdg().configDirs
proc userDirs*(): XdgUserDirs = loadXdg().userDirs
proc reload*() = discard

proc ensureRelative(path: string) =
  if path.len == 0 or isAbsolute(path): raise newException(XdgError, "path must be non-empty and relative")
  for part in path.split({DirSep, AltSep}):
    if part == "..": raise newException(XdgError, "path must not escape its XDG directory")

proc filePath(base, relPath: string; createParents: bool): string =
  ensureRelative(relPath)
  result = base / relPath
  if createParents:
    let parent = result.parentDir
    if not dirExists(parent):
      try: createDir(parent)
      except OSError as e: raise newException(XdgError, e.msg)
      when defined(posix):
        try: setFilePermissions(parent, {fpUserRead, fpUserWrite, fpUserExec})
        except OSError as e: raise newException(XdgError, e.msg)

proc dataFile*(relPath: string; createParents = true): string = filePath(dataHome(), relPath, createParents)
proc configFile*(relPath: string; createParents = true): string = filePath(configHome(), relPath, createParents)
proc stateFile*(relPath: string; createParents = true): string = filePath(stateHome(), relPath, createParents)
proc cacheFile*(relPath: string; createParents = true): string = filePath(cacheHome(), relPath, createParents)
proc runtimeFile*(relPath: string; createParents = true): string =
  let base = runtimeDir()
  if base.len == 0: raise newException(XdgError, "runtime directory is unavailable")
  filePath(base, relPath, createParents)

proc searchFile(relPath, base: string; dirs: seq[string]): Option[string] =
  ensureRelative(relPath)
  let candidate = base / relPath
  if fileExists(candidate): return some(candidate)
  for dir in dirs:
    let path = dir / relPath
    if fileExists(path): return some(path)
  none(string)
proc searchDataFile*(relPath: string): Option[string] =
  let p = loadXdg(); searchFile(relPath, p.dataHome, p.dataDirs)
proc searchConfigFile*(relPath: string): Option[string] =
  let p = loadXdg(); searchFile(relPath, p.configHome, p.configDirs)
proc searchStateFile*(relPath: string): Option[string] =
  let p = loadXdg(); searchFile(relPath, p.stateHome, @[])
proc searchCacheFile*(relPath: string): Option[string] =
  let p = loadXdg(); searchFile(relPath, p.cacheHome, @[])
proc searchRuntimeFile*(relPath: string): Option[string] =
  let p = loadXdg(); searchFile(relPath, p.runtimeDir, @[])
