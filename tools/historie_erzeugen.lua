--[[ Erzeugt historie.lua (mitgelieferte Loot-Historie) aus einer RCLootCouncil-SavedVariables.

Aufruf:  lua5.1 tools/historie_erzeugen.lua <RCLootCouncil.lua> <historie.lua> ["YYYY/MM/DD HH:MM:SS"]

Warum: RCLootCouncils Loot-Historie ist pro Rechner (jeder sieht nur, was sein Client
miterlebt hat). Damit die Spalte „Items" bei allen dieselben Zahlen zeigt, liefern wir
Jonas' komplette Historie als feste Tabelle mit; das Addon ergaenzt lokal nur, was seit
dem Stand dazugekommen ist (siehe daten.lua, eintraege()).

Je Spieler eine Liste gepackter Zeilen:  datum\1zeit\1itemID\1name\1boss\1difficultyID
Regeln wie im Addon: NHC fliegt raus, Doppel-Vergaben (Tag + Item-ID) nur einmal,
Boss "" oder "Unknown" wird leer. ]]

local quelle, ziel, stand = arg[1], arg[2], arg[3]
assert(quelle and ziel,
    "Aufruf: lua5.1 tools/historie_erzeugen.lua <RCLootCouncil.lua> <historie.lua> [Stand]")

local function stufeKurz(diffId, instanz)
    diffId = tonumber(diffId)
    if diffId == 14 then return "NHC" end
    if diffId == 15 then return "HC" end
    if diffId == 16 or diffId == 233 then return "M" end
    if diffId == 17 then return "LFR" end
    local s = tostring(instanz or "")
    if s:find("Normal") then return "NHC" end
    if s:find("Heroic") or s:find("Heroisch") then return "HC" end
    if s:find("Mythic") or s:find("Mythisch") then return "M" end
    return nil
end

dofile(quelle)
local db = RCLootCouncilLootDB
assert(type(db) == "table" and type(db.factionrealm) == "table", "RCLootCouncilLootDB fehlt")
if not stand then stand = os.date("%Y/%m/%d %H:%M:%S") end

local spieler, namen = {}, {}
local roh, behalten = 0, 0
for _, realm in pairs(db.factionrealm) do
    for name, liste in pairs(realm) do
        local gesehen, zeilen = {}, {}
        for _, e in ipairs(liste) do
            roh = roh + 1
            local link = tostring(e.lootWon or "")
            local tag = tostring(e.date or "")
            if link ~= "" and tag ~= "" and stufeKurz(e.difficultyID, e.instance) ~= "NHC" then
                local iid = link:match("item:(%d+)") or link
                local schluessel = tag .. "|" .. iid
                if not gesehen[schluessel] then
                    gesehen[schluessel] = true
                    local boss = e.boss
                    if boss == nil or boss == "" or boss == "Unknown" then boss = "" end
                    zeilen[#zeilen + 1] = table.concat({
                        tag,
                        tostring(e.time or ""),
                        iid,
                        link:match("%[(.-)%]") or "?",
                        tostring(boss),
                        tostring(e.difficultyID or ""),
                    }, "\1")
                    behalten = behalten + 1
                end
            end
        end
        if #zeilen > 0 then
            table.sort(zeilen)
            if not spieler[name] then namen[#namen + 1] = name end
            spieler[name] = zeilen
        end
    end
end
table.sort(namen)

local f = assert(io.open(ziel, "w"))
f:write("--[[ Loot-Historie fuer die Spalte Items — NICHT von Hand aendern.\n")
f:write("     Erzeugt aus Jonas' RCLootCouncil-SavedVariables mit tools/historie_erzeugen.lua.\n")
f:write("     Je Spieler: \"datum\\1zeit\\1itemID\\1name\\1boss\\1difficultyID\" (NHC nicht enthalten).\n")
f:write("     Stand: " .. stand .. " ]]\n")
f:write("local addonName, ns = ...\n")
f:write("ns.LootStand = " .. string.format("%q", stand) .. "\n")
f:write("ns.LootHistorie = {\n")
for _, name in ipairs(namen) do
    f:write("[" .. string.format("%q", name) .. "] = {\n")
    for _, z in ipairs(spieler[name]) do
        f:write(string.format("%q", z) .. ",\n")
    end
    f:write("},\n")
end
f:write("}\n")
f:close()
print(string.format("%s: %d Spieler, %d Eintraege (von %d, NHC/leer raus), Stand %s",
    ziel, #namen, behalten, roh, stand))
