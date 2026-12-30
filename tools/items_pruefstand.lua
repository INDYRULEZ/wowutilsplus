-- Prüfstand: Items-Spalte + Tooltip (daten.lua / rclc.lua).
-- Zwei Quellen: mitgelieferte historie.lua (alle sehen dasselbe) + lokale RCL-Historie
-- (nur was der eigene Client seit dem Stand mitbekommen hat).
-- Aufruf: cd ~/dev/wowutilsplus && lua5.1 tools/items_pruefstand.lua
local fehler = 0
local function pruefe(name, soll, ist)
    if tostring(soll) == tostring(ist) then print("  OK    " .. name)
    else fehler = fehler + 1; print("  FEHL  " .. name .. "  erwartet=" .. tostring(soll) .. " war=" .. tostring(ist)) end
end

C_AddOns = { IsAddOnLoaded = function() return true end }
C_Timer = { After = function() end, NewTicker = function() return { Cancel = function() end } end }
SlashCmdList = {}
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end
-- Fixe Zeit: Mittwoch, 30.12.2026 17:40 (Reset war heute ~05:00, naechster in ~11 h)
local JETZT = os.time({ year = 2026, month = 12, day = 30, hour = 17, min = 40, sec = 0 })
time = function() return JETZT end
date = function(fmt, t) return os.date(fmt, t) end
C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 40000 end }  -- ~11 h

