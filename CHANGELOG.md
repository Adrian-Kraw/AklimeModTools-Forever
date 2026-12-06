## 1.1.0

The interface can now be backed up and loaded again: key bindings, macros, action bars, click bindings, the Cooldown Manager, Edit Mode layouts and the account settings of Gameplay and Accessibility. The damage meter keeps sizes and positions from the Edit Mode when it collapses down. / Das Interface lässt sich jetzt sichern und wieder laden: Tastenbelegung, Makros, Aktionsleisten, Klick-Belegungen, Cooldown-Manager, Edit-Mode-Layouts und die Account-Einstellungen aus Gameplay und Zugänglichkeit. Die Schadensanzeige behält Größe und Position aus dem Bearbeitungsmodus, wenn sie nach unten klappt.

**EN**

Interface

* New: Interface Backup. You can back up your key bindings, account macros and character macros, action bars and pet bar, click bindings, the layout of the Cooldown Manager, your own Edit Mode layouts and the account settings from the game menus Gameplay and Accessibility, and load them again later, for example when a patch resets your settings. You find it under Interface, at the very top.
* Fixed: Damage Meter: Collapse Down. The addon no longer saves the size and position of the damage meter window. It reads them from the window every time, so a size or position you set in the Edit Mode is kept when you collapse and expand the damage meter.

**DE**

Interface

* Neu: Interface Absicherung. Du kannst deine Tastenbelegung, Account-Makros und Charaktermakros, Aktionsleisten und Haustierleiste, Klick-Belegungen, das Layout des Cooldown-Managers, deine eigenen Edit-Mode-Layouts und die Account-Einstellungen aus den Spielmenüs Gameplay und Zugänglichkeit sichern und später wieder laden, zum Beispiel wenn ein Patch deine Einstellungen zurücksetzt. Du findest es unter Interface, ganz oben.
* Behoben: Schadensanzeige: nach unten klappen. Das Addon speichert Größe und Position des Fensters der Schadensanzeige nicht mehr. Es liest sie jedes Mal aus dem Fenster, deshalb bleibt eine Größe oder Position aus dem Bearbeitungsmodus beim Zu- und Aufklappen erhalten.

## 1.0.4

Hide Names with Interface now also hides the interaction icon with its name and more name displays, Interface Fading can show an element while the mouse is over it, and all chat tabs fade. The menu of the Aklime Mod Tools button opens in the middle of the screen when the button sits in a minimap button collector. / Namen mit Interface ausblenden blendet jetzt auch das Interaktionssymbol mit seinem Namen und weitere Namensanzeigen aus, die Interface Ausblendung kann ein Element einblenden, solange die Maus darüber ist, und alle Chat-Tabs blenden aus. Das Menü des Aklime Mod Tools-Buttons öffnet sich in der Mitte des Bildschirms, wenn der Button in einem Minimap-Button-Sammler sitzt.

**EN**

Address Book

* New: Subject. The first item or the first amount of money you add to a mail is written into an empty subject. An item gives its name, money gives the amount, for example 1 Silver 76 Copper. A subject you typed yourself stays as it is. If you take the item or the money out again, the text goes with it.

Character Tracker

* Fixed: Characters could appear twice in the Character Tracker, once with the realm and once with an empty realm name. The new entry had no checkmark, so the overview did not show the character. If the game sends no realm, the tracker now takes it from the stored characters. At login it merges existing duplicates into the entry with the realm. Checkmarks, currencies and instance lockouts are kept.
* New: Reputation. A new section below the professions lists every faction with the standing of each character, grouped like the reputation window of the game. Point at a standing to see the value and the standing of all characters. A character shows its reputation after its next login.
* Changed: The instance counter now counts against the new limit of 5 instances per hour. Before, it counted against 10. The number turns yellow at 3 and red at 4.
* Changed: The characters in the Character Tracker are grouped now. Alliance characters come first, then Horde characters. Inside each group the names stay A to Z.

Interface

