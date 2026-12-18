-- Play MIDI files by rendering them to a temporary WAV with fluidsynth.
-- mpv has no MIDI demuxer and no pipe: stream protocol, so we shell out to
-- fluidsynth and re-open the rendered WAV through stream-open-filename.
-- The soundfont and fluidsynth store paths are injected by pkgs.replaceVars.
local soundfont = "@soundfont@"
local fluidsynth = "@fluidsynth@"

-- POSIX shell quoting: SQ = single quote, BS = backslash
local SQ = "'"
local BS = "\\"
local function shq(s)
    return SQ .. s:gsub(SQ, SQ .. BS .. SQ .. SQ) .. SQ
end

local tmpfile

local function cleanup()
    if tmpfile then
        os.remove(tmpfile)
        tmpfile = nil
    end
end

mp.register_event("shutdown", cleanup)

mp.add_hook("on_load", 50, function()
    local path = mp.get_property("path", "")
    local ext = path:match("%.([^%.]+)$")
    if not ext or (ext:lower() ~= "mid" and ext:lower() ~= "midi") then
        return
    end

    cleanup()
    tmpfile = os.tmpname() .. ".wav"
    local cmd = table.concat({
        shq(fluidsynth), "-ni", "-q", "-T", "wav",
        "-F", shq(tmpfile),
        shq(soundfont), shq(path),
    }, " ")
    mp.msg.info("mpv-midi: rendering " .. path)
    if not os.execute(cmd) then
        mp.msg.error("mpv-midi: fluidsynth failed to render " .. path)
        os.remove(tmpfile)
        tmpfile = nil
        return
    end
    mp.set_property("stream-open-filename", tmpfile)
end)