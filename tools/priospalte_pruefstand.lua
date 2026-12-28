-- Prüfstand für die Spalte „Priorität" (rclc.lua) mit den echten Dateien.
-- Aufruf: cd ~/dev/wowutilsplus && lua5.1 tools/priospalte_pruefstand.lua
-- Prüft: Einordnung direkt rechts neben „Gewichtet", Zellinhalt aus prioliste.lua,
-- Tooltip, Sortierung, und dass Priorität (auch 10) NICHT in die Gewichtung zählt.
local fehler = 0
local function pruefe(name, soll, ist)
    if tostring(soll) == tostring(ist) then
        print("  OK    " .. name)
    else
        fehler = fehler + 1
        print("  FEHL  " .. name .. "  erwartet=" .. tostring(soll) .. " war=" .. tostring(ist))
    end
end

C_AddOns = { IsAddOnLoaded = function() return true end }
C_Timer = { After = function() end, NewTicker = function() return { Cancel = function() end } end }
SlashCmdList = {}
CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function() end }
end

-- Spalten-Attrappe, die die specs VOLLSTAENDIG behaelt
local spalten, specs = {}, {}
local function index(n) for i, s in ipairs(spalten) do if s.colName == n then return i end end end
vw = {}
function vw:AddColumn(spec, ziel, position)
    assert(index(spec.colName) == nil, "doppelte Spalte " .. spec.colName)
    if spec.sortnext then assert(index(spec.sortnext), "sortnext ins Leere: " .. spec.colName) end
    local stelle = #spalten
    if ziel then stelle = (position == "before") and (index(ziel) - 1) or index(ziel) end
    table.insert(spalten, stelle + 1, { colName = spec.colName, name = spec.name, sortnext = spec.sortnext })
    specs[spec.colName] = spec
end
function vw:GetColumn(n) return (index(n) and spalten[index(n)]) end
function vw:RemoveColumn(n) local i = index(n); if i then table.remove(spalten, i) end end
vw.frame = { Update = function() end }
vw:AddColumn({ colName = "wowutils", name = "WowUtils" })

local modul
RCL = {
    NewModule = function(self, name) modul = { SecureHook = function() end, name = name }; return modul end,
    GetActiveModule = function() return vw end,
    GetModule = function() return nil end,
    GetLootTable = function() return {} end,
}
_G.WowUtilsPlusDB = { einstellungen = {} }
LibStub = function(name)
    if name == "AceAddon-3.0" then return { GetAddon = function() return RCL end } end
    if name == "AceConfig-3.0" then return { RegisterOptionsTable = function() end } end
    if name == "AceConfigDialog-3.0" then return { BlizOptionsIDMap = {}, AddToBlizOptions = function() end } end
    return {}
end

local ns = {}
local function lade(d, darfFehler)
    local f = assert(loadfile(d))
    local ok, e = pcall(f, "wowutilsplus", ns)
    if not ok and not darfFehler then print("Ladefehler " .. d .. ": " .. tostring(e)); fehler = fehler + 1 end
end
lade("gewichte.lua"); lade("prioliste.lua"); lade("core.lua", true); lade("rclc.lua")

