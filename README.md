# WoWUtils Plus

Ein Zusatz-Addon für **World of Warcraft**, das im Abstimmungsfenster von
**RCLootCouncil** fünf eigene Spalten anzeigt: den **gewichteten** Sim-Gewinn,
die **Priorität**, die erhaltenen **Items**, die **Crests** und die **Tier-Set-Teile**.
Es setzt auf den Daten von [WowUtils](https://wowutils.com) auf und lässt das
Original-Addon unangetastet.

## Was es macht

- **Spalte „Gewichtet"** rechts neben der WowUtils-Spalte im Loot-Council-Fenster
- Angezeigt wird der Sim-Gewinn des Kandidaten für **genau das Item, über das gerade
  abgestimmt wird** — mit derselben Auswahl wie das Original: Schwierigkeit des
  gedroppten Items, bevorzugt der 1-Ziel-Patchwerk-Sim
- **Tooltip an der Zelle** zeigt, wie die Zahl zustande kommt — Grundwert oben, darunter
  Schritt für Schritt links der Faktor und rechts der Betrag, der in diesem Schritt
  weggeht, unten das Ergebnis:

  ```
  Grundwert aus WowUtils             +510,00 (+0,26 %)
  x1,00  Rolle: DPS                   +0,00
  x1,00  Wunschliste: Best in Slot    +0,00
  x0,94  Average log: 42,50 %        -30,60
  x0,95  First kill: Platz 8/22      -25,50
  x0,73  Items 2 · seit Reset 2 · Crests 10 + 10   -102,24
  Gewichtet                          +315,00 (+0,16 %)
  ```

  Die Beträge laufen mit und summieren sich genau zum Ergebnis. Zwei Blöcke werden dabei
  **addiert**: die beiden Leistungs-Abzüge (Average log, First kill) und die beiden
  Posten Items und Crests — beide rechnen jeweils auf demselben Stand. Die **Priorität**
  steht nur als Spalte daneben und zählt nicht in die Gewichtung.

- **Gewinn in Prozent hinter dem Wert:** Bei **DPS und Tanks** steht hinter dem gewichteten Wert
  **unser eigener** Prozentsatz — `+342,72 (+0,17 %)`, also der gewichtete Wert im Verhältnis zum
  Gesamtschaden des Spielers (Bezugswert der Sim). Bei **Heilern** ist der Wert selbst schon ein
  Prozentwert — dort steht nichts dahinter, sonst wäre es doppelt. So lassen sich DPS- und
  Heiler-Gewinne vergleichen.
  🔴 **Nicht verwechseln:** die erste Tooltip-Zeile („Grundwert aus WowUtils") trägt den **rohen**
  Prozentsatz — `+510,00 (+0,26 %)`. Genau den zeigt auch WowUtils in seiner eigenen Spalte.
  Oben der rohe Wert, unten unser gerechneter — dazwischen stehen die Faktoren, an denen der
  Unterschied entsteht (510 → 342,72 · 0,26 % → 0,17 %).
  Fehlt der Bezugswert (Sim liefert keinen), bleibt es beim reinen Wert — es wird nichts
  geschätzt. Sortiert wird weiter nach dem **gewichteten Wert**, nicht nach dem Prozentwert
- **Sortierbar:** Klick auf die Spaltenüberschrift sortiert numerisch nach dem
  gewichteten Wert (nicht nach dem angezeigten Text)
- **Vier weitere Spalten:** **„Priorität"** (die Zahl aus der Liste, nur Anzeige), **„Items"**
  (insgesamt · seit Reset), **„Crests"** (Mythic: in der Tasche + frei) und **„Set"**.
  Der Tooltip der Items-Spalte listet die erhaltenen Teile **je Woche** (neueste zuerst, alle
  Wochen) mit dem Boss **und der Schwierigkeit in Kurzform (NHC/HC/M)**; ganz oben steht die
  Kurzfassung (z. B. „10 HC, 9 MYTH"). Die Priorität hat keinen Tooltip. **NHC-Items sind in
  dieser Spalte ganz raus** (Zählung, Liste und Abzug) — nur hier, andere Spalten nicht.
  **Gemeinsame Grundlage:** Die Loot-Historie kommt aus `historie.lua` (Jonas' kompletter Stand,
  mitgeliefert) — damit sehen alle dieselben Zahlen. Dazu kommt lokal, was der eigene
  RCLootCouncil-Client **seit diesem Stand** Neues mitbekommen hat (heutige Vergaben).
  Der Tooltip der Crests-Spalte nennt die Stufen **Hero und Mythic**. RCL protokolliert eine
  Vergabe gelegentlich **doppelt** (gleicher Itemlink, gleicher Tag, andere Eintrags-ID) — ein
  Itemlink pro Tag zählt deshalb nur **einmal**
- **Crests- und Set-Spalte** sind standardmäßig ausgeblendet und lassen sich einschalten
  (Kästchen in den Addon-Einstellungen oder `/wup crests` bzw. `/wup set`). Siehe unten.
- **Spalte „Set":** ein Buchstabe je Tier-Slot in fester Reihenfolge — **H** Kopf,
  **S** Schulter, **C** Brust, **G** Hände, **L** Beine. **Standardmäßig ausgeblendet**,
  einschaltbar über die Addon-Einstellungen. Siehe unten.
- Ohne passenden Sim-Eintrag steht `---` — es wird nie geraten

## Die Gewichtung

Zwei Blöcke werden **addiert**, alles andere multipliziert:

**Rolle × Wunschliste × (1 − (Average-Abzug + First-kill-Abzug)) × (1 − (Items-Abzug + Crests-Abzug))**

- **Leistung:** Average log und First kill log rechnen beide auf demselben Stand —
  dem Wert nach Rolle und Wunschliste — und werden **addiert**.
  *Beispiel:* −10 % Average und −15 % First kill ergeben zusammen **25 %**; beim
  Multiplizieren wären es 23,5 % gewesen. (Das Beispiel dient nur dem Vergleich der beiden
  Rechenarten — welche Abzüge gelten, steht auf der Seite.)
- **Priorität:** wird nur angezeigt (eigene Spalte im Fenster), sie zählt **nicht** in die
  Gewichtung.
- **Items und Crests** bilden zusammen **einen** Faktor: auch hier werden die beiden Abzüge
  addiert. Beide Stellschrauben der Seite bleiben erhalten, im Tooltip steht dafür **eine** Zeile.

Rolle und Wunschliste bleiben multiplikativ.

**Bereiche abschaltbar:** Auf der Webseite lässt sich jeder der drei Bereiche **Wunschliste**,
**Warcraft Logs** und **Items & Crests** mit einem Kästchen („Nicht mitrechnen“) ganz aus der
Rechnung nehmen. Übertragen wird dann kein Schalter, sondern einfach der **neutrale Wert** (Faktor
1,00): die Wunschlisten-Faktoren stehen dann auf 1,00/1,00, der Items-Abzug auf 0 und der
Crests-Mindestfaktor auf 1,00, und für die Leistung kommen **keine Spielerwerte** an. Das Addon
muss die Kästchen deshalb nicht kennen — es sieht nur Zahlen ohne Wirkung, und im Tooltip fehlen
die zugehörigen Zeilen.

🔴 **Hier stehen absichtlich keine Zahlen für die Abzüge.** Wie hoch ein Abzug ist, wird auf der
Prioritäten-Seite eingestellt und dort jederzeit geändert — die README würde sonst veralten
(genau das war bei den früher hier genannten Werten der Fall). Die Tabelle beschreibt deshalb nur,
**wie** gerechnet wird.

| Faktor | Wirkung |
|---|---|
| **Rolle** | je Rolle ein eigener Faktor (DPS, Healer, Tank) |
| **Prioritätsliste** | nur Anzeige als eigene Spalte im Fenster — **kein** Einfluss auf die Gewichtung |
| **Wunschliste** | Best in Slot und „Upgrade" werden unterschiedlich gewichtet; greift nur, wenn jemand das Item als BiS bzw. Upgrade führt |
| **Average log** | 100er Log = kein Abzug, 0er Log = der eingestellte Höchstbetrag, dazwischen linear |
| **First kill log** | Platz 1 = kein Abzug, letzter Platz = der eingestellte Höchstbetrag, dazwischen linear |
| **Items seit Reset** | Abzug je Item, das der Spieler **seit dem letzten Wochen-Reset** erhalten hat, mit Untergrenze. Die Gesamtzahl wird nur angezeigt. Bildet mit den Crests **einen** Faktor, die Abzüge addieren sich. 🔴 Ein Itemlink pro Tag zählt **einmal** — RCL protokolliert dieselbe Vergabe manchmal doppelt |
| **Crests** | Mythic-Crests, Eingang = „in der Tasche + bis zur Obergrenze frei": je mehr noch offen ist, desto weniger Abzug — ab einer Schwelle gar keiner. Bildet mit den Items **einen** Faktor |

Die Leistungswerte (Average log, First kill log) kommen aus **Warcraft Logs** und werden
je Charakter berechnet — gefiltert auf **Kills der eigenen Gilde**, **nur auf mythische
Kills** und **ohne Tanks**. Normal- und heroische Kills sind andere Bedingungen (kürzere
Kämpfe, weniger Mechaniken, andere Ausrüstung) und wären kein sauberer Maßstab.

- **Average log:** Median der Parse-Prozente über die **letzten 10 mythischen Kills**
  (einstellbar). Einzelne Bosse lassen sich von der Wertung ausnehmen.
- **First kill log:** die mythischen **Erst-Kills** je Boss. Der Wert wird auf 100 %
  Aktivzeit hochgerechnet (Faktor F = 100/Aktivzeit), danach sinkt er um 5,5 % je
  Hochrechen-Schritt (F − 1) — höchstens bis auf den rohen Wert. Grund: die ersten 40 s
  laufen gemessen rund 1,7× heiß (Bloodlust, Trinkets, Trank, große Cooldowns); wer früh
  stirbt, würde sonst zu großzügig hochgerechnet. Verglichen wird mit dem besten Wert
  **derselben Rolle** im selben Kampf — **Heiler werden an der Heilung gemessen, nicht am
  Schaden**. Daraus ergibt sich die Rangfolge.
- **Fehlt ein Wert** — typisch bei neuen Mitgliedern, die noch keine Logs mit der Gilde haben —
  zählt für diesen Teil der **Kader-Median**: also „durchschnittlich", nicht „einwandfrei". Wer
  noch gar keine Werte hat, wird genauso gerechnet. Vorher zählte ein fehlender Wert als „kein
  Abzug", wodurch Neue über dem halben Kader standen. **Tanks sind ausgenommen** — bei ihnen
  bleibt ein fehlender Teil ohne Abzug.
- **Von Hand nachtragen:** Fehlen die Logs **komplett**, lassen sich die Spalten **Average log** und
  **First kill log** auf der Prioritäten-Seite direkt ausfüllen — Average als Prozentzahl wie im Log
  (100 % = kein Abzug), First kill als Platz in der Rangfolge. Ein eingetragener Wert
  **übersteuert** die Auswertung und den Kader-Median.

Die Zahlen je Charakter stehen in `gewichte.lua` und werden mit jeder Version
mitgeliefert. Sie werden außerhalb des Spiels gepflegt und berechnet.

## Spalten ein- und ausblenden

Zwei der vier eigenen Spalten sind **standardmäßig ausgeblendet** und lassen sich einschalten —
beim Start **und** im Betrieb, ohne Neuladen. Beides wird gespeichert und gilt auch nach dem
nächsten Login:

- **Set-Spalte** — Optionen → Addons → RCLootCouncil → **WoWUtils Plus** →
  Kästchen **„Set-Spalte anzeigen"**, oder `/wup set`
- **Crests-Spalte** — Kästchen **„Crests-Spalte anzeigen"**, oder `/wup crests`

Die Spalten „Gewichtet", „Priorität" und „Items" bleiben immer sichtbar.

## Die Set-Spalte

Sie beantwortet eine Frage: **wer hat welches Tier-Set-Teil schon?** Damit lässt sich ein
gedroppter Token fair verteilen, statt ihn jemandem zu geben, der das Teil längst trägt.

```
H S C G L  4/5
```

Feste Reihenfolge: **H** Kopf · **S** Schulter · **C** Brust · **G** Hände · **L** Beine.
Die Zahl dahinter zählt, wie viele der fünf Slots bekannt sind.

| Farbe | Bedeutung |
|---|---|
| **grün** | hat das Teil — angezogen oder aus einem Token bzw. der Truhe |
| **gelb** | liegt in seiner Truhe, noch nicht abgeholt |
| **grau** | nichts bekannt |
| **rot** | der Slot, um den es gerade geht, ist bei ihm schon belegt |

Der Tooltip listet alle fünf Slots einzeln auf und nennt das Ziel — also den Slot, zu dem
das Item im Fenster gehört. Rot erscheint nur, wenn das Teil **wirklich** sein ist: ein
Stück, das noch ungenutzt in der Truhe liegt, ist ein Hinweis, kein Ausschluss.

**Woher die Angaben kommen:**

- **Angezogen** — direkt aus dem Spiel gelesen. Erkannt wird ein Tier-Teil an seinen
  **Set-Boni**: hat ein Teil Set-Boni, aber nicht für alle Klassen, ist es ein Tier-Teil.
  Das Spiel rückt fremde Ausrüstung nur heraus, wenn man die Person **untersucht** — das
  erledigt das Addon im Hintergrund selbst, eine Person nach der anderen. Bei anderen
  füllt sich die Spalte deshalb mit ein bis zwei Sekunden Verzögerung.
- **Token** — RCLootCouncil führt eine eigene Tabelle, welcher Token zu welchem Slot
  gehört. Sie wird nur gelesen, nicht gepflegt.
- **Truhe** — aus den Truhendaten der Gilde. WowUtils hält immer nur die laufende Woche,
  deshalb schreibt das Addon abgeholte Teile in die eigenen Speicherdaten mit; sie
  überleben so den Mittwochs-Reset.

**Was es nicht kann:** fremde Ausrüstung gibt das Spiel nur heraus, wenn die Person in
derselben Gruppe **und in Reichweite** ist (rund 28 Meter) und das Untersuchen gelingt.
Wer zu weit weg steht oder wenn der Server die Anfrage drosselt, bleibt dort leer — es
wird nichts geraten. Sichtbar ist immer nur die **eigene** Rüstungsart, denn Tier-Teile
sind klassen- bzw. rüstungsgebunden.

## Voraussetzungen

- `wowutils` und `wowutils_data` (die Daten liefert die WowUtils-Bridge)
- `RCLootCouncil`

Es wird **nichts** am Original-Addon geändert: alle Daten kommen über dessen
öffentliche Schnittstelle `WowUtilsAPI`.

## Installation

1. ZIP aus den [Releases](../../releases) herunterladen
2. Den Ordner `wowutilsplus` nach
   `World of Warcraft/_retail_/Interface/AddOns/` legen
3. Das Spiel neu starten

Wer [WowUp](https://wowup.io) nutzt, kann das Repository dort als Quelle eintragen und
bekommt Updates automatisch.

## Befehle

| Befehl | Wirkung |
|---|---|
| `/wup` | Datenlage — wie viele Charaktere haben Sim-Daten |
| `/wup gewichte` | aktive Gewichtungen und Stand der Prioritätsliste |
| `/wup test` | eigene Wunschliste: roher Gewinn → gewichteter Gewinn + Begründung |
| `/wup rcl` | Diagnose zum Item, das gerade im Abstimmungsfenster steht |

## Aufbau

| Datei | Inhalt |
|---|---|
| `core.lua` | Gewichtungen, Rollen-Erkennung, Befehle |
| `rclc.lua` | die Spalten im RCLootCouncil-Fenster (offizielle Spalten-API) |
| `prioliste.lua` | Prioritätsliste je Charakter (1–10, nur Anzeige) |
| `gewichte.lua` | Rollen-, Wunschlisten- und Leistungsfaktoren |
| `loot.lua` | Rechenkurven für „Items seit Reset" und „Crests" |
| `daten.lua` | Datenquellen: Loot-Historie (mitgeliefert + lokal) und WowUtils-Währungen |
| `historie.lua` | Loot-Historie als fester Stand (erzeugt mit `tools/historie_erzeugen.lua`, nicht von Hand) |
| `wowutilsplus.toc` | Addon-Manifest |

Die Prioritätsliste ordnet jedem Charakter eine Zahl von 1 bis 10 zu; sie wird im Fenster
angezeigt und zählt **nicht** in die Gewichtung. Die Zuordnung ist
unabhängig von Groß-/Kleinschreibung und Schreibweise (Akzente werden ignoriert), damit
Namen aus einer externen Liste zu den Charakteren im Spiel passen. Sie gilt für den Main
**und** die Nebencharaktere einer Person.

Dasselbe gilt für die Leistungswerte: Sie wirken über den Charakternamen, also auch dann,
wenn jemand auf einem Nebencharakter im Raid steht.

## Danksagung

Baut auf den Daten von [WowUtils](https://wowutils.com) und dem Addon
**RCLootCouncil** auf.
