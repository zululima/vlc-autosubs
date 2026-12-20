# vlc-autosubs

- Check the lookup without VLC: `XDG_DATA_HOME=$(mktemp -d) src/autosubs <video>` prints a status,
  the video and the details, and exits 1 on `none` or `error`. The empty folder forces a fresh
  lookup, since a video fetched before answers `saved earlier`.
- Check it in VLC with no window:

  ```bash
  timeout 90 cvlc --extraintf=luaintf --lua-intf=autosubs \
    --vout dummy --aout dummy --play-and-exit --run-time 65 \
    -v <video> 2>&1 | grep 'autosubs:'
  ```

  The script waits up to a minute for the lookup, so a shorter run can miss its answer. No line
  means the video already has subtitles or VLC did not find the script, as when `XDG_DATA_HOME` is
  set. VLC runs the files where `src/installing.md` puts them, so copy a changed one there first
  unless it is a link.
- Call one function with `runpy.run_path('src/autosubs')`, which returns them all as a dict. An
  importlib loader leaves `src/__pycache__` in the checkout.