* Fixed: Hide Names with Interface left some names visible: the interaction icon with its name above NPCs, the nameplates of friendly players and NPCs, titles, guild lines and your own last name. They are hidden now too.
* New: If the game refuses a setting or something switches it on again while the interface is hidden, a line in the chat says which one when the interface returns.
* New: Show on Mouse Hover. A new option at the top of every mode in Interface Fading. If it is on and you point the mouse at a faded element, for example the action bars, the quest tracker, the buffs or the chat, that element is shown. The rest stays faded. You find it under Interface, Interface Fading.
* New: Battle.net whispers show the chat for a moment, like normal whispers.
* Changed: The chat stays visible as long as the chat input is open, even if you do not type anything.
* Changed: The time under Chat Visible For now also counts after you close the chat input and after the mouse left the chat. The chat stays visible for that time.
* Changed: The times under Fade Out After and Chat Visible For can now be set up to 180 seconds, in steps of 5 seconds. Before, the limit was 60 seconds.
* Fixed: The chat could fade out before the time under Chat Visible For was over, for example when the mouse moved over another element. The chat now stays visible for the full time.
* Fixed: Chat tabs that were not shown while the interface faded, for example the tab of a Battle.net conversation or any other whisper tab, stayed visible. All chat tabs fade now.
* Fixed: The name of a chat tab that you drag out of the chat window stayed visible while the interface faded. It fades out now as well.
* Fixed: The minimap moved to the right when you pressed the key that hides the whole interface (Alt+Z by default) while the interface was faded. Interface Fading now leaves everything alone while the interface is hidden.
* Fixed: The objective tracker on the right stayed bright after you hid the whole interface with that key and showed it again while Interface Fading was active. It now stays faded.
* Fixed: With Interface Fading, parts of the minimap that the game showed again while the minimap was faded, for example the map of a tunnel, stayed hidden when the minimap came back. The inner circle stayed empty. They are shown again now.
* Fixed: With Interface Fading, the map in a cave or a building stayed empty or black for a few seconds after you went in, or until you changed the zoom. This also happened when you went in again soon after coming out. The map is drawn at once now. The minimap lights up for a moment when you go between outside and inside.
* Changed: The minimap now fades out and in like the other elements. The arrow of your character goes when the fade is done. Before, the part of the interface that holds the minimap was hidden at once, and the game then did not draw the map of the next cave.

Minimap

* Changed: If the Aklime Mod Tools button sits in a minimap button collector, its menu now opens as a row in the middle of the screen, a little larger, from left to right. You pick what you need. This works with our own collector and with the collectors of other addons and needs no setting. A click anywhere outside of the row closes it. Before, the menu hung below the button, where a bar could cover it, or stayed on the curved arc around the minimap.
* Fixed: In the collector of another addon the button can no longer be dragged out of the bar.

Quality of Life

* New: Reminder on Instance Entry. When you enter an instance, a popup reminds you of buff food, potions and buffs and asks if everything fits. It does not appear on login or UI reload. You find it under Quality of Life, Group Activities.
* Fixed: Played Time listed some characters twice, once with the realm and once with an empty realm name, and counted their time twice. If the game sends no realm, the realm of the stored characters is used. At login, existing duplicates are merged and the more recent value is kept.
* Fixed: Chat History saved the chat of some characters under a second entry without realm, so the old chat was not restored. If the game sends no realm, the realm of the stored characters is used. At login, the old and the new chat are merged. The old messages come first.
* Fixed: Chat Font Size could set the size a second time for a character that already had it, and so override a size set by hand. This happened when the game sent no realm. It is fixed.
* Fixed: Enable Map Navigation lost its checkmark with every reload. The setting is kept now and set again on every login. It is on by default.

Texts

* Fixed: The message that a player is already on the extended ignore list was always German. It follows the game language now.
* Fixed: Two names in the German client were still English, Social and Modifier. They are translated now.

**DE**

Adressbuch

* Neu: Betreff. Das erste Item oder der erste Geldbetrag, den du in eine Post legst, wird in einen leeren Betreff geschrieben. Ein Item ergibt seinen Namen, Geld ergibt den Betrag, zum Beispiel 1 Silber 76 Kupfer. Ein Betreff, den du selbst getippt hast, bleibt unverändert. Nimmst du das Item oder das Geld wieder heraus, verschwindet der Text mit.

