# Installing vlc-autosubs

vlc-autosubs is two files and two lines of VLC settings. It needs VLC 3 with its Lua plugin and
Python 3.12 or later, and uses ffmpeg to check the timing when ffmpeg is installed. The paths
below are VLC's on Linux, where it was tested with VLC 3.0.24.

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
show, season and episode, or title and year, read from the file name.

With ffmpeg installed, `autosubs` reads the video's sound and marks each tenth of a second that is
loud in the range of speech. It downloads the English matches one by one, hash matches first,
and for each stretch of 90 seconds finds how far the subtitle's lines must move to fall best on
that speech. A subtitle is kept when at least four in five of the stretches agree on the move to
within 0.3 seconds, and its lines are moved by that much when it is 0.3 seconds or more. Of those
that pass, one in normal case comes before closed captions in all capitals or all lower case. It
tries up to ten, and when none passes it keeps the one closest to passing and says "timing not
confirmed".

It saves the subtitle in `~/.local/share/autosubs` (or `$XDG_DATA_HOME/autosubs`) as
`<file hash>.en.srt`, with OpenSubtitles' advertising lines taken out, or as `<file hash>.en.ass`
when the match is in that format, so nothing is added to the video's folder, and the script loads
it into the video that is playing. The script waits up to a minute for it. The next time the video
plays, the script loads the saved subtitle without looking it up again and without a line on the
video. The hash stays the same when the video is renamed or moved, so the subtitle follows it.
Other players do not look in that folder.

## Taking it out

Delete `~/.local/bin/autosubs` and `~/.local/share/vlc/lua/intf/autosubs.lua`, and put the two
vlcrc lines back as `#extraintf=` and `#lua-intf=dummy`. The subtitles it saved stay in
`~/.local/share/autosubs` until that folder is deleted too.
