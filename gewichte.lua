-- Automatisch erzeugt — NICHT von Hand editieren.
-- Quelle: Weboberfläche (Loot-Council-Prioritäten), Stand: 29.12.2026 12:39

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
ns.LEISTUNG_AVG_ABZUG = 0.150
ns.LEISTUNG_KADERSCHNITT = 48.8
ns.LEISTUNG_SPIELER = {
    ["auriga"] = { average = 0.93, avgMedian = 51.0, avgKills = 3, firstkill = 0.86, fkPlatz = 16, fkVon = 23, fkAnteil = 76.7, fkKaempfe = 2, fkMenge = 311605 },   -- Auriga · Average 51,0 % (3 Kills) · Erst-Kill Platz 16/23
    ["balren"] = { average = 0.93, avgMedian = 51.0, avgKills = 9, firstkill = 0.93, fkPlatz = 9, fkVon = 23, fkAnteil = 87.2, fkKaempfe = 6, fkMenge = 207919 },   -- Balren · Average 51,0 % (9 Kills) · Erst-Kill Platz 9/23
    ["blitzfaust"] = { average = 0.91, avgMedian = 40.5, avgKills = 8, firstkill = 0.87, fkPlatz = 15, fkVon = 23, fkAnteil = 78.1, fkKaempfe = 3, fkMenge = 196202 },   -- Blitzfaust · Average 40,5 % (8 Kills) · Erst-Kill Platz 15/23
    ["bogenbernie"] = { average = 0.92, firstkill = 0.90 },   -- Bogenbernie · Ersatz aus Kader-Median: Average, Erst-Kill
    ["cep"] = { average = 0.97, avgMedian = 82.0, avgKills = 6, firstkill = 0.96, fkPlatz = 5, fkVon = 23, fkAnteil = 90.2, fkKaempfe = 7, fkMenge = 265360 },   -- Cep · Average 82,0 % (6 Kills) · Erst-Kill Platz 5/23
    ["cerealm"] = { average = 0.92, firstkill = 0.90 },   -- Cerealm · Ersatz aus Kader-Median: Average, Erst-Kill
    ["cheliia"] = { average = 0.92, avgMedian = 45.5, avgKills = 12, firstkill = 0.92, fkPlatz = 10, fkVon = 23, fkAnteil = 84.7, fkKaempfe = 7, fkMenge = 255999 },   -- Cheliia · Average 45,5 % (12 Kills) · Erst-Kill Platz 10/23
    ["dranash"] = { average = 0.93, firstkill = 0.87, fkPlatz = 15, fkVon = 23 },   -- Dránash · Average 50,0 % von Hand · Erst-Kill Platz 15/23 von Hand
    ["exorzist"] = { average = 0.93, avgMedian = 55.5, avgKills = 10, firstkill = 0.92, fkPlatz = 10, fkVon = 23, fkAnteil = 75.3, fkKaempfe = 8, fkMenge = 380155 },   -- Exorzist · Average 55,5 % (10 Kills) · Erst-Kill Platz 10/23 von Hand
    ["garshu"] = { average = 0.92, avgMedian = 45.5, avgKills = 12, firstkill = 0.85, fkPlatz = 18, fkVon = 23, fkAnteil = 76.4, fkKaempfe = 8, fkMenge = 214393 },   -- Garshû · Average 45,5 % (12 Kills) · Erst-Kill Platz 18/23
    ["indydrakes"] = { average = 0.91, avgMedian = 40.5, avgKills = 12, firstkill = 0.84, fkPlatz = 19, fkVon = 23, fkAnteil = 76.3, fkKaempfe = 7, fkMenge = 243466 },   -- Indydrakes · Average 40,5 % (12 Kills) · Erst-Kill Platz 19/23
    ["iowol"] = { average = 0.92, avgMedian = 48.5, avgKills = 4, firstkill = 0.88, fkPlatz = 14, fkVon = 23, fkAnteil = 78.5, fkKaempfe = 3, fkMenge = 327914 },   -- Iòwól · Average 48,5 % (4 Kills) · Erst-Kill Platz 14/23
    ["itchytoes"] = { average = 0.90, avgMedian = 30.0, avgKills = 3, firstkill = 0.84, fkPlatz = 19, fkVon = 23, fkAnteil = 66.3, fkKaempfe = 2, fkMenge = 415231 },   -- Itchytoes · Average 30,0 % (3 Kills) · Erst-Kill Platz 19/23 von Hand
    ["neyzdk"] = { average = 0.93, avgMedian = 51.0, avgKills = 3, firstkill = 0.90, fkPlatz = 12, fkVon = 23, fkAnteil = 81.4, fkKaempfe = 2, fkMenge = 330500 },   -- Neyzdk · Average 51,0 % (3 Kills) · Erst-Kill Platz 12/23
    ["notam"] = { average = 0.93, avgMedian = 51.0, avgKills = 9, firstkill = 0.85, fkPlatz = 17, fkVon = 23, fkAnteil = 76.4, fkKaempfe = 7, fkMenge = 199993 },   -- Notam · Average 51,0 % (9 Kills) · Erst-Kill Platz 17/23
    ["recnav"] = { average = 0.91, avgMedian = 43.0, avgKills = 5, firstkill = 0.97, fkPlatz = 4, fkVon = 23, fkAnteil = 91.1, fkKaempfe = 2, fkMenge = 308127 },   -- Recnav · Average 43,0 % (5 Kills) · Erst-Kill Platz 4/23
    ["saveane"] = { average = 0.92, firstkill = 0.90 },   -- Saveane · Ersatz aus Kader-Median: Average, Erst-Kill
    ["shywen"] = { average = 0.92, avgMedian = 45.0, avgKills = 4, firstkill = 0.95, fkPlatz = 7, fkVon = 23, fkAnteil = 87.7, fkKaempfe = 3, fkMenge = 302523 },   -- Shywen · Average 45,0 % (4 Kills) · Erst-Kill Platz 7/23
    ["sikkz"] = { average = 0.96, avgMedian = 73.0, avgKills = 12, firstkill = 0.95, fkPlatz = 6, fkVon = 23, fkAnteil = 90.0, fkKaempfe = 8, fkMenge = 260470 },   -- Sikkz · Average 73,0 % (12 Kills) · Erst-Kill Platz 6/23
    ["silanhunt"] = { average = 0.94, avgMedian = 60.0, avgKills = 10, firstkill = 0.83, fkPlatz = 20, fkVon = 23, fkAnteil = 76.2, fkKaempfe = 7, fkMenge = 221368 },   -- Silanhunt · Average 60,0 % (10 Kills) · Erst-Kill Platz 20/23
    ["snoow"] = { average = 0.96, firstkill = 0.92, fkPlatz = 10, fkVon = 23 },   -- Snoow · Average 75,0 % von Hand · Erst-Kill Platz 10/23 von Hand
    ["sylnaria"] = { average = 0.86, avgMedian = 8.0, avgKills = 1, firstkill = 0.91, fkPlatz = 11, fkVon = 23, fkAnteil = 81.5, fkKaempfe = 1, fkMenge = 358518 },   -- Sylnaria · Average 8,0 % (1 Kills) · Erst-Kill Platz 11/23
    ["thunderdebbo"] = { average = 0.90, avgMedian = 36.0, avgKills = 12, firstkill = 0.86, fkPlatz = 16, fkVon = 23, fkAnteil = 56.7, fkKaempfe = 8, fkMenge = 263861 },   -- Thunderdebbo · Average 36,0 % (12 Kills) · Erst-Kill Platz 16/23 von Hand
    ["tobii"] = { average = 1.00, avgMedian = 99.0, avgKills = 12, firstkill = 1.00, fkPlatz = 1, fkVon = 23, fkAnteil = 100.0, fkKaempfe = 8, fkMenge = 496792 },   -- Tobii · Average 99,0 % (12 Kills) · Erst-Kill Platz 1/23 von Hand
    ["twosocks"] = { firstkill = 0.98, fkPlatz = 3, fkVon = 23, fkAnteil = 94.0, fkKaempfe = 2, fkMenge = 216162, average = 0.92 },   -- Twosocks · Erst-Kill Platz 3/23 · uebernommen aus Nebenkey: Average
    ["vilarie"] = { average = 0.96, avgMedian = 71.5, avgKills = 6, firstkill = 0.89, fkPlatz = 13, fkVon = 23, fkAnteil = 80.0, fkKaempfe = 4, fkMenge = 277049 },   -- Vilarie · Average 71,5 % (6 Kills) · Erst-Kill Platz 13/23
    ["vileroze"] = { average = 0.90, avgMedian = 34.0, avgKills = 1, firstkill = 0.94, fkPlatz = 8, fkVon = 23, fkAnteil = 87.7, fkKaempfe = 1, fkMenge = 386036 },   -- Vileroze · Average 34,0 % (1 Kills) · Erst-Kill Platz 8/23
    ["ßot"] = { average = 0.92, avgMedian = 49.0, avgKills = 1, firstkill = 0.99, fkPlatz = 2, fkVon = 23, fkAnteil = 99.0, fkKaempfe = 1, fkMenge = 435745 },   -- ßot · Average 49,0 % (1 Kills) · Erst-Kill Platz 2/23
}