Charakter-Tracker

* Behoben: Charaktere konnten im Charakter-Tracker doppelt erscheinen, einmal mit Realm und einmal mit leerem Realm-Namen. Der neue Eintrag hatte keinen Haken, deshalb zeigte die Übersicht den Charakter nicht an. Sendet das Spiel keinen Realm, nimmt der Tracker ihn jetzt aus den gespeicherten Charakteren. Beim Einloggen führt er vorhandene Doppelte in den Eintrag mit Realm zusammen. Haken, Währungen und Instanz-Sperren bleiben erhalten.
* Neu: Ruf. Ein neuer Abschnitt unter den Berufen listet jede Fraktion mit dem Rufstand jedes Charakters, gruppiert wie im Ruffenster des Spiels. Zeige auf einen Stand, um den Wert und die Stände aller Charaktere zu sehen. Ein Charakter zeigt seinen Ruf nach seinem nächsten Login.
* Geändert: Der Instanzzähler zählt jetzt gegen das neue Limit von 5 Instanzen pro Stunde. Vorher zählte er gegen 10. Die Zahl wird bei 3 gelb und bei 4 rot.
* Geändert: Die Charaktere im Charakter-Tracker sind jetzt gruppiert. Zuerst kommen die Allianz-Charaktere, dann die Horde-Charaktere. Innerhalb jeder Gruppe bleiben die Namen von A bis Z.

Interface

* Behoben: Namen mit Interface ausblenden ließ einiges sichtbar: das Interaktionssymbol mit seinem Namen über NPCs, die Namensplaketten freundlicher Spieler und NPCs, Titel, Gildenzeilen und deinen eigenen Nachnamen. Das wird jetzt auch ausgeblendet.
* Neu: Lehnt das Spiel eine Einstellung ab oder schaltet etwas sie wieder ein, während das Interface ausgeblendet ist, steht beim Einblenden eine Zeile im Chat, welche es war.
* Neu: Beim Hovern einblenden. Eine neue Option ganz oben in jedem Modus der Interface Ausblendung. Ist sie an und du fährst mit der Maus über ein ausgeblendetes Element, zum Beispiel die Aktionsleisten, die Questverfolgung, die Buffs oder den Chat, wird dieses Element eingeblendet. Der Rest bleibt ausgeblendet. Du findest sie unter Interface, Interface Ausblendung.
* Neu: Battle.net-Flüstern blenden den Chat kurz ein, wie normales Flüstern.
* Geändert: Der Chat bleibt sichtbar, solange die Chat-Eingabe offen ist, auch wenn du nichts tippst.
* Geändert: Die Zeit unter Chat eingeblendet für gilt jetzt auch, nachdem du die Chat-Eingabe geschlossen hast und nachdem die Maus den Chat verlassen hat. Der Chat bleibt für diese Zeit sichtbar.
* Geändert: Die Zeiten unter Ausblenden nach und Chat eingeblendet für lassen sich jetzt bis auf 180 Sekunden in Schritten von 5 Sekunden einstellen. Vorher lag die Grenze bei 60 Sekunden.
* Behoben: Der Chat konnte ausblenden, bevor die Zeit unter Chat eingeblendet für abgelaufen war, zum Beispiel wenn die Maus über ein anderes Element fuhr. Der Chat bleibt jetzt für die volle Zeit sichtbar.
* Behoben: Chat-Tabs, die beim Ausblenden des Interface nicht angezeigt wurden, zum Beispiel der Tab einer Battle.net-Unterhaltung oder ein anderer Flüster-Tab, blieben sichtbar. Alle Chat-Tabs blenden jetzt aus.
* Behoben: Der Name eines Chat-Tabs, den du aus dem Chatfenster herausgezogen hast, blieb sichtbar, während das Interface ausgeblendet war. Er blendet jetzt auch aus.
* Behoben: Die Minimap rutschte nach rechts, wenn du die Taste zum Ausblenden der gesamten Benutzeroberfläche (standardmäßig Alt+Z) gedrückt hast, während das Interface ausgeblendet war. Die Interface Ausblendung lässt jetzt alles in Ruhe, solange die Benutzeroberfläche versteckt ist.
* Behoben: Die Questverfolgung rechts blieb hell, nachdem du die gesamte Benutzeroberfläche mit dieser Taste versteckt und wieder gezeigt hast, während die Interface Ausblendung aktiv war. Sie bleibt jetzt ausgeblendet.
* Behoben: Bei der Interface Ausblendung blieben Teile der Minimap, die das Spiel während des Ausblendens neu anzeigte, zum Beispiel die Karte eines Tunnels, versteckt, wenn die Minimap zurückkam. Der innere Kreis blieb leer. Sie werden jetzt wieder angezeigt.
* Behoben: Bei der Interface Ausblendung blieb die Karte in einer Höhle oder einem Gebäude nach dem Betreten ein paar Sekunden leer oder schwarz, oder bis du den Zoom geändert hast. Das passierte auch, wenn du kurz nach dem Verlassen wieder reingingst. Die Karte wird jetzt sofort gezeichnet. Beim Wechsel zwischen draußen und drinnen leuchtet die Minimap kurz auf.
* Geändert: Die Minimap blendet jetzt wie die anderen Elemente aus und ein. Der Pfeil deiner Spielfigur verschwindet, wenn das Ausblenden fertig ist. Vorher wurde der Teil der Oberfläche mit der Minimap sofort versteckt, und das Spiel zeichnete danach die Karte der nächsten Höhle nicht.

