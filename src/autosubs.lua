-- autosubs: when VLC plays a local video with no subtitle track, fetch English
-- subtitles with ~/.local/bin/autosubs, or find the ones it saved, and load
-- them. Enabled in vlcrc with extraintf=luaintf and lua-intf=autosubs.

local HELPER = os.getenv("HOME") .. "/.local/bin/autosubs"
local RUNTIME = os.getenv("XDG_RUNTIME_DIR") or "/tmp"
local VIDEO = {}
for ext in ("mp4 mkv avi m4v mov webm wmv ts mpg mpeg ogv flv divx m2ts"):gmatch("%S+") do
  VIDEO[ext] = true
end

local function sleep(seconds)
  vlc.misc.mwait(vlc.misc.mdate() + seconds * 1000000)
end

local function current_uri()
  local item = vlc.object.input() and vlc.input.item()
  return item and item:uri()
end

local function subtitle_tracks(input)
  local ok, values = pcall(vlc.var.get_list, input, "spu-es")
  local n = 0
  for _, v in ipairs(ok and values or {}) do
    if v >= 0 then n = n + 1 end
  end
  return n
end

local function quote(s)
  return "'" .. (s:gsub("'", "'\\''")) .. "'"
end

local function osd(text)
  vlc.msg.info("autosubs: " .. text)
  pcall(vlc.osd.message, text, nil, "top-left", 4000000)
end

local function handle(uri)
  local path = uri:match("^file://") and vlc.strings.make_path(uri)
  local ext = path and path:match("%.(%w+)$")
  if not ext or not VIDEO[ext:lower()] then return end

  sleep(1.5) -- let the demuxer publish embedded and sidecar subtitle tracks
  local input = vlc.object.input()
  if not input or current_uri() ~= uri or subtitle_tracks(input) > 0 then return end

  local result = string.format("%s/vlc-autosubs-%d", RUNTIME, vlc.misc.mdate())
  os.execute(string.format("%s --result %s %s >/dev/null 2>&1 &",
                           quote(HELPER), quote(result), quote(path)))
  for _ = 1, 120 do
    sleep(0.5)
    local f = io.open(result)
    if f then
      local line = f:read("*l") or ""
      f:close()
      os.remove(result)
      local status, info = line:match("^(%w+)\t(.*)$")
      if status == "ok" then
        local sub, how = info:match("^(.-)\t(.*)$")
        if current_uri() == uri then
          vlc.input.add_subtitle(sub, true)
          if how == "saved earlier" then
            vlc.msg.info("autosubs: loaded " .. sub)
          else
            osd("English subtitles loaded (" .. how .. ")")
          end
        end
      elseif status == "none" then
        osd("No English subtitles found")
      else
        vlc.msg.warn("autosubs: " .. line)
      end
      return
    end
  end
  vlc.msg.warn("autosubs: no answer for " .. path)
end

local function main()
  local last
  while true do
    local uri = current_uri()
    if uri ~= last then
      last = uri
      if uri then handle(uri) end
    end
    sleep(0.5)
  end
end

-- VLC stops an interface script by making mwait raise "Interrupted."
local ok, err = pcall(main)
if not ok and not tostring(err):match("Interrupted") then
  vlc.msg.err("autosubs: " .. tostring(err))
end