local lokaleHistorie = nil
local spalten = {}
local vw = {}
function vw:AddColumn(spec) spalten[#spalten+1] = spec end
function vw:GetColumn(n) for _, s in ipairs(spalten) do if s.colName == n then return s end end end
function vw:RemoveColumn(n) end
vw.frame = { Update = function() end }
vw:AddColumn({ colName = "wowutils", name = "WowUtils" })
RCL = {
    NewModule = function(self, name) return { SecureHook = function() end, name = name } end,
    GetActiveModule = function() return vw end,
    GetModule = function() return nil end,
    GetLootTable = function() return {} end,
    GetHistoryDB = function() return lokaleHistorie end,
}
_G.WowUtilsPlusDB = { einstellungen = {} }
LibStub = function(n)
    if n == "AceAddon-3.0" then return { GetAddon = function() return RCL end } end
    if n == "AceConfig-3.0" then return { RegisterOptionsTable = function() end } end
    if n == "AceConfigDialog-3.0" then return { BlizOptionsIDMap = {}, AddToBlizOptions = function() end } end
    return {}
end

local ns = {}
local function lade(d, okFehler)
    local f = assert(loadfile(d))
    local ok, e = pcall(f, "wowutilsplus", ns)
    if not ok and not okFehler then print("Ladefehler " .. d .. ": " .. tostring(e)); fehler = fehler + 1 end
end
lade("historie.lua"); lade("gewichte.lua"); lade("prioliste.lua"); lade("loot.lua"); lade("daten.lua"); lade("core.lua", true); lade("rclc.lua")
ns._merker = {}

print("A) Nur mitgelieferte Historie (kein lokaler RCL-Vorrat)")
local stand = ns.ItemsStand("Indydrakes-Proudmoore")
local wochen = ns.ItemsWochen("Indydrakes-Proudmoore")
pruefe("Stand vorhanden", true, stand ~= nil)
pruefe("Wochen vorhanden", true, wochen ~= nil and #wochen > 0)
print("   gesamt=" .. tostring(stand and stand.gesamt) .. " seitReset=" .. tostring(stand and stand.seitReset))
for i = 1, math.min(#wochen, 4) do
    print("   " .. wochen[i].name .. " (" .. #wochen[i].items .. ")")
    for _, it in ipairs(wochen[i].items) do
        print("       " .. it.name .. " — " .. tostring(it.boss) .. " · " .. tostring(it.stufe) .. "  [" .. it.datum .. "]")
    end
end
pruefe("Indydrakes: 19 Items (22 minus 2 NHC, minus 1 Doppel-Vergabe)", 19, stand.gesamt)
-- Die Doppel-Vergabe vom 01.10. (Grips of Swirling Fury zweimal) darf nur einmal zaehlen
local doppelt = 0
for _, w in ipairs(wochen) do
    for _, it in ipairs(w.items) do
        if it.datum == "2026/10/01" and it.name:find("Grips of Swirling Fury") then doppelt = doppelt + 1 end
    end
end
pruefe("Doppel-Vergabe 01.10. nur einmal", 1, doppelt)
-- kein NHC
local nhc = 0
for _, w in ipairs(wochen) do for _, it in ipairs(w.items) do if it.stufe == "NHC" then nhc = nhc + 1 end end end
pruefe("kein NHC in der Spalte", 0, nhc)
-- gleiche Zahlen ohne lokale Historie = alle sehen dasselbe
ns._merker = {}
local zweiter = ns.ItemsStand("Balren-Proudmoore")
pruefe("Balren hat Daten aus der Tabelle", true, zweiter ~= nil and zweiter.gesamt > 0)
print("   Balren gesamt=" .. tostring(zweiter and zweiter.gesamt))

print("B) Tooltip der Items-Spalte")
local tooltipZeilen = {}
GameTooltip = {
    SetOwner = function() end,
    AddLine = function(self, t) tooltipZeilen[#tooltipZeilen + 1] = tostring(t) end,
    AddDoubleLine = function(self, l, r) tooltipZeilen[#tooltipZeilen + 1] = tostring(l) .. " " .. tostring(r) end,
    Show = function() end, Hide = function() end,
}
local text = {}
local fframe = { text = { SetWordWrap = function() end, SetNonSpaceWrap = function() end,
    SetText = function(self, t) text.t = t end, SetTextColor = function() end }, scripte = {} }
function fframe:SetScript(ev, f) self.scripte[ev] = f end
ns.UpdateZelleItems(nil, fframe, { { name = "Indydrakes-Proudmoore" } }, nil, 1, 1, 1, true)
pruefe("Zelle zeigt Gesamt + seit Reset", true, tostring(text.t):find("· seit Reset") ~= nil)
fframe.scripte.OnEnter(fframe)
local tip = table.concat(tooltipZeilen, "\n")
pruefe("Tooltip nennt einen Boss", true, tip:find("Ula'tek") ~= nil or tip:find("Vashnik") ~= nil)
pruefe("Tooltip zeigt Kurzform", true, tip:find("· M") ~= nil or tip:find("· HC") ~= nil)
pruefe("kein NHC im Tooltip", nil, tip:find("NHC"))
local gezaehlt = 0
for zeile in tip:gmatch("[^\n]+") do
    if zeile:sub(1, 2) == "  " and not zeile:find("insgesamt") and not zeile:find("seit Reset") then gezaehlt = gezaehlt + 1 end
end
local gesamtSoll = tonumber(tip:match("insgesamt (%d+)"))
pruefe("Summe der Item-Zeilen == insgesamt", gesamtSoll, gezaehlt)
local zeilen = {}
for zeile in tip:gmatch("[^\n]+") do zeilen[#zeilen + 1] = zeile end
pruefe("Zeile 1 ist Items", "Items", zeilen[1])
pruefe("Zeile 2 ist die Kurzfassung", true, zeilen[2] ~= nil and zeilen[2]:find("HC") ~= nil and zeilen[2]:find("MYTH") ~= nil and zeilen[2]:find("NHC") == nil)
pruefe("Kurzfassung vor insgesamt", true, zeilen[2]:find("insgesamt") == nil and zeilen[3]:find("insgesamt") ~= nil)
print("   Kurzfassung: " .. tostring(zeilen[2]))

print("C) Lokale Historie ergaenzt nur Neues nach dem Stand")
local vorher = stand.gesamt
lokaleHistorie = { ["Indydrakes-Proudmoore"] = {
    { date = "2026/12/30", time = "19:00:00", boss = "Ula'tek", difficultyID = 16, instance = "The Venomous Abyss-Mythic",
      lootWon = "|cffa335ee|Hitem:999991::::::::90:1467:::::::|h[Test Item Neu]|h|r" },
    { date = "2026/11/01", time = "19:00:00", boss = "Ula'tek", difficultyID = 16, instance = "The Venomous Abyss-Mythic",
      lootWon = "|cffa335ee|Hitem:888881::::::::90:1467:::::::|h[Test Item Alt]|h|r" },
} }
ns._merker = {}
local nachher = ns.ItemsStand("Indydrakes-Proudmoore")
pruefe("genau 1 neues Item dazu", vorher + 1, nachher.gesamt)
ns._merker = {}
local wochen2 = ns.ItemsWochen("Indydrakes-Proudmoore")
local hatNeu, hatAlt = false, false
for _, w in ipairs(wochen2) do
    for _, it in ipairs(w.items) do
        if it.name == "Test Item Neu" then hatNeu = w.name end
        if it.name == "Test Item Alt" then hatAlt = true end
    end
end
pruefe("neues Item in 'Diese Woche'", "Diese Woche", hatNeu)
pruefe("altes lokales Item nicht doppelt/ignoriert", false, hatAlt)

print("D) Unbekannter Spieler: lokale Historie zaehlt komplett")
lokaleHistorie = { ["Neuling-Test"] = {
    { date = "2026/11/05", time = "19:00:00", boss = "Ula'tek", difficultyID = 15, instance = "X-Heroic",
      lootWon = "|cffa335ee|Hitem:777771::::::::90:1467:::::::|h[Neuling Item]|h|r" },
} }
ns._merker = {}
local neu = ns.ItemsStand("Neuling-Test")
pruefe("Neuling: 1 Item", 1, neu and neu.gesamt)

print("E) Ohne Wochenquelle kein Absturz (ItemsWochen fehlt)")
local alt = ns.ItemsWochen
ns.ItemsWochen = nil
tooltipZeilen = {}
ns._merker = {}
ns.UpdateZelleItems(nil, fframe, { { name = "Indydrakes-Proudmoore" } }, nil, 1, 1, 1, true)
fframe.scripte.OnEnter(fframe)
pruefe("Tooltip trotzdem da", true, table.concat(tooltipZeilen, "\n"):find("insgesamt") ~= nil)
ns.ItemsWochen = alt

print("Fehler: " .. fehler)
os.exit(fehler == 0 and 0 or 1)