Minimap

* Geändert: Sitzt der Aklime Mod Tools-Button in einem Minimap-Button-Sammler, öffnet sich sein Menü jetzt als Reihe in der Mitte des Bildschirms, etwas größer, von links nach rechts. Du suchst dir aus, was du brauchst. Das funktioniert mit unserem eigenen Sammler und mit den Sammlern anderer Addons und braucht keine Einstellung. Ein Klick irgendwo außerhalb der Reihe schließt sie. Vorher hing das Menü unter dem Button, wo es von einer Leiste verdeckt werden konnte, oder blieb auf dem Bogen um die Minimap.
* Behoben: Im Sammler eines anderen Addons lässt sich der Button nicht mehr aus der Leiste ziehen.

Quality of Life

* Neu: Erinnerung beim Instanz-Eintritt. Betrittst du eine Instanz, erinnert dich ein Popup an Buff-Food, Tränke und Buffs und fragt, ob alles passt. Es erscheint nicht beim Login oder Interface-Neuladen. Du findest sie unter Quality of Life, Gruppenaktivitäten.
* Behoben: Die Spielzeit führte manche Charaktere doppelt auf, einmal mit Realm und einmal mit leerem Realm-Namen, und zählte ihre Zeit doppelt. Sendet das Spiel keinen Realm, wird der Realm der gespeicherten Charaktere genutzt. Beim Einloggen werden vorhandene Doppelte zusammengeführt und der neuere Wert bleibt.
* Behoben: Der Chat-Verlauf speicherte den Chat mancher Charaktere unter einem zweiten Eintrag ohne Realm, deshalb wurde der alte Chat nicht wiederhergestellt. Sendet das Spiel keinen Realm, wird der Realm der gespeicherten Charaktere genutzt. Beim Einloggen werden der alte und der neue Chat zusammengeführt. Die alten Nachrichten stehen vorne.
* Behoben: Die Chat-Schriftgröße konnte die Größe ein zweites Mal für einen Charakter setzen, der sie schon hatte, und so eine von Hand gesetzte Größe überschreiben. Das passierte, wenn das Spiel keinen Realm sendete. Das ist behoben.
* Behoben: Kartennavigation aktivieren verlor mit jedem Reload den Haken. Die Einstellung bleibt jetzt erhalten und wird bei jedem Login neu gesetzt. Sie ist standardmäßig an.

Texte

* Behoben: Die Meldung, dass ein Spieler schon auf der erweiterten Ignore-Liste steht, war immer deutsch. Sie folgt jetzt der Spielsprache.
* Behoben: Zwei Namen im deutschen Client waren noch englisch, Social und Modifier. Sie sind jetzt übersetzt.

