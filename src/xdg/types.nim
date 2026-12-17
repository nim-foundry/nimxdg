type
  XdgError* = object of CatchableError
  XdgUserDirs* = object
    desktop*, download*, documents*, music*, pictures*, videos*, templates*, publicShare*: string
  XdgPaths* = object
    dataHome*, configHome*, stateHome*, cacheHome*, binHome*, runtimeDir*: string
    dataDirs*, configDirs*, applicationDirs*, fontDirs*: seq[string]
    userDirs*: XdgUserDirs
