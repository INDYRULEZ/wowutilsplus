-- Prüfstand: Items-Tooltip je Woche + Boss (daten.lua / rclc.lua) mit der echten RCL-Historie.
-- Aufruf: cd ~/dev/wowutilsplus && lua5.1 tools/items_pruefstand.lua [RCLootCouncil-SV.lua]
-- Ohne Argument wird die Kopie in ~/.hermes/cache/scratch/sv_RCLootCouncil.lua benutzt
-- (vom Gaming-PC: .../WTF/Account/.../SavedVariables/RCLootCouncil.lua).
local fehler = 0
local function pruefe(name, soll, ist)
    if tostring(soll) == tostring(ist) then print("  OK    " .. name)
    else fehler = fehler + 1; print("  FEHL  " .. name .. "  erwartet=" .. tostring(soll) .. " war=" .. tostring(ist)) end
end

C_AddOns = { IsAddOnLoaded = function() return true end }
C_Timer = { After = function() end, NewTicker = function() return { Cancel = function() end } end }
SlashCmdList = {}
CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end
-- Fixe Zeit: Dienstag, 29.12.2026 12:00 (Reset war Mittwoch 23.12. ca. 05:00)
local JETZT = os.time({ year = 2026, month = 12, day = 29, hour = 12, min = 0, sec = 0 })
time = function() return JETZT end
date = function(fmt, t) return os.date(fmt, t) end
C_DateAndTime = { GetSecondsUntilWeeklyReset = function() return 86400 end }  -- Mittwoch 12:00