## 1.0.3

The height of the Character Tracker window can now be set, names can be hidden together with the interface, the threat display and the map navigation can be switched on, and graphics settings can be changed. / Die Höhe des Charakter-Trackers lässt sich jetzt einstellen, Namen lassen sich zusammen mit dem Interface ausblenden, die Bedrohungsanzeige und die Kartennavigation lassen sich einschalten, und Grafik-Einstellungen lassen sich ändern.

**EN**

Character Tracker

* New: A lock to the left of the Characters button unlocks the window. Then the corner at the bottom right can be dragged to set the height of the window. The height is saved.
* New: Free space below the table is filled with striped rows.
* Changed: A new character is added to the Character Tracker right at login. Before, it only appeared after a short delay, so a quick logout could skip it.

Interface

* New: Hide Names with Interface. If you hide the interface with Alt+Z, the names of all players and NPCs and the nameplates are hidden too. When the interface returns, everything is shown as before. You find it under Interface, Interface Fading.
* New: Enable Threat Display. Switches the numeric threat display on the target frame on and off, like the console command threatShowNumeric. You find it under Interface, Character and Portrait.

Minimap

* Changed: If the Aklime Mod Tools button sits in the Minimap Button Collector, its menu now opens as a column below the button in the opened bar. Before, it appeared at the old position at the minimap.
* Fixed: The menu of the Aklime Mod Tools button opens next to the button on the minimap again. Before, it could appear at another place after the button was dragged while it sat in the collector bar. In the bar the button can no longer be dragged.

Quality of Life

* New: Enable Map Navigation. Switches the in-game navigation of the map on and off, like the console command showInGameNavigation. You find it under Quality of Life, Miscellaneous.

Graphics

* New: Graphics Settings. A new category Graphics sets many graphics options of WoW Forever, hidden ones too, like indirect lighting, fog, grass, weather, object detail, camera zoom and sharpening. The options stay grey until you tick the switch at the top. Your own graphics settings are saved at the first login. Turning the feature off brings them back, and the button Default loads them into all options.
* New: Presets Performance, Balanced, Maximum, Classic Look, Modern Look and Blizzard Default. Presets are locked. The button Copy to Custom turns the selected preset into your own set, which has its own saved values and is never changed by a preset.
* New: A movable FPS display, an FPS comparison after every change and a benchmark of 10 seconds per preset.
* New: Loot Sparkles like in the original game, Show Nearest Object and Protect Values, which sets your values again after changes in the game's graphics menu.
* New: A short description under every option explains what it does and why it is there.

**DE**

Charakter-Tracker

* Neu: Ein Schloss links vom Charaktere-Knopf entsperrt das Fenster. Dann lässt sich die Ecke unten rechts ziehen, um die Höhe des Fensters einzustellen. Die Höhe wird gespeichert.
* Neu: Freier Platz unter der Tabelle wird mit Streifenzeilen gefüllt.
* Geändert: Ein neuer Charakter kommt direkt beim Einloggen in den Charakter-Tracker. Vorher erschien er erst nach einer kurzen Verzögerung, ein schnelles Ausloggen konnte ihn also überspringen.

Interface

* Neu: Namen mit Interface ausblenden. Blendest du das Interface mit Alt+Z aus, verschwinden auch die Namen aller Spieler und NPCs sowie die Namensplaketten. Kommt das Interface zurück, wird alles wieder angezeigt wie vorher. Du findest es unter Interface, Interface Ausblendung.
* Neu: Bedrohungsanzeige aktivieren. Schaltet die Bedrohungsanzeige als Zahl am Zielrahmen ein und aus, wie der Konsolenbefehl threatShowNumeric. Du findest sie unter Interface, Charakter und Portrait.

Minimap

* Geändert: Sitzt der Aklime Mod Tools-Button im Minimap Button Sammler, öffnet sich sein Menü jetzt als Spalte unter dem Button in der aufgeklappten Leiste. Vorher erschien es an der alten Stelle an der Minimap.
* Behoben: Das Menü des Aklime Mod Tools-Buttons öffnet sich wieder neben dem Button an der Minimap. Vorher konnte es an einer anderen Stelle erscheinen, wenn der Button in der Sammler-Leiste gezogen wurde. In der Leiste lässt sich der Button nicht mehr ziehen.

