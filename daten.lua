--[[ WoWUtils Plus — woher die Zahlen fuer die Spalten „Items" und „Crests" kommen.

Items:  RCLootCouncil fuehrt die Loot-Historie selbst (`RCL:GetHistoryDB()`), je Spieler
        eine Liste mit `date` (YYYY/MM/DD), `time` und `lootWon`. Gezaehlt wird **seit dem
        letzten Weekly-Reset** (Notnagel Kalendertag, wenn die Spiel-API fehlt).
        🔴 Dieselbe Vergabe steht im Verlauf gelegentlich ZWEIMAL (RCL protokolliert sie
        doppelt: gleicher Itemlink, gleicher Tag, aber andere `id`, anderer Boss, anderes
        Instanzfenster — real gesehen 01.10.2026 bei drei Spielern). Gezaehlt wird deshalb
        je Itemlink und Tag nur einmal, sonst zieht der Faktor doppelt ab.
Crests: WowUtils teilt die Waehrungen der Gilde (`WowUtilsAPI.GetCurrency`). Die
        **Obergrenze** steht nur im eigenen Spiel (`C_CurrencyInfo`) und gilt fuer alle gleich.

🔴 Der Aufruf braucht **`Name-Realm`** — ein nackter Name liefert nichts, solange der
Spieler nicht in der eigenen Gruppe steht. Genau diese Form liefert RCL als Kandidatenname.

🔴 Es wird nichts geraten: fehlt eine Quelle, bleibt der Faktor neutral (siehe loot.lua)
und die Spalte zeigt `---`.
]]

local addonName, ns = ...

--- Die vier Creststufen. Nur die hoechste (3446) wirkt als Faktor.
ns.CRESTSTUFEN = {
    { id = 3443, name = "Veteran" },
    { id = 3444, name = "Champion" },
    { id = 3445, name = "Hero" },
    { id = 3446, name = "Mythic" },
}

-- Kurzzeitiger Merker: eine Tabellenzeile wird mehrfach gezeichnet (drei Spalten),
-- jede Zeichnung darf die Historie nicht erneut durchlaufen.
local function kurzMerken(schluessel, funktion, kandidat)
    ns._merker = ns._merker or {}
    local k = schluessel .. "|" .. tostring(kandidat)
    local jetzt = GetTime and GetTime() or 0
    local alt = ns._merker[k]
    if alt and (jetzt - alt.zeit) < 2 then return alt.wert end
    local wert = funktion(kandidat)
    ns._merker[k] = { zeit = jetzt, wert = wert }
    return wert
end

-- ---------------------------------------------------------------------------
-- Items (RCLootCouncil-Historie)
-- ---------------------------------------------------------------------------

--- Die Vergabe-Liste eines Kandidaten. nil, wenn nichts vorliegt.
local function historie(kandidat)
    local RCL = ns.RCL
    if not (RCL and RCL.GetHistoryDB) or not kandidat then return nil end
    local ok, db = pcall(RCL.GetHistoryDB, RCL)
    if not ok or type(db) ~= "table" then return nil end
    local liste = db[kandidat]
    if type(liste) ~= "table" and ns.Normalisiere then
        -- Notnagel: ueber den normalisierten Namen suchen (Gross/Klein, Akzente, Realm).
        local gesucht = ns.Normalisiere(kandidat)
        for name, l in pairs(db) do
            if ns.Normalisiere(name) == gesucht then
                liste = l
                break
            end
        end
    end
    if type(liste) ~= "table" then return nil end
    return liste
end

--- Beginn der laufenden Woche (Weekly-Reset) als Zeitpunkt. nil, wenn die Spiel-API fehlt.
local function wochenAnfang()
    if C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset then
        local ok, s = pcall(C_DateAndTime.GetSecondsUntilWeeklyReset)
        if ok and tonumber(s) then return time() - (604800 - tonumber(s)) end
    end
    return nil
end

--- Ab wann zaehlen die Items: seit dem letzten Weekly-Reset (Mittwoch).
--- 🔴 Verglichen wird als **Text** ("YYYY/MM/DD HH:MM:SS"): RCL legt Datum und Uhrzeit genau
--- in dieser Form ab, beide aus derselben Uhr — also ohne Zeitzonen-Rechnerei.
--- Das Format ist fest breit und nullgefuellt, deshalb sortiert der Text wie die Zeit.
local function seitReset()
    local anfang = wochenAnfang()
    if not anfang then
        return date("%Y/%m/%d 00:00:00")     -- Notnagel, falls die Spiel-API fehlt
    end
    return date("%Y/%m/%d %H:%M:%S", anfang)
