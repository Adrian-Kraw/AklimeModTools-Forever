<a id="english"></a>

# Aklime Mod Tools
:gb: [English](#english) · :de: [Deutsch](#deutsch)

Personal WoW addon for World of Warcraft Forever.



---

## Categories

### Dashboard
Overview page with all available slash commands and contact information.

---

### Interface
Visual adjustments to the game client.

- **Interface Backup**: Saves key bindings, account and character macros, action bars, pet bar, click bindings and the Cooldown Manager layout as profiles per class and loads them again after a reset. Your own Edit Mode layouts and the account settings from Gameplay and Accessibility have their own sections. Everything is saved by hand and nothing is overwritten without asking. You find it at the very top of Interface
- **Elite Frame**: Adds the dragon on the player portrait with one of four styles (silver/gold, with or without wings)
- **Raid Frame Centering**: Automatically centers raid frames, adapts to group size
- **Hide Macro Names**: Hides the label below macro buttons in the action bar
- **Damage Meter Collapse Down**: Collapses compatible damage meters downward instead of upward
- **Minimap Button Collector**: Bundles addon buttons at the minimap into a collapsible menu
- **Hide Minimap Elements**: Hides individual minimap elements (clock, coordinates, zone, etc.)
- **Mouse Ring and Trail**: Colored ring and trail effect on the cursor, customizable in color, size and style
- **Gear Check**: Shows socket icons, item level and enchant status on each equipment slot
- **Enable Threat Display**: Switches the numeric threat display on the target frame on and off
- **Hide Tooltip in Combat**: Hides the tooltip during combat
- **Color Customization**: Colorize unit frames, HUD, micro menu, action bars and numerous windows. All skins can be enabled at once and colored with a shared global color

**Move UI Elements**
- **Action Bars**: Closes the gaps of empty slots on action bars 1 to 8. Aligned left, center or right per bar, the bar keeps its Edit Mode position. Requires "Always Show Buttons" to be off
- **Appearing BNet Contacts**: Freely moves the popup that appears when a Battle.net friend comes online. Drag it in the preview, then lock it in place

**Interface Fading**
- **Chill Mode in Resting Areas**: Automatically fades HUD elements in resting areas
- **Open World**: Automatically fades HUD elements in the open world
- **Hide Names with Interface**: Hides the names of all players and NPCs while the interface is hidden with Alt+Z and shows them again afterwards

---

### Quality of Life
Convenience features for everyday gameplay.

**Chat and Social**
- **Copy Chat**: C-button to copy chat history, clickable URLs, item level in chat links
- **Chat Fade**: Older chat messages are automatically faded out
- **Save Chat History**: Saves chat history across sessions
- **Set Chat Size for All Characters**: Applies your chosen chat font size (12 to 27 pt) once to every character that does not have one set yet
- **Extended Ignore List**: Blocks chat messages from ignored players beyond the Blizzard limit
- **Leave Service Channel**: Automatically leaves service channels on login
- **Block Duel Requests**: Automatically declines duel requests
- **Block Group Invites**: Declines all invites with exceptions for guild and friends
- **Auto Accept Group Invites**: Automatically accepts invites from guild members and/or friends
- **Auto Accept Summons**: Automatically accepts summon requests

**General**
- **Auto Repair**: Automatically repairs equipment at vendors (guild bank or gold)
- **Interface Reload**: `/rl` and `/nl` as shortcuts for ReloadUI
- **Easy Confirm and Delete**: Skips text input when deleting and confirming items, unlearning professions and other confirmations
- **Auto Accept Purchase Confirmation**: Confirms purchase dialogs for non-refundable items and token purchases
- **Auto Accept Refund Confirmation**: Confirms the dialog when selling a refundable item back to a vendor
- **Auto Accept Non-Refundable Warning**: Confirms the warning that an item can no longer be refunded when equipping, socketing or mailing it. Off by default, because that warning is the last chance to stop
- **Auto Sell Junk**: Automatically sells grey items when opening a vendor
- **Map Coordinates**: Shows your own coordinates on the world map
- **Hide Learn/Unlearn Messages**: Hides system messages when learning abilities
- **Hide Micro Menu Notifications**: Hides the blue notification badges on the micro menu buttons and the unspent talent points alert
- **Item and Currency Icons in Chat**: Shows icons for item and currency links in chat
- **Item Level in Chat Links**: Shows the item level of players next to the chat name
- **Mailbox Address Book**: Saves recipient names for the mailbox with auto-completion
- **AFK Timer**: Shows a clock in the middle of the screen that counts up how long you have been AFK. Position and size can be changed
- **Enable Map Navigation**: Switches the in-game navigation of the map on and off
- **Vendor Window — 20 Items per Page**: Shows 20 instead of 10 items per vendor page

**Gameplay**
- **Death Sound**: Plays a sound when your character dies
- **Lazy Ready Check**: Automatically confirms ready checks after a configurable delay
- **Reminder on Instance Entry**: Shows a popup when you enter an instance, reminding you of buff food, potions and buffs
- **Skip Cutscene**: Automatically skips in-game cutscenes and cinematics

**Quest**
- **Auto Accept / Turn In Quests**: Accepts quests and rewards automatically, skips gossip dialogs. Dailies and weeklies configurable individually
- **Wowhead URL in Quest Menu**: Adds a Wowhead link in the quest menu
- **Quest Tracker Extensions**: Custom quest tracker with adjustable width and toggle via click

**Health**
- **Drink Reminder**: Regularly reminds you to drink and stretch

**Playtime**
- **Played Time**: Tracks the playtime of all characters on login, accessible via `/akm played`

---

### Collecting
Character and progress overview across all your characters.

- **Character Tracker**: Shows saved instances (raids), currencies and gold for all characters
- **Currencies**: Sorted by expansion with totals per currency across all characters, filter which currencies are shown

---

### PvP
- **Colorize Nameplates**: Colors nameplates in arenas and battlegrounds (green = own team, red = enemies)
- **Block Chat in PvP**: Prevents opening the chat input in arenas and battlegrounds

---

### Graphics
Graphics options of WoW Forever in one place, hidden ones too. All options stay grey until you tick the switch at the top.

- **Graphics Settings**: Indirect lighting, fog, god rays, water, bloom, brightness, contrast, grass, weather, object detail, camera zoom and sharpening. Your own settings are saved at the first login and come back when you turn it off or press Default
- **Presets**: Performance, Balanced, Maximum, Classic Look, Modern Look and Blizzard Default. Presets are locked, Copy to Custom turns one into your own set
- **Classic Details**: Loot sparkles like in the original game and the name of the nearest herb, ore vein or chest above it
- **FPS Display and Benchmark**: Movable FPS display, FPS comparison after every change and a benchmark of 10 seconds per preset
- **Protect Values**: Sets your values again after changes in the game's graphics menu

---

### News
Shows the most important changes of the installed version as cards, marked as new, fixed or changed. After an update a chat message points to it once.

---

## Minimap Button

Clicking the Aklime Mod Tools button at the minimap opens a quick menu around it:
- **Block PvP Chat**: Left-click disables the chat in PvP, right-click only hides the chat windows
- **ToDo List**: A small note list. Enter adds an entry, a click marks it done
- **Character Tracker**: Opens the overview of all characters
- **Played Time**: Opens the played time of all characters
- **Settings**: Opens the settings window

Drag the button to move it along the minimap border.

---

## Commands

| Command | Function |
|---------|----------|
| `/akm` | Open / close settings window |
| `/akm help` | Show all commands in chat |
| `/akm todo` | Open / close to-do list |
| `/akm ignore` | Open / close extended ignore list |
| `/akm played` | Show playtime of all characters |
| `/akm backup` | Show interface backup status and last report |
| `/rl` `/nl` | Reload interface |


---
---

<a id="deutsch"></a>

# Aklime Mod Tools

Persönliches WoW Addon für Worlf of Warcraft Forever.



---

## Kategorien

### Dashboard
Übersichtsseite mit allen verfügbaren Slash-Befehlen und Kontaktinformationen.

---

### Interface
Visuelle Anpassungen am Spielclient.

- **Interface Absicherung**: Sichert Tastenbelegung, Account- und Charaktermakros, Aktionsleisten, Haustierleiste, Klick-Belegungen und das Layout des Cooldown-Managers als Profile pro Klasse und lädt sie nach einem Reset wieder. Eigene Edit-Mode-Layouts und die Account-Einstellungen aus Gameplay und Zugänglichkeit haben eigene Abschnitte. Gesichert wird von Hand und nichts wird ohne Rückfrage überschrieben. Du findest es ganz oben unter Interface
- **Elite Frame**: Fügt den Drachen am Spielerportrait mit einem von vier Stilen (silber/gold, mit oder ohne Flügel)
- **Raid Frame Zentrierung**: Zentriert die Raid-Frames automatisch, passt sich an die Gruppengröße an
- **Makro-Namen ausblenden**: Versteckt die Beschriftung unter Makro-Buttons in der Aktionsleiste
- **Schadensanzeige nach unten klappen**: Klappt kompatible Schadensanzeigen nach unten statt nach oben
- **Minimap Button Sammler**: Bündelt Addon-Buttons an der Minimap in einem aufklappbaren Menü
- **Minimap-Elemente ausblenden**: Blendet einzelne Minimap-Elemente aus (Uhr, Koordinaten, Zone usw.)
- **Mausring und Mausspur**: Farbiger Ring und Trail-Effekt am Mauszeiger, anpassbar in Farbe, Größe und Stil
- **Ausrüstungs-Prüfung**: Zeigt Sockel-Icons, Itemlevel und Verzauberungsstatus an jedem Equipment-Slot
- **Bedrohungsanzeige aktivieren**: Schaltet die Bedrohungsanzeige als Zahl am Zielrahmen ein und aus
- **Tooltip im Kampf ausblenden**: Blendet den Tooltip während des Kampfes aus
- **Farbliche Anpassungen**: Einfärben von Unit Frames, HUD, Micro Menu, Action Bars und zahlreichen Fenstern. Alle Skins lassen sich auf einmal aktivieren und mit einer gemeinsamen Globalfarbe einfärben

**UI Elemente verschieben**
- **Aktionsleisten**: Schließt die Lücken leerer Plätze in den Aktionsleisten 1 bis 8. Pro Leiste links, mittig oder rechts ausgerichtet, die Leiste behält ihre Position aus dem Bearbeitungsmodus. Voraussetzung: "Schaltflächen immer anzeigen" ist aus
- **Erscheinende Bnet Kontakte**: Verschiebt die Meldung frei, die erscheint, wenn ein Battle.net-Freund online kommt. In der Vorschau ziehen, danach einrasten

**Interface Ausblendung**
- **Chillmodus in Ruhezonen**: Blendet HUD-Elemente in Ruhezonen automatisch aus
- **Offene Welt**: Blendet HUD-Elemente in der offenen Welt automatisch aus
- **Namen mit Interface ausblenden**: Blendet die Namen aller Spieler und NPCs aus, solange das Interface mit Alt+Z ausgeblendet ist, und zeigt sie danach wieder an

---

### Quality of Life
Komfort-Features für den Spielalltag.

**Chat und Social**
- **Chat kopieren**: C-Button zum Kopieren des Chatverlaufs, klickbare URLs, Itemlevel in Chat-Links
- **Chat verblassen**: Ältere Chat-Nachrichten werden automatisch ausgeblendet
- **Chatverlauf speichern**: Speichert den Chatverlauf sitzungsübergreifend
- **Chatgröße für alle Chars setzen**: Setzt die gewählte Chat-Schriftgröße (12 bis 27 pt) einmalig bei jedem Charakter, der noch keine eigene hat
- **Erweiterte Ignore-Liste**: Blockiert Chat-Nachrichten ignorierter Spieler über das Blizzard-Limit hinaus
- **Dienste-Channel verlassen**: Verlässt Dienste-Channels automatisch beim Login
- **Duellanfragen blockieren**: Lehnt Duellanfragen automatisch ab
- **Gruppeneinladungen blockieren**: Lehnt alle Einladungen ab, mit Ausnahmen für Gilde und Freunde
- **Gruppeneinladungen automatisch annehmen**: Nimmt Einladungen von Gildenmitgliedern und/oder Freunden automatisch an
- **Beschwörungen automatisch annehmen**: Nimmt Beschwörungsanfragen automatisch an

**Allgemein**
- **Auto Repair**: Repariert Ausrüstung automatisch beim Händler (Gildenbank oder Gold)
- **Interface Neuladen**: `/rl` und `/nl` als Kurzbefehl für ReloadUI
- **Einfaches Bestätigen und Löschen**: Überspringt die Texteingabe beim Löschen und Bestätigen von Items, Verlernen von Berufen und weiteren Bestätigungen
- **Kaufbestätigung automatisch annehmen**: Bestätigt Kaufdialoge bei nicht umtauschbaren Items und Token-Käufen
- **Rückerstattung automatisch annehmen**: Bestätigt den Dialog beim Rückverkauf eines umtauschbaren Items an einen Händler
- **Warnung zum Verfall der Rückerstattung annehmen**: Bestätigt die Warnung, dass ein Gegenstand nicht mehr zurückerstattet werden kann, beim Anlegen, Sockeln und Verschicken per Post. Standardmäßig aus, denn diese Warnung ist die letzte Möglichkeit abzubrechen
- **Graue Items automatisch verkaufen**: Verkauft graue Items automatisch beim Öffnen eines Händlers
- **Karten-Koordinaten**: Zeigt die eigenen Koordinaten auf der Weltkarte an
- **Lernen-/Vergessen-Meldungen ausblenden**: Blendet Systemmeldungen beim Lernen von Fähigkeiten aus
- **Micro-Menü-Benachrichtigungen ausblenden**: Blendet die blauen Hinweis-Symbole an den Micro-Menü-Schaltflächen und den Hinweis auf nicht verteilte Talentpunkte aus
- **Item- und Währungssymbole im Chat**: Zeigt Icons bei Item- und Währungslinks im Chat
- **Itemlevel in Chat-Links**: Zeigt das Itemlevel von Spielern neben dem Chatnamen
- **Adressbuch für Post**: Speichert Empfänger-Namen für das Postfach mit Autovervollständigung
- **AFK-Timer**: Zeigt eine Uhr in der Bildschirmmitte, die hochzählt, wie lange du AFK bist. Position und Größe lassen sich ändern
- **Kartennavigation aktivieren**: Schaltet die Navigation der Karte im Spiel ein und aus
- **Händlerfenster — 20 Gegenstände pro Seite**: Zeigt 20 statt 10 Gegenstände pro Händler-Seite

**Gameplay**
- **Todessound**: Spielt einen Sound beim Tod des eigenen Charakters
- **Lazy Ready Check**: Bestätigt Ready Checks automatisch nach einer einstellbaren Verzögerung
- **Erinnerung beim Instanz-Eintritt**: Zeigt beim Betreten einer Instanz ein Popup, das an Buff-Food, Tränke und Buffs erinnert
- **Cutscene überspringen**: Überspringt Ingame-Cutscenes und Cinematics automatisch

**Quest**
- **Quest automatisch annehmen / abgeben**: Nimmt Quests und Belohnungen automatisch an, überspringt Gossipdialoge. Dailies und Weeklies einzeln konfigurierbar
- **Wowhead-URL im Quest-Menü**: Fügt einen Wowhead-Link im Quest-Menü ein
- **Quest-Tracker Erweiterungen**: Eigener Quest-Tracker mit einstellbarer Breite und Ein-/Ausblenden per Klick

**Gesundheit**
- **Trinkerinnerung**: Erinnert regelmäßig daran zu trinken und sich zu strecken

**Spielzeit**
- **Gespielte Zeit**: Erfasst die Spielzeit aller Chars beim Login, abrufbar per `/akm played`

---

### Collecting
Charakter- und Fortschrittsübersicht über alle eigenen Charaktere.

- **Charakter-Tracker**: Zeigt gespeicherte Instanzen (Raids), Währungen und Gold für alle Charaktere
- **Währungen**: Nach Erweiterung sortiert mit Gesamtsummen pro Währung über alle Charaktere, Filter welche Währungen angezeigt werden

---

### PvP
- **Namensplaketten einfärben**: Färbt Namensplaketten in Arenen und Schlachtfeldern (Grün = eigenes Team, Rot = Gegner)
- **Chat im PvP blockieren**: Verhindert das Öffnen der Chat-Eingabe in Arenen und Schlachtfeldern

---

### Grafik
Grafik-Optionen von WoW Forever an einem Ort, auch versteckte. Alle Optionen bleiben ausgegraut, bis du den Schalter oben anhakst.

- **Grafik-Einstellungen**: Indirekte Beleuchtung, Nebel, Lichtstrahlen, Wasser, Bloom, Helligkeit, Kontrast, Gras, Wetter, Objektdetails, Kameradistanz und Schärfe. Deine eigenen Einstellungen werden beim ersten Login gesichert und kommen beim Ausschalten oder mit Standard zurück
- **Voreinstellungen**: Leistung, Ausgewogen, Maximum, Klassischer Look, Moderner Look und Blizzard-Standard. Voreinstellungen sind gesperrt, mit In Benutzerdefiniert übernehmen wird eine zu deinem eigenen Satz
- **Klassische Details**: Loot-Glitzern wie im Originalspiel und der Name des nächsten Krauts, Erzvorkommens oder der nächsten Truhe über dem Objekt
- **FPS-Anzeige und Benchmark**: Verschiebbare FPS-Anzeige, FPS-Vergleich nach jeder Änderung und ein Benchmark von 10 Sekunden pro Voreinstellung
- **Werte schützen**: Setzt deine Werte nach Änderungen im Grafikmenü des Spiels erneut

---

### Neuigkeiten
Zeigt die wichtigsten Änderungen der installierten Version als Karten, markiert als neu, behoben oder geändert. Nach einem Update weist eine Chatnachricht einmal darauf hin.

---

## Minimap-Button

Ein Klick auf den Aklime Mod Tools Button an der Minimap öffnet ein Schnellmenü rundherum:
- **PvP Chat blockieren**: Linksklick deaktiviert den Chat im PvP, Rechtsklick blendet nur die Chatfenster aus
- **ToDo-Liste**: Kleine Notizliste. Enter fügt einen Eintrag hinzu, ein Klick hakt ihn ab
- **Charakter-Tracker**: Öffnet die Übersicht aller Charaktere
- **Gespielte Zeit**: Öffnet die Spielzeit aller Charaktere
- **Einstellungen**: Öffnet das Einstellungsfenster

Per Drag lässt sich der Button am Minimap-Rand verschieben.

---

## Befehle

| Befehl | Funktion |
|--------|----------|
| `/akm` | Einstellungsfenster öffnen / schließen |
| `/akm help` | Alle Befehle im Chat anzeigen |
| `/akm todo` | ToDo-Liste öffnen / schließen |
| `/akm ignore` | Erweiterte Ignore-Liste öffnen / schließen |
| `/akm played` | Gespielte Zeit aller Chars anzeigen |
| `/akm backup` | Status der Interface Absicherung und letzter Bericht |
| `/rl` `/nl` | Interface neu laden |
