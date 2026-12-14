-- Listening Stats: how long you've listened, and to whom, in a panel.
-- Everything stays in the plugin's settings on this computer.

local DAYS = 7          -- how many days are kept one by one
local SAVE_EVERY = 30   -- seconds listened between saves
local PLAY_AFTER = 30   -- seconds before a song counts as played...
local TOP = 5           -- artists shown

local total = musica.settings.get("total", 0)     -- seconds, ever
local plays = musica.settings.get("plays", 0)     -- songs played, ever
local days = musica.settings.get("days", {})      -- "2026-12-14" -> seconds
local artists = musica.settings.get("artists", {}) -- name -> songs played

local heard = 0         -- seconds of the current song
local counted = false   -- the current song is in `plays` already
local unsaved = 0

-- The last DAYS dates, today first. Counted from noon, so a day that is an
-- hour longer or shorter (daylight saving) doesn't skip or repeat a date.
local function lastDays()
  local now = os.date("*t")
  local noon = os.time{ year = now.year, month = now.month, day = now.day, hour = 12 }
  local dates = {}
  for i = 0, DAYS - 1 do dates[i + 1] = os.date("%Y-%m-%d", noon - i * 86400) end
  return dates
end

local function save()
  local kept = {}
  for _, date in ipairs(lastDays()) do kept[date] = days[date] end
  days = kept
  musica.settings.set("total", total)
  musica.settings.set("plays", plays)
  musica.settings.set("days", days)
  musica.settings.set("artists", artists)
  unsaved = 0
end

local function duration(seconds)
  local minutes = seconds // 60
  if minutes < 60 then return string.format("%d min", minutes) end
  return string.format("%d h %02d min", minutes // 60, minutes % 60)
end

local function topArtists()
  local list = {}
  for name, count in pairs(artists) do list[#list + 1] = { name = name, count = count } end
  table.sort(list, function(a, b)
    if a.count ~= b.count then return a.count > b.count end
    return a.name < b.name
  end)
  local items = {}
  for i = 1, math.min(TOP, #list) do
    local n = list[i].count
    items[i] = { title = list[i].name, subtitle = n == 1 and "1 song" or n .. " songs" }
  end
  return items
end

local function show()
  local dates, week = lastDays(), 0
  for _, date in ipairs(dates) do week = week + (days[date] or 0) end
  musica.ui.update("today", { text = duration(days[dates[1]] or 0) })
  musica.ui.update("week", { text = "Last 7 days: " .. duration(week) })
  musica.ui.update("total", { text = string.format("In all: %s, %d %s", duration(total), plays, plays == 1 and "song" or "songs") })
  local items = topArtists()
  musica.ui.update("artists", { items = items })
  musica.ui.update("none", { visible = #items == 0 })
end

musica.ui.panel{ id = "stats", title = "Listening stats", content = {
  { type = "text", text = "Today", style = "secondary" },
  { type = "text", id = "today", style = "title", text = "" },
  { type = "text", id = "week", text = "" },
  { type = "text", id = "total", text = "" },
  { type = "divider" },
  { type = "text", text = "Most played artists", style = "heading" },
  { type = "text", id = "none", style = "secondary", text = "Nobody yet: play some music." },
  { type = "list", id = "artists", items = {} },
} }

musica.ui.settings{
  { type = "text", style = "secondary", text = "A song counts as played after 30 seconds, or half of it when it's shorter than a minute." },
  { type = "button", text = "start over", onClick = function()
    total, plays, days, artists = 0, 0, {}, {}
    save()
    show()
    musica.ui.toast("starting from zero")
  end },
}

musica.on("track", function()
  heard, counted = 0, false
end)

-- Once a second, only while playing: each one is a second listened.
musica.on("position", function()
  local today = os.date("%Y-%m-%d")
  days[today] = (days[today] or 0) + 1
  total = total + 1
  heard = heard + 1
  unsaved = unsaved + 1

  local song = musica.player.current()
  if song and not counted then
    local needed = PLAY_AFTER
    if song.duration > 0 then needed = math.min(needed, song.duration / 2000) end -- ...or half of it
    if heard >= needed then
      counted = true
      plays = plays + 1
      if song.artist ~= "" then artists[song.artist] = (artists[song.artist] or 0) + 1 end
      show()
    end
  end

  if total % 60 == 0 then show() end
  if unsaved >= SAVE_EVERY then save() end
end)

musica.on("shutdown", save)

show()