dofile(arg[1] or "/home/heimlaptop/.hermes/cache/scratch/sv_RCLootCouncil.lua")
local hist = RCLootCouncilLootDB.factionrealm["Alliance - Proudmoore"]["Indydrakes-Proudmoore"]
assert(hist and #hist > 0, "Historie nicht geladen")

local spalten = {}
local vw = {}
function vw:AddColumn(spec, ziel, p) spalten[#spalten+1] = spec end
function vw:GetColumn(n) for _, s in ipairs(spalten) do if s.colName == n then return s end end end
function vw:RemoveColumn(n) end
vw.frame = { Update = function() end }
vw:AddColumn({ colName = "wowutils", name = "WowUtils" })
local modul
RCL = {
    NewModule = function(self, name) modul = { SecureHook = function() end, name = name }; return modul end,
    GetActiveModule = function() return vw end,
    GetModule = function() return nil end,
    GetLootTable = function() return {} end,
    GetHistoryDB = function() return { ["Indydrakes-Proudmoore"] = hist } end,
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
lade("gewichte.lua"); lade("prioliste.lua"); lade("loot.lua"); lade("daten.lua"); lade("core.lua", true); lade("rclc.lua")

print("A) ItemsWochen: echte Historie, neueste Woche zuerst")
local wochen = ns.ItemsWochen("Indydrakes-Proudmoore")
pruefe("Wochen vorhanden", true, wochen ~= nil and #wochen > 0)
for i = 1, math.min(#wochen, 6) do
    print("   " .. wochen[i].name .. " (" .. #wochen[i].items .. ")")
    for _, it in ipairs(wochen[i].items) do
        print("       " .. it.name .. " — " .. tostring(it.boss) .. "  [" .. it.datum .. "]")
    end
end
pruefe("erste Woche ist Diese Woche", "Diese Woche", wochen[1].name)
pruefe("Wochen absteigend", true, #wochen < 2 or (wochen[1].name == "Diese Woche" and (wochen[2].name == "Letzte Woche" or wochen[2].name:find("Woche vom") ~= nil)))
-- Die Doppel-Vergabe vom 01.10. (Grips of Swirling Fury zweimal) darf nur einmal zaehlen
local doppelt = 0
for _, w in ipairs(wochen) do
    for _, it in ipairs(w.items) do
        if it.datum == "2026/10/01" and it.name:find("Grips of Swirling Fury") then doppelt = doppelt + 1 end
    end
end
pruefe("Doppel-Vergabe 01.10. nur einmal", 1, doppelt)
-- Ein Eintrag mit Boss ist dabei
local mitBoss = 0
for _, w in ipairs(wochen) do for _, it in ipairs(w.items) do if it.boss then mitBoss = mitBoss + 1 end end end
pruefe("Eintraege mit Boss vorhanden", true, mitBoss > 10)

print("B) Tooltip der Items-Spalte enthaelt Wochen + Boss")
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
print("---- Tooltip ----")
print(tip)
print("-----------------")
pruefe("Tooltip hat Diese Woche", true, tip:find("Diese Woche") ~= nil)
pruefe("Tooltip hat Woche vom", true, tip:find("Woche vom") ~= nil)
pruefe("Tooltip nennt einen Boss", true, tip:find("Ula'tek") ~= nil or tip:find("Vashnik") ~= nil)
-- Kurzform der Schwierigkeit (NHC/HC/M) an der Item-Zeile
pruefe("Tooltip zeigt Kurzform", true, tip:find("· M") ~= nil or tip:find("· HC") ~= nil)
pruefe("kein NHC in der Spalte (Jonas 29.12.2026)", nil, tip:find("NHC"))
local stufen = {}
for _, w in ipairs(ns.ItemsWochen("Indydrakes-Proudmoore")) do
    for _, it in ipairs(w.items) do stufen[it.stufe] = (stufen[it.stufe] or 0) + 1 end
end
pruefe("jede Zeile hat eine Stufe", 0, stufen[nil] or 0)
print("   Stufen:", "NHC=" .. tostring(stufen["NHC"]), "HC=" .. tostring(stufen["HC"]), "M=" .. tostring(stufen["M"]))
-- 🔴 Die Summe der angezeigten Item-Zeilen MUSS "insgesamt" ergeben (Jonas zaehlt nach).
local gezaehlt = 0
for zeile in tip:gmatch("[^\n]+") do
    if zeile:sub(1, 2) == "  " and not zeile:find("insgesamt") and not zeile:find("seit Reset") then gezaehlt = gezaehlt + 1 end
end
local gesamtSoll = tonumber(tip:match("insgesamt (%d+)"))
pruefe("Summe der Item-Zeilen == insgesamt", gesamtSoll, gezaehlt)
-- Kurzfassung oben: "2 NHC, 10 HC, 9 MYTH"
local zeilen = {}
for zeile in tip:gmatch("[^\n]+") do zeilen[#zeilen + 1] = zeile end
pruefe("Zeile 1 ist Items", "Items", zeilen[1])
pruefe("Zeile 2 ist die Kurzfassung", true, zeilen[2] ~= nil and zeilen[2]:find("HC") ~= nil and zeilen[2]:find("MYTH") ~= nil and zeilen[2]:find("NHC") == nil)
pruefe("kein NHC in irgendeiner Wochen-Zeile", nil, (function()
    for _, w in ipairs(ns.ItemsWochen("Indydrakes-Proudmoore")) do
        for _, it in ipairs(w.items) do if it.stufe == "NHC" then return "NHC" end end
    end
end)())
pruefe("Kurzfassung vor insgesamt", true, zeilen[2]:find("insgesamt") == nil and zeilen[3]:find("insgesamt") ~= nil)
print("   Kurzfassung: " .. tostring(zeilen[2]))
pruefe("Wochenzahl == alle Wochen der Historie", true, #wochen == #ns.ItemsWochen("Indydrakes-Proudmoore"))

print("C) Ohne Wochenquelle kein Absturz (ItemsWochen fehlt)")
local alt = ns.ItemsWochen
ns.ItemsWochen = nil
tooltipZeilen = {}
ns.UpdateZelleItems(nil, fframe, { { name = "Indydrakes-Proudmoore" } }, nil, 1, 1, 1, true)
fframe.scripte.OnEnter(fframe)
pruefe("Tooltip trotzdem da", true, table.concat(tooltipZeilen, "\n"):find("insgesamt") ~= nil)
ns.ItemsWochen = alt

print("Fehler: " .. fehler)
os.exit(fehler == 0 and 0 or 1)
