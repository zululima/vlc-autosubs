![vlc-autosubs: VLC fetches subtitles on its own, by file hash first](src/assets/banner.png)

When VLC starts a video from your disk that has no subtitle track, built in or beside it, the
script `src/autosubs.lua` looks the file up on OpenSubtitles: by its hash first, then by show,
season and episode, or by title and year. The English subtitle it finds is saved beside the video
as `<video name>.en.srt` and loaded, and VLC shows "English subtitles loaded (hash match)" on the
video.

`src/autosubs` does the lookup, and also runs on its own with video files or folders as its
arguments. It needs Python 3 and no OpenSubtitles account.

What it installs and changes, and how to take it out again: [src/installing.md](src/installing.md).
Tested with VLC 3.0.24 on Linux.