print("A) Spalte wird eingehaengt und steht direkt rechts neben Gewichtet")
modul:SpalteEinhaengen()
local namen = {}
for _, s in ipairs(spalten) do namen[#namen + 1] = s.colName end
pruefe("Reihenfolge", "wowutils, wowutilsplus, wowutilsplusprio, wowutilsplusitems, wowutilsplusroll", table.concat(namen, ", "))
pruefe("Spaltentitel", "Priorität", specs.wowutilsplusprio and specs.wowutilsplusprio.name)
pruefe("sortnext", "wowutilsplus", specs.wowutilsplusprio and specs.wowutilsplusprio.sortnext)
pruefe("DoCellUpdate gesetzt", true, type(specs.wowutilsplusprio.DoCellUpdate) == "function")

print("B) Echte Zelle: echte Namen aus prioliste.lua (mit Realm, wie RCL sie liefert)")
local text = { w = false, wrap = false, farbe = nil }
local fframe = {
    text = {
        SetWordWrap = function(self, v) text.w = v end,
        SetNonSpaceWrap = function(self, v) text.wrap = v end,
        SetText = function(self, t) text.t = t end,
        SetTextColor = function(self, r, g, b) text.farbe = { r, g, b } end,
    },
    scripte = {},
}
function fframe:SetScript(ev, f) self.scripte[ev] = f end

local tooltipZeilen = {}
GameTooltip = {
    SetOwner = function() end,
    AddLine = function(self, t) tooltipZeilen[#tooltipZeilen + 1] = t end,
    AddDoubleLine = function(self, l, r) tooltipZeilen[#tooltipZeilen + 1] = tostring(l) .. " " .. tostring(r) end,
    Show = function() end,
    Hide = function() end,
}
local daten = { { name = "Auriga-Deknador" }, { name = "Balren-Paldros" }, { name = "Niemand-Unbekannt" } }
local function zelle(realrow)
    tooltipZeilen = {}
    ns.UpdateZellePrio(nil, fframe, daten, nil, realrow, realrow, 1, true)
    return text.t, tooltipZeilen
end
local t1 = zelle(1); pruefe("Auriga zeigt", "5", t1)
local t2 = zelle(2); pruefe("Balren zeigt", "2", t2)
local t3 = zelle(3); pruefe("Unbekannt zeigt", "–", t3)
pruefe("Umlaut-Name mit Umlaut aus Daten", "3", zelle(1) and (function() daten[4] = { name = "Dránash" }; return zelle(4) end)())

print("C) Tooltip der Spalte")
zelle(2)
fframe.scripte.OnEnter(fframe)          -- im Spiel loest RCL das bei der Maus aus
local tip = table.concat(tooltipZeilen, " | ")
pruefe("Tooltip nennt Priorität+Zahl", true, tip:find("Priorit") ~= nil and tip:find("%d+") ~= nil)
pruefe("Tooltip sagt 'nicht in die Gewichtung'", true, tip:find("nicht in die Gewichtung") ~= nil)
zelle(3)
fframe.scripte.OnEnter(fframe)
pruefe("Tooltip bei fehlender Prio", true, (table.concat(tooltipZeilen, " ")):find("Keine Priorit") ~= nil)

print("D) Sortieren der Prio-Spalte")
local cv = specs.wowutilsplusprio.comparesort
local self = { data = daten }
pruefe("2 vor 5", true, cv(self, 2, 1))
pruefe("5 nicht vor 2", false, cv(self, 1, 2))
pruefe("Unbekannt ganz hinten", false, cv(self, 4, 2))

print("E) Priorität zählt nicht in die Gewichtung")
local g1, i1 = ns.Gewichten(1000, "DAMAGER", "Auriga-Deknador")   -- prio 5
local alt = ns.PRIO["auriga"]
ns.PRIO["auriga"] = nil
local g0, i0 = ns.Gewichten(1000, "DAMAGER", "Auriga-Deknador")   -- ohne Prio
ns.PRIO["auriga"] = 10
local g10, i10 = ns.Gewichten(1000, "DAMAGER", "Auriga-Deknador") -- Platz 10
ns.PRIO["auriga"] = alt
pruefe("Prio 5: Faktor 1.00", 1.0, i1.prioFaktor)
pruefe("Prio 5: Wert", g1, g0)
pruefe("Prio 10: Wert wie ohne Prio", g10, g0)
pruefe("Prio 10: Faktor 1.00", 1.0, i10.prioFaktor)
pruefe("Prio 5 gemerkt (für Anzeige)", 5, i1.prio)
pruefe("Prio 10 gemerkt (für Anzeige)", 10, i10.prio)
pruefe("PrioFaktor(10) = 1.00", 1.0, ns.PrioFaktor(10))

print("F) Gewichte aus der ausgelieferten Datei: kein Movement je Spieler")
local mitMovement = 0
for k, v in pairs(ns.LEISTUNG_SPIELER) do
    if type(v) == "table" and v.movement ~= nil then mitMovement = mitMovement + 1 end
end
pruefe("Spieler mit movement-Wert", 0, mitMovement)

print("G) Tooltip von Gewichtet: keine Prio-/Movement-Zeile mehr")
local quelle = io.open("rclc.lua"):read("*a")
pruefe("keine 'Prio: '-Zeile im Tooltip", nil, quelle:find('"Prio: "', 1, true))
pruefe("keine Movement-Zeile im Tooltip", nil, quelle:find("Movement: -", 1, true))

print("Fehler: " .. fehler)
os.exit(fehler == 0 and 0 or 1)
