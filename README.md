![vlc-autosubs: VLC fetches subtitles on its own, by file hash first](src/assets/banner.png)

When VLC starts a video from your disk that has no subtitle track, built in or beside it, the
script `src/autosubs.lua` looks the file up on OpenSubtitles by its hash, then by its name. It
keeps the first English subtitle whose lines fall on the speech in the video's sound, saves it
in `~/.local/share/autosubs`, out of the video's folder, and loads it.

`src/autosubs` does the lookup, and also runs on its own with video files or folders as its
arguments. It needs Python 3.12 or later, ffmpeg for the timing check, and no OpenSubtitles
account. More in [src/installing.md](src/installing.md). Tested with VLC 3.0.24 on Linux.
