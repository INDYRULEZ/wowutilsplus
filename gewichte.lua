-- Automatisch erzeugt — NICHT von Hand editieren.
-- Quelle: Weboberfläche (Loot-Council-Prioritäten), Stand: 30.11.2026 18:31

local _, ns = ...

ns.WEIGHTS = {
    HEALER  = { factor = 0.95 },
    TANK    = { factor = 0.95 },
    DAMAGER = { factor = 1.00 },
}

-- Faktor nach Wunschlisten-Priorität (1 = Best in Slot, 2 = Upgrade).
-- Nur diese beiden sind belegt; alles andere bleibt bei 1.00.
-- Ist der Bereich auf der Seite abgeschaltet, stehen hier 1.00/1.00.
ns.WUNSCH = {
    [1] = 1.00,   -- Best in Slot
    [2] = 0.50,   -- Upgrade
}

-- Items seit Reset / Crests — Stellschrauben der Weboberflaeche.
-- Items:      Abzug je Item, das der Spieler SEIT DEM LETZTEN WEEKLY-RESET
--             erhalten hat; der Faktor faellt nicht unter ITEMS_UNTEN.
--             Die Gesamtzahl der Items wird nur angezeigt.
-- Crests:      Faktor linear von CREST_MIN (0 Crests) bis 1.00 ab CREST_SCHWELLE.
--              Eingang ist 'hat + diese Woche noch frei' (nur Stufe Mythic).
-- Ist der Bereich auf der Seite abgeschaltet, steht hier 0.000 / 1.000.   (Bereich ist abgeschaltet)
ns.ITEMS_HEUTE_ABZUG = 0.000
ns.ITEMS_UNTEN = 0.500
ns.CREST_MIN = 1.000
ns.CREST_SCHWELLE = 80

-- Leistungs-Faktoren: Average log, First kill log, Movement/Survival.
-- Die Werte je Spieler werden spaeter automatisch berechnet und hier eingesetzt;
-- vorerst neutral 1.00 (ohne Wirkung).
ns.LEISTUNG = {
    average   = 1.00,   -- Average log (je Spieler siehe unten)
    firstkill = 1.00,   -- First kill log
    movement  = 1.00,   -- Movement/Survival
}

