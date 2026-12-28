-- Prüfstand für die Priorität → Faktor (core.lua: ns.PrioFaktor).
-- Aufruf:  cd ~/dev/wowutilsplus && lua5.1 tools/prio_pruefstand.lua
-- Kein Spiel nötig: core.lua wird mit einer Attrappen-Umgebung geladen.
--
-- 🔴 Jonas, 15.10.2026: Prioritäten gehen auf der Seite bis **10**. Die Plätze 1–9 bleiben in
-- 10-%-Schritten (1 = kein Abzug … 9 = −80 %), damit sich an bestehenden Werten nichts ändert.
-- **Platz 10 bekommt den vollen Abzug (−100 %, Faktor 0.00)** — alles darüber zählt wie 10.
--
-- 🔴 Die Tabelle auf der Website (`seite/app.js`, `FAKTOR`) muss dieselben Prozente zeigen —
-- deren Prüfung steht in `~/prioliste/seite/zellen_probe.js`.

local fehler = 0
local function pruefe(name, soll, ist)
    if soll == ist then
        print(string.format("  OK    %s", name))
    else
        fehler = fehler + 1
        print(string.format("  FEHL  %s\n          erwartet: %s\n          war:      %s",
                            name, tostring(soll), tostring(ist)))
    end
end

SlashCmdList = {}
CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function() end }
end
local ns = {}
local chunk = assert(loadfile("core.lua"))
chunk("WowUtilsPlus", ns)

-- 🔴 Jonas, 28.12.2026: Die Prioritaet zaehlt NICHT mehr in die Gewichtung. Sie wird nur
-- noch angezeigt (Spalte „Prioritaet" im Loot-Fenster). ns.PrioFaktor liefert fuer jeden
-- Platz 1.00 — auch fuer die 10.
local erwartet = {1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00}
for i, soll in ipairs(erwartet) do
    pruefe(string.format("Platz %2d -> Faktor %.2f  (ohne Wirkung)", i, soll),
           string.format("%.2f", soll), string.format("%.2f", ns.PrioFaktor(i)))
end
pruefe("ohne Priorität -> 1.00        ", "1.00", string.format("%.2f", ns.PrioFaktor(nil)))
pruefe("Platz 11 (über 10) -> 1.00    ", "1.00", string.format("%.2f", ns.PrioFaktor(11)))
pruefe("Platz 0 -> 1.00               ", "1.00", string.format("%.2f", ns.PrioFaktor(0)))

print()
if fehler == 0 then
    print("Prio-Pruefstand: alle Pruefungen bestanden.")
else
    print(string.format("Prio-Pruefstand: %d Fehler.", fehler))
end
os.exit(fehler == 0 and 0 or 1)
