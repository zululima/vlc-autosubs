# Installing vlc-autosubs

vlc-autosubs is two files and two lines of VLC settings. It needs VLC 3 with its Lua plugin and
Python 3, and nothing else. The paths below are VLC's on Linux, where it was tested with VLC 3.0.24.

## What goes where

- `src/autosubs` goes to `~/.local/bin/autosubs`, as a copy or a symbolic link, and stays
  executable. The VLC script runs it from that path.
- `src/autosubs.lua` goes to `~/.local/share/vlc/lua/intf/autosubs.lua`, where VLC looks for
  interface scripts of its user.
- VLC's settings file, `~/.config/vlc/vlcrc`, gets these two lines in place of the commented-out
  `#extraintf=` and `#lua-intf=dummy` that VLC writes there:

  ```text
  extraintf=luaintf
  lua-intf=autosubs
  ```

VLC reads them when it starts, so a VLC already running carries on without the script.

## What it does when it runs

When a video file starts, the script waits about a second and a half for VLC to list the video's
subtitle tracks. A video with any, built in or in a subtitle file beside it, is left alone. For
any other it runs `autosubs`, which sends the file's OpenSubtitles hash and size to the
opensubtitles.org search service at `rest.opensubtitles.org`, and when that finds nothing, the
show, season and episode, or title and year, read from the file name. It saves the best English
match beside the video as `<video name>.en.srt`, with OpenSubtitles' advertising lines taken
out, or as `<video name>.en.ass` when the match is in that format, and the script loads it into
the video that is playing.

## Taking it out

Delete `~/.local/bin/autosubs` and `~/.local/share/vlc/lua/intf/autosubs.lua`, and put the two
vlcrc lines back as `#extraintf=` and `#lua-intf=dummy`. The subtitles it saved stay beside their
videos.