Quality of Life

* Neu: Kartennavigation aktivieren. Schaltet die Navigation der Karte im Spiel ein und aus, wie der Konsolenbefehl showInGameNavigation. Du findest sie unter Quality of Life, Sonstiges.

Grafik

* Neu: Grafik-Einstellungen. Eine neue Kategorie Grafik stellt viele Grafik-Optionen von WoW Forever ein, auch versteckte, zum Beispiel indirekte Beleuchtung, Nebel, Gras, Wetter, Objektdetails, Kameradistanz und Schärfe. Die Optionen bleiben ausgegraut, bis du den Schalter oben anhakst. Deine eigenen Grafik-Einstellungen werden beim ersten Login gesichert. Ausschalten bringt sie zurück, und der Knopf Standard lädt sie in alle Optionen.
* Neu: Voreinstellungen Leistung, Ausgewogen, Maximum, Klassischer Look, Moderner Look und Blizzard-Standard. Voreinstellungen sind gesperrt. Der Knopf In Benutzerdefiniert übernehmen macht die gewählte zu deinem eigenen Satz, der eigene gespeicherte Werte hat und nie von einer Voreinstellung verändert wird.
* Neu: Eine verschiebbare FPS-Anzeige, ein FPS-Vergleich nach jeder Änderung und ein Benchmark von 10 Sekunden pro Voreinstellung.
* Neu: Loot-Glitzern wie im Originalspiel, Nächstes Objekt anzeigen und Werte schützen, das deine Werte nach Änderungen im Grafikmenü des Spiels erneut setzt.
* Neu: Eine kurze Beschreibung unter jeder Option erklärt, was sie tut und wozu sie da ist.

## 1.0.2

The Address Book now works with first and last names and shows the faction. The Character Tracker tooltip shows the last name. / Das Adressbuch arbeitet jetzt mit Vor- und Nachnamen und zeigt die Fraktion. Der Tooltip im Charakter-Tracker zeigt den Nachnamen.

**EN**

Address Book

* Changed: The Address Book now uses first name and last name instead of name and realm, because Forever has only one realm. Both are shown in their own columns, each in the class color.
* Changed: A click on a contact writes the full name with a space into the recipient field.
* New: A third column shows the faction logo (Horde or Alliance).
* Changed: Old contacts are removed once. Every character is added again on its next login.

Character Tracker

* New: The tooltip of a character shows the last name too.
* Fixed: The tooltip showed "St." for the level. It is now written out as "Level".

**DE**

Adressbuch

* Geändert: Das Adressbuch nutzt jetzt Vorname und Nachname statt Name und Realm, weil es in Forever nur einen Realm gibt. Beide stehen in eigenen Spalten, jeweils in Klassenfarbe.
* Geändert: Ein Klick auf einen Kontakt schreibt den vollen Namen mit Leerzeichen ins Empfängerfeld.
* Neu: Eine dritte Spalte zeigt das Fraktionslogo (Horde oder Allianz).
* Geändert: Alte Kontakte werden einmalig entfernt. Jeder Charakter wird bei seinem nächsten Login neu hinzugefügt.

Charakter-Tracker

* Neu: Der Tooltip eines Charakters zeigt jetzt auch den Nachnamen.
* Behoben: Der Tooltip zeigte "St." für die Stufe. Sie wird jetzt ausgeschrieben als "Stufe".

## 1.0.1

The addon was brought in line with the Retail version, with new Colorizer options, an AFK timer and many text fixes. / Das Addon wurde an die Retail-Version angeglichen, dazu neue Colorizer-Optionen, ein AFK-Timer und viele Textkorrekturen.

**EN**

Menu

* Changed: The pages Interface and Quality of Life are now sorted into sections like in Retail. Interface has Character and Portrait, Combat, Minimap and Move UI Elements. Quality of Life has Chat, Social, Group Activities, Merchant, Combat, Quest, Micro Menu, Health, Played Time and Miscellaneous.
* Changed: Chat Interaction is now called Copy Chat.
* Removed: Improved Friends List.