-- Leistungswerte je Spieler, automatisch aus Warcraft Logs.
-- average:   Median der Parse-Prozente ueber die letzten 12 mythischen Kills
--            der eigenen Gilde. 100er Log = 1.00, 0er Log = 0.85 (linear).
-- firstkill: Rangfolge in den mythischen Erst-Kills, Platz 1 ohne Abzug, letzter Platz -20 %.
-- movement:  von Hand auf der Seite gepflegt, dort als Abzug in Prozent
--            (hoechstens 20 %, also Faktor bis 0.80).
ns.LEISTUNG_AVG_ABZUG = 0.150
ns.LEISTUNG_KADERSCHNITT = 58.8
ns.LEISTUNG_SPIELER = {
    ["amacia"] = { average = 0.94, firstkill = 0.91, movement = 0.91 },   -- Amacia · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["auriga"] = { average = 0.94, avgMedian = 60.0, avgKills = 2, firstkill = 0.82, fkPlatz = 19, fkVon = 21, fkAnteil = 70.7, fkKaempfe = 1, fkMenge = 259417, movement = 0.91 },   -- Auriga · Average 60,0 % (2 Kills) · Erst-Kill Platz 19/21 · Ersatz aus Kader-Median: Movement
    ["balren"] = { average = 0.93, avgMedian = 51.0, avgKills = 10, firstkill = 0.95, fkPlatz = 6, fkVon = 21, fkAnteil = 87.2, fkKaempfe = 6, fkMenge = 207919, movement = 0.94 },   -- Balren · Average 51,0 % (10 Kills) · Erst-Kill Platz 6/21 · Movement -6,0 %
    ["blitzfaust"] = { average = 0.91, avgMedian = 38.0, avgKills = 9, firstkill = 0.89, fkPlatz = 12, fkVon = 21, fkAnteil = 78.1, fkKaempfe = 3, fkMenge = 196202, movement = 0.88 },   -- Blitzfaust · Average 38,0 % (9 Kills) · Erst-Kill Platz 12/21 · Movement -12,0 %
    ["cep"] = { average = 0.99, avgMedian = 92.0, avgKills = 6, firstkill = 0.97, fkPlatz = 4, fkVon = 21, fkAnteil = 91.0, fkKaempfe = 6, fkMenge = 245196, movement = 0.90 },   -- Cep · Average 92,0 % (6 Kills) · Erst-Kill Platz 4/21 · Movement -10,0 %
    ["cheliia"] = { average = 0.92, avgMedian = 47.5, avgKills = 12, firstkill = 0.93, fkPlatz = 8, fkVon = 21, fkAnteil = 84.7, fkKaempfe = 6, fkMenge = 230979, movement = 0.90 },   -- Cheliia · Average 47,5 % (12 Kills) · Erst-Kill Platz 8/21 · Movement -10,0 %
    ["crashi"] = { average = 0.94, firstkill = 0.91, movement = 0.91 },   -- Crashì · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["dranash"] = { average = 0.93, firstkill = 0.86, fkPlatz = 15, fkVon = 21, movement = 0.92 },   -- Dránash · Average 50,0 % von Hand · Erst-Kill Platz 15/21 von Hand · Movement -8,0 %
    ["exorzist"] = { average = 0.94, avgMedian = 58.0, avgKills = 10, firstkill = 0.91, fkPlatz = 10, fkVon = 21, fkAnteil = 75.1, fkKaempfe = 7, fkMenge = 378065, movement = 0.91 },   -- Exorzist · Average 58,0 % (10 Kills) · Erst-Kill Platz 10/21 von Hand · Movement -9,0 %
    ["garshu"] = { average = 0.93, avgMedian = 53.0, avgKills = 12, firstkill = 0.88, fkPlatz = 13, fkVon = 21, fkAnteil = 76.7, fkKaempfe = 7, fkMenge = 198094, movement = 0.90 },   -- Garshû · Average 53,0 % (12 Kills) · Erst-Kill Platz 13/21 · Movement -10,0 %
    ["gweni"] = { average = 0.87, avgMedian = 16.0, avgKills = 2, firstkill = 0.96, fkPlatz = 5, fkVon = 21, fkAnteil = 88.7, fkKaempfe = 4, fkMenge = 199003, movement = 0.96 },   -- Gwêni · Average 16,0 % (2 Kills) · Erst-Kill Platz 5/21 · Movement -4,0 %
    ["hyperhardw"] = { average = 0.94, avgMedian = 59.5, avgKills = 12, firstkill = 0.91, fkPlatz = 10, fkVon = 21, fkAnteil = 80.1, fkKaempfe = 6, fkMenge = 231237, movement = 0.91 },   -- Hyperhardw · Average 59,5 % (12 Kills) · Erst-Kill Platz 10/21 · Movement -9,0 %
    ["indydrakes"] = { average = 0.91, avgMedian = 42.5, avgKills = 12, firstkill = 0.86, fkPlatz = 15, fkVon = 21, fkAnteil = 76.3, fkKaempfe = 6, fkMenge = 218819, movement = 0.98 },   -- Indydrakes · Average 42,5 % (12 Kills) · Erst-Kill Platz 15/21 · Movement -2,0 %
    ["iowol"] = { average = 0.99, avgMedian = 94.0, avgKills = 3, firstkill = 0.94, fkPlatz = 7, fkVon = 21, fkAnteil = 85.0, fkKaempfe = 2, fkMenge = 295639, movement = 0.90 },   -- Iòwól · Average 94,0 % (3 Kills) · Erst-Kill Platz 7/21 · Movement -10,0 %
    ["itchytoes"] = { average = 0.90, avgMedian = 31.0, avgKills = 2, firstkill = 0.81, fkPlatz = 20, fkVon = 21, fkAnteil = 66.1, fkKaempfe = 1, fkMenge = 423274, movement = 0.91 },   -- Itchytoes · Average 31,0 % (2 Kills) · Erst-Kill Platz 20/21 · Ersatz aus Kader-Median: Movement
    ["neyzdk"] = { average = 0.95, avgMedian = 65.0, avgKills = 2, firstkill = 0.84, fkPlatz = 17, fkVon = 21, fkAnteil = 75.9, fkKaempfe = 1, fkMenge = 278607, movement = 0.88 },   -- Neyzdk · Average 65,0 % (2 Kills) · Erst-Kill Platz 17/21 · Movement -12,0 %
    ["notam"] = { average = 0.93, avgMedian = 55.0, avgKills = 9, firstkill = 0.87, fkPlatz = 14, fkVon = 21, fkAnteil = 76.4, fkKaempfe = 7, fkMenge = 199993, movement = 0.87 },   -- Notam · Average 55,0 % (9 Kills) · Erst-Kill Platz 14/21 · Movement -13,0 %
    ["shywen"] = { average = 0.96, avgMedian = 73.0, avgKills = 3, firstkill = 0.92, fkPlatz = 9, fkVon = 21, fkAnteil = 83.1, fkKaempfe = 2, fkMenge = 285781, movement = 0.95 },   -- Shywen · Average 73,0 % (3 Kills) · Erst-Kill Platz 9/21 · Movement -5,0 %
    ["sikkz"] = { average = 0.98, avgMedian = 85.0, avgKills = 12, firstkill = 0.98, fkPlatz = 3, fkVon = 21, fkAnteil = 93.0, fkKaempfe = 7, fkMenge = 243002, movement = 0.94 },   -- Sikkz · Average 85,0 % (12 Kills) · Erst-Kill Platz 3/21 · Movement -6,0 %
    ["silanhunt"] = { average = 0.95, avgMedian = 64.0, avgKills = 11, firstkill = 0.85, fkPlatz = 16, fkVon = 21, fkAnteil = 76.2, fkKaempfe = 7, fkMenge = 221368, movement = 0.96 },   -- Silanhunt · Average 64,0 % (11 Kills) · Erst-Kill Platz 16/21 · Movement -4,0 %
    ["snoow"] = { average = 0.96, firstkill = 0.91, fkPlatz = 10, fkVon = 21 },   -- Snoow · Average 75,0 % von Hand · Erst-Kill Platz 10/21 von Hand
    ["sylnaria"] = { average = 0.94, firstkill = 0.91, movement = 0.91 },   -- Sylnaria · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["thunderdebbo"] = { average = 0.91, avgMedian = 41.0, avgKills = 12, firstkill = 0.85, fkPlatz = 16, fkVon = 21, fkAnteil = 58.0, fkKaempfe = 7, fkMenge = 255859, movement = 0.91 },   -- Thunderdebbo · Average 41,0 % (12 Kills) · Erst-Kill Platz 16/21 von Hand · Movement -9,0 %
    ["tobii"] = { average = 1.00, avgMedian = 99.0, avgKills = 12, firstkill = 1.00, fkPlatz = 1, fkVon = 21, fkAnteil = 100.0, fkKaempfe = 7, fkMenge = 484327, movement = 0.98 },   -- Tobii · Average 99,0 % (12 Kills) · Erst-Kill Platz 1/21 von Hand · Movement -2,0 %
    ["twosocks"] = { firstkill = 0.99, fkPlatz = 2, fkVon = 21, fkAnteil = 94.0, fkKaempfe = 2, fkMenge = 216162, average = 0.99, movement = 0.90 },   -- Twosocks · Erst-Kill Platz 2/21 · uebernommen aus Nebenkey: Average, Movement
    ["vilarie"] = { average = 0.96, avgMedian = 75.0, avgKills = 5, firstkill = 0.90, fkPlatz = 11, fkVon = 21, fkAnteil = 79.9, fkKaempfe = 3, fkMenge = 260777, movement = 0.87 },   -- Vilarie · Average 75,0 % (5 Kills) · Erst-Kill Platz 11/21 · Movement -13,0 %
    ["ßot"] = { average = 0.94, firstkill = 0.91, movement = 0.91 },   -- ßot · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
}