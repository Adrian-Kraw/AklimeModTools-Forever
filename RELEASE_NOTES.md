## 1.0.4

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