AFK Timer

* New: A clock in the middle of the screen counts up how long you have been AFK. It appears as soon as you go AFK and disappears when you are back. Position and size can be changed. You find it under Quality of Life, Miscellaneous.

Colorizer

* New: Backpack, Bag Slots with the key ring, Bag Bar Border, Micro Menu Border and Micro Button Borders. The borders of all micro buttons can be colored together without coloring the icons.
* New: Minimap Header colors the bar with the zone name above the minimap.
* New: Chat Copy Button colors the border, the highlight and the text of the C button.
* Removed: The skins for Allied Races, Azerite Reforging, Delve Difficulty, Orderhall Missions, Crafting Orders and Housing, because these windows do not exist in Forever.
* Changed: In a German client all names in the Colorizer are now shown in German.

Minimap

* New: The option Zone Bar hides the bar above the minimap in the module Hide Minimap Elements.

Dashboard

* New: The contact section shows the in-game characters for Alliance and Horde.

Texts

* Fixed: German texts were shown in an English client. This affected the Extended Ignore List, the Address Book, the map coordinates, the quest NPC menu and the summon message.
* Fixed: English texts were shown in a German client. This affected the tooltip of the Copy Chat button, the character count in the played time tooltip and the expansion names in the Character Tracker.
* Fixed: Some names existed only in English and are now translated.

**DE**

Menü

* Geändert: Die Seiten Interface und Quality of Life sind jetzt wie in Retail in Abschnitte sortiert. Interface hat Charakter und Portrait, Kampf, Minimap und UI Elemente verschieben. Quality of Life hat Chat, Social, Gruppenaktivitäten, Händler, Kampf, Quest, Micromenüleiste, Gesundheit, Spielzeit und Sonstiges.
* Geändert: Chat Interaktion heißt jetzt Chat kopieren.
* Entfernt: Verbesserte Freundesliste.

AFK-Timer

* Neu: Eine Uhr in der Bildschirmmitte zählt hoch, wie lange du AFK bist. Sie erscheint, sobald du AFK gehst, und verschwindet, wenn du zurück bist. Position und Größe lassen sich ändern. Du findest sie unter Quality of Life, Sonstiges.

Colorizer

* Neu: Rucksack, Taschenplätze mit dem Schlüsselbund, Taschenleisten-Rahmen, Mikromenü-Rahmen und Mikromenü-Button-Rahmen. Die Rahmen aller Micro-Buttons lassen sich zusammen färben, ohne die Icons zu färben.
* Neu: Minimap-Kopfleiste färbt die Leiste mit dem Zonennamen über der Minimap.
* Neu: Chat-Kopieren-Button färbt den Rahmen, die Hervorhebung und den Text des C-Buttons.
* Entfernt: Die Skins für Alliierte Völker, Azerit-Umschmieden, Tiefen-Schwierigkeit, Ordenshaus-Missionen, Handwerksaufträge und Housing, weil es diese Fenster in Forever nicht gibt.
* Geändert: In einem deutschen Client werden alle Namen im Colorizer jetzt auf Deutsch angezeigt.

Minimap

* Neu: Die Option Zonenleiste blendet im Modul Minimap-Elemente ausblenden die Leiste über der Minimap aus.

Dashboard

* Neu: Der Bereich Kontakt zeigt die Ingame-Charaktere für Allianz und Horde.

Texte

* Behoben: Deutsche Texte wurden in einem englischen Client angezeigt. Das betraf die Erweiterte Ignore-Liste, das Adressbuch, die Kartenkoordinaten, das Quest-NPC-Menü und die Beschwörungs-Meldung.
* Behoben: Englische Texte wurden in einem deutschen Client angezeigt. Das betraf den Tooltip des Chat-kopieren-Buttons, die Charakteranzahl im Tooltip der Spielzeit und die Erweiterungsnamen im Charakter-Tracker.
* Behoben: Einige Namen gab es nur auf Englisch und sie sind jetzt übersetzt.