end

--- Kurzform der Schwierigkeit aus der RCL-Historie: NHC / HC / M (sonst nil).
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

--- Die Eintraege der Loot-Historie fuer einen Kandidaten: zuerst die MITGELIEFERTE Tabelle
--- (historie.lua, Jonas' kompletter Stand — damit alle dieselben Zahlen sehen), danach was die
--- lokale RCL-Historie seit diesem Stand Neues hat (heutige Vergaben).
--- 🔴 Die lokale RCL-Historie ist pro Rechner: jeder sieht nur, was sein Client miterlebt hat.
--- @return table? { { date, time, name, boss, stufe, itemID, schluessel } }
local function eintraege(kandidat)
    if not kandidat then return nil end
    local aus, gesehen = {}, {}
    local pakete = ns.LootHistorie and ns.LootHistorie[kandidat]
    if not pakete and ns.LootHistorie and ns.Normalisiere then
        local gesucht = ns.Normalisiere(kandidat)
        for name, p in pairs(ns.LootHistorie) do
            if ns.Normalisiere(name) == gesucht then pakete = p; break end
        end
    end
    if pakete then
        for _, z in ipairs(pakete) do
            local tag, zeit, iid, name, boss, diff = z:match("^(.-)\1(.-)\1(.-)\1(.-)\1(.-)\1(.*)$")
            if tag then
                local schluessel = tag .. "|" .. iid
                if not gesehen[schluessel] then
                    gesehen[schluessel] = true
                    aus[#aus + 1] = {
                        date = tag, time = zeit, name = name,
                        boss = (boss ~= "" and boss) or nil,
                        stufe = stufeKurz(diff, nil), itemID = iid, schluessel = schluessel,
                    }
                end
            end
        end
    end
    local liste = historie(kandidat)
    if liste then
        local stand = ns.LootStand
        for _, e in ipairs(liste) do
            if e.lootWon then
                local link = tostring(e.lootWon)
                local tag = tostring(e.date or "")
                local zeit = tostring(e.time or "")
                local iid = link:match("item:(%d+)") or link
                local schluessel = tag .. "|" .. iid
                -- Steht der Spieler in der gelieferten Tabelle, zaehlt lokal nur Neues seit dem
                -- Stand; sonst (unbekannter Spieler) alles, was der eigene Client hat.
                local nehmen = (not pakete) or (stand == nil) or ((tag .. " " .. zeit) > stand)
                if nehmen and link ~= "" and tag ~= "" and not gesehen[schluessel] then
                    gesehen[schluessel] = true
                    aus[#aus + 1] = {
                        date = tag, time = zeit,
                        name = link:match("%[(.-)%]") or "?",
                        boss = e.boss,
                        stufe = stufeKurz(e.difficultyID, e.instance),
                        itemID = iid, schluessel = schluessel, link = link,
                    }
                end
            end
        end
    end
    return (#aus > 0) and aus or nil
end

local function itemsStandRoh(kandidat)
    local liste = eintraege(kandidat)
    if not liste then return nil end
    local grenze = seitReset()
    local gesamt, anzahl, links = 0, 0, {}
    for _, e in ipairs(liste) do
        -- 🔴 NHC fliegt raus (Jonas, 29.12.2026): zaehlt nicht, erscheint nicht — nur in dieser Spalte.
        if e.stufe ~= "NHC" then
            gesamt = gesamt + 1
            local wann = e.date .. " " .. e.time
            if wann >= grenze then
                anzahl = anzahl + 1
                if e.link then links[#links + 1] = e.link end
            end
        end
    end
    return { gesamt = gesamt, seitReset = anzahl, seitResetListe = links, grenze = grenze }
end

--- Items insgesamt und seit dem letzten Weekly-Reset fuer einen Kandidaten.
--- @param kandidat string "Name-Realm"
--- @return table? { gesamt = n, seitReset = n, seitResetListe = { links }, grenze = "…" }
function ns.ItemsStand(kandidat)
    return kurzMerken("items", itemsStandRoh, kandidat)
end

--- Die Items eines Kandidaten nach Wochen, neueste zuerst — fuer den Tooltip der Spalte.
--- 🔴 Dieselbe Vergabe doppelt (gleicher Itemlink, gleicher Tag) zaehlt auch hier nur einmal.
--- @param kandidat string "Name-Realm"
--- @return table? { { name = "Diese Woche"|"Letzte Woche"|"Woche vom 24.12.", items =
---                    { { name = "Itemname", boss = "Ula'tek"|nil, datum = "YYYY/MM/DD" } } } }
function ns.ItemsWochen(kandidat)
    local liste = eintraege(kandidat)
    if not liste then return nil end
    local anfang = wochenAnfang()
    local jetzt = time()
    local wochen = {}
    for _, e in ipairs(liste) do
        if e.stufe ~= "NHC" then
            local tag = e.date
            local nr = 0
            if anfang then
                local wann = tag .. " " .. e.time
                while nr < 52 and wann < date("%Y/%m/%d %H:%M:%S", anfang - nr * 604800) do
                    nr = nr + 1
                end
            end
            local w = wochen[nr]
            if not w then
                local name
                if nr == 0 then
                    name = anfang and "Diese Woche" or "Diese Woche / frueher"
                elseif nr == 1 then
                    name = "Letzte Woche"
                else
                    name = "Woche vom " .. date("%d.%m.", (anfang or jetzt) - nr * 604800)
                end
                w = { name = name, items = {} }
                wochen[nr] = w
            end
            local boss = e.boss
            if boss == "" or boss == "Unknown" then boss = nil end
            w.items[#w.items + 1] = {
                name = e.name,
                boss = boss,
                stufe = e.stufe,
                datum = tag,
            }
        end
    end
    local aus = {}
    for nr = 0, 52 do
        if wochen[nr] then aus[#aus + 1] = wochen[nr] end
    end
    return #aus > 0 and aus or nil
end

-- ---------------------------------------------------------------------------
-- Crests (WowUtils-Waehrung + eigene Obergrenze)
-- ---------------------------------------------------------------------------

local function grenzenRoh()
    if ns._crestGrenzen then return ns._crestGrenzen end
    if not (C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo) then return nil end
    local grenzen, gefunden = {}, false
    for _, stufe in ipairs(ns.CRESTSTUFEN) do
        local ok, ci = pcall(C_CurrencyInfo.GetCurrencyInfo, stufe.id)
        if ok and type(ci) == "table" and tonumber(ci.maxQuantity) then
            grenzen[stufe.id] = tonumber(ci.maxQuantity)
            if grenzen[stufe.id] > 0 then gefunden = true end
        end
    end
    if not gefunden then return nil end
    ns._crestGrenzen = grenzen
    return grenzen
end

--- Obergrenze je Creststufe, gelesen vom EIGENEN Charakter (gilt fuer die ganze Season).
--- @return table? { [id] = grenze }
function ns.CrestGrenzen()
    return grenzenRoh()
end

local function crestStandRoh(kandidat)
    if not (WowUtilsAPI and WowUtilsAPI.GetCurrency) or not kandidat then return nil end
    local ok, w = pcall(WowUtilsAPI.GetCurrency, kandidat)
    if (not ok or type(w) ~= "table") and type(kandidat) == "string" then
        -- Zweiter Versuch ohne Realm: greift, wenn der Spieler in der eigenen Gruppe steht.
        local name = kandidat:match("^([^%-]+)")
        if name and name ~= kandidat then ok, w = pcall(WowUtilsAPI.GetCurrency, name) end
    end
    if not ok or type(w) ~= "table" then return nil end
    local grenzen = ns.CrestGrenzen()
    local stufen, mythic = {}, nil
    for _, stufe in ipairs(ns.CRESTSTUFEN) do
        local e = w[stufe.id]
        if type(e) == "table" then
            local hat = tonumber(e.current) or 0
            local verdient = tonumber(e.totalEarned) or 0
            local grenze = grenzen and grenzen[stufe.id] or nil
            local frei = grenze and math.max(0, grenze - verdient) or nil
            local s = { id = stufe.id, name = stufe.name, hat = hat, verdient = verdient,
                        grenze = grenze, frei = frei }
            stufen[#stufen + 1] = s
            if stufe.id == 3446 then mythic = s end
        end
    end
    if not mythic then return nil end
    return { hat = mythic.hat, frei = mythic.frei, mythic = mythic, stufen = stufen }
end

--- Crest-Zahlen eines Kandidaten. Faktor-Stufe ist Mythic (3446), Eingang = hat + frei.
--- @param kandidat string "Name-Realm"
--- @return table? { hat, frei, mythic, stufen = { {id, name, hat, verdient, grenze, frei}, … } }
function ns.CrestStand(kandidat)
    return kurzMerken("crests", crestStandRoh, kandidat)
end