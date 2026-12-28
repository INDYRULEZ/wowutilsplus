-- Automatisch erzeugt — NICHT von Hand editieren.
-- Quelle: Weboberfläche (Loot-Council-Prioritäten), Stand: 28.12.2026 18:31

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
ns.LEISTUNG_KADERSCHNITT = 51.0
ns.LEISTUNG_SPIELER = {
    ["auriga"] = { average = 0.93, avgMedian = 51.0, avgKills = 2, firstkill = 0.82, fkPlatz = 18, fkVon = 20, fkAnteil = 70.7, fkKaempfe = 1, fkMenge = 259417, movement = 0.91 },   -- Auriga · Average 51,0 % (2 Kills) · Erst-Kill Platz 18/20 · Ersatz aus Kader-Median: Movement
    ["balren"] = { average = 0.93, avgMedian = 50.0, avgKills = 10, firstkill = 0.95, fkPlatz = 6, fkVon = 20, fkAnteil = 87.2, fkKaempfe = 6, fkMenge = 207919, movement = 0.94 },   -- Balren · Average 50,0 % (10 Kills) · Erst-Kill Platz 6/20 · Movement -6,0 %
    ["blitzfaust"] = { average = 0.91, avgMedian = 37.0, avgKills = 9, firstkill = 0.89, fkPlatz = 11, fkVon = 20, fkAnteil = 78.1, fkKaempfe = 3, fkMenge = 196202, movement = 0.88 },   -- Blitzfaust · Average 37,0 % (9 Kills) · Erst-Kill Platz 11/20 · Movement -12,0 %
    ["bogenbernie"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- Bogenbernie · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["cep"] = { average = 0.97, avgMedian = 82.0, avgKills = 6, firstkill = 0.96, fkPlatz = 5, fkVon = 20, fkAnteil = 91.0, fkKaempfe = 6, fkMenge = 245196, movement = 0.90 },   -- Cep · Average 82,0 % (6 Kills) · Erst-Kill Platz 5/20 · Movement -10,0 %
    ["cerealm"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- Cerealm · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["cheliia"] = { average = 0.92, avgMedian = 45.5, avgKills = 12, firstkill = 0.93, fkPlatz = 8, fkVon = 20, fkAnteil = 84.7, fkKaempfe = 6, fkMenge = 230979, movement = 0.90 },   -- Cheliia · Average 45,5 % (12 Kills) · Erst-Kill Platz 8/20 · Movement -10,0 %
    ["dranash"] = { average = 0.93, firstkill = 0.85, fkPlatz = 15, fkVon = 20, movement = 0.92 },   -- Dránash · Average 50,0 % von Hand · Erst-Kill Platz 15/20 von Hand · Movement -8,0 %
    ["exorzist"] = { average = 0.94, avgMedian = 56.5, avgKills = 10, firstkill = 0.91, fkPlatz = 10, fkVon = 20, fkAnteil = 75.1, fkKaempfe = 7, fkMenge = 378065, movement = 0.91 },   -- Exorzist · Average 56,5 % (10 Kills) · Erst-Kill Platz 10/20 von Hand · Movement -9,0 %
    ["garshu"] = { average = 0.92, avgMedian = 45.5, avgKills = 12, firstkill = 0.88, fkPlatz = 12, fkVon = 20, fkAnteil = 76.7, fkKaempfe = 7, fkMenge = 198094, movement = 0.90 },   -- Garshû · Average 45,5 % (12 Kills) · Erst-Kill Platz 12/20 · Movement -10,0 %
    ["indydrakes"] = { average = 0.91, avgMedian = 40.5, avgKills = 12, firstkill = 0.86, fkPlatz = 14, fkVon = 20, fkAnteil = 76.3, fkKaempfe = 6, fkMenge = 218819, movement = 0.98 },   -- Indydrakes · Average 40,5 % (12 Kills) · Erst-Kill Platz 14/20 · Movement -2,0 %
    ["iowol"] = { average = 0.98, avgMedian = 86.0, avgKills = 3, firstkill = 0.94, fkPlatz = 7, fkVon = 20, fkAnteil = 85.0, fkKaempfe = 2, fkMenge = 295639, movement = 0.90 },   -- Iòwól · Average 86,0 % (3 Kills) · Erst-Kill Platz 7/20 · Movement -10,0 %
    ["itchytoes"] = { average = 0.90, avgMedian = 30.0, avgKills = 2, firstkill = 0.81, fkPlatz = 19, fkVon = 20, fkAnteil = 66.1, fkKaempfe = 1, fkMenge = 423274, movement = 0.91 },   -- Itchytoes · Average 30,0 % (2 Kills) · Erst-Kill Platz 19/20 · Ersatz aus Kader-Median: Movement
    ["neyzdk"] = { average = 0.93, avgMedian = 51.0, avgKills = 2, firstkill = 0.84, fkPlatz = 16, fkVon = 20, fkAnteil = 75.9, fkKaempfe = 1, fkMenge = 278607, movement = 0.88 },   -- Neyzdk · Average 51,0 % (2 Kills) · Erst-Kill Platz 16/20 · Movement -12,0 %
    ["notam"] = { average = 0.93, avgMedian = 51.0, avgKills = 9, firstkill = 0.87, fkPlatz = 13, fkVon = 20, fkAnteil = 76.4, fkKaempfe = 7, fkMenge = 199993, movement = 0.87 },   -- Notam · Average 51,0 % (9 Kills) · Erst-Kill Platz 13/20 · Movement -13,0 %
    ["recnav"] = { average = 0.92, avgMedian = 44.5, avgKills = 4, firstkill = 0.98, fkPlatz = 3, fkVon = 20, fkAnteil = 94.0, fkKaempfe = 1, fkMenge = 228324, movement = 0.91 },   -- Recnav · Average 44,5 % (4 Kills) · Erst-Kill Platz 3/20 · Ersatz aus Kader-Median: Movement
    ["saveane"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- Saveane · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["shywen"] = { average = 0.94, avgMedian = 60.0, avgKills = 3, firstkill = 0.92, fkPlatz = 9, fkVon = 20, fkAnteil = 83.1, fkKaempfe = 2, fkMenge = 285781, movement = 0.95 },   -- Shywen · Average 60,0 % (3 Kills) · Erst-Kill Platz 9/20 · Movement -5,0 %
    ["sikkz"] = { average = 0.96, avgMedian = 73.0, avgKills = 12, firstkill = 0.97, fkPlatz = 4, fkVon = 20, fkAnteil = 93.0, fkKaempfe = 7, fkMenge = 243002, movement = 0.94 },   -- Sikkz · Average 73,0 % (12 Kills) · Erst-Kill Platz 4/20 · Movement -6,0 %
    ["silanhunt"] = { average = 0.94, avgMedian = 60.0, avgKills = 11, firstkill = 0.85, fkPlatz = 15, fkVon = 20, fkAnteil = 76.2, fkKaempfe = 7, fkMenge = 221368, movement = 0.96 },   -- Silanhunt · Average 60,0 % (11 Kills) · Erst-Kill Platz 15/20 · Movement -4,0 %
    ["snoow"] = { average = 0.96, firstkill = 0.91, fkPlatz = 10, fkVon = 20 },   -- Snoow · Average 75,0 % von Hand · Erst-Kill Platz 10/20 von Hand
    ["sylnaria"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- Sylnaria · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["thunderdebbo"] = { average = 0.91, avgMedian = 39.0, avgKills = 12, firstkill = 0.84, fkPlatz = 16, fkVon = 20, fkAnteil = 58.0, fkKaempfe = 7, fkMenge = 255859, movement = 0.91 },   -- Thunderdebbo · Average 39,0 % (12 Kills) · Erst-Kill Platz 16/20 von Hand · Movement -9,0 %
    ["tobii"] = { average = 1.00, avgMedian = 99.0, avgKills = 12, firstkill = 1.00, fkPlatz = 1, fkVon = 20, fkAnteil = 100.0, fkKaempfe = 7, fkMenge = 484327, movement = 0.98 },   -- Tobii · Average 99,0 % (12 Kills) · Erst-Kill Platz 1/20 von Hand · Movement -2,0 %
    ["twosocks"] = { firstkill = 0.99, fkPlatz = 2, fkVon = 20, fkAnteil = 94.0, fkKaempfe = 2, fkMenge = 216162, average = 0.98, movement = 0.90 },   -- Twosocks · Erst-Kill Platz 2/20 · uebernommen aus Nebenkey: Average, Movement
    ["vilarie"] = { average = 0.96, avgMedian = 75.0, avgKills = 5, firstkill = 0.91, fkPlatz = 10, fkVon = 20, fkAnteil = 79.9, fkKaempfe = 3, fkMenge = 260777, movement = 0.87 },   -- Vilarie · Average 75,0 % (5 Kills) · Erst-Kill Platz 10/20 · Movement -13,0 %
    ["vileroze"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- Vileroze · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
    ["ßot"] = { average = 0.93, firstkill = 0.91, movement = 0.91 },   -- ßot · Ersatz aus Kader-Median: Average, Erst-Kill, Movement
}