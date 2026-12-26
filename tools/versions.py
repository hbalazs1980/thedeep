#!/usr/bin/env python3
"""Chapter 23 of the manuals: features by version (newest first).

usage: versions.py          (called by docs.sh)

ROWS holds the text of both languages; the script writes it between the
<!--versions--> marks at the end of docs/manual.html and docs/manual_en.html.
A new release gets a new row on top. The number in brackets is the chapter.
"""
import os

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'docs')

# (builds, date HU, date EN, [items HU], [items EN])
ROWS = [
 ('311', '2026. dec. 26.', '26 Dec 2026',
  ['Valódi hold: a küldetés napjának fázisa, kelése és nyugvása; holdfényben messzebbre látunk, és minket is messzebbről látnak (18)',
   'Halászbárkák a part előtt: némelyik rádión hívja a kísérőket és a bombázót (14)',
   'Túlélők a mentőcsónakban: kihallgatva elárulhatják a konvoj útját, vagy hazudnak (14)',
   'Ultra-jelentések: titkos hír a konvoj jövőbeli helyéről, jel a teljes térképen (15)',
   'A szkúner a valódi méretében látszik, kétszer akkora, mint eddig (14)',
   'Javítás: könnyű és normál fokozaton a ránk vadászó kísérők a BUILD 299 óta megálltak, most újra támadnak (14)'],
  ['A real moon: phase, moonrise and moonset of the day of the mission; by moonlight we see farther and are seen from farther (18)',
   'Fishing boats off the coast: some of them call escorts and a bomber by radio (14)',
   'Survivors in the lifeboat: questioned, they may give away the route of the convoy, or lie (14)',
   'Ultra reports: secret intelligence of where a convoy will be, with a mark on the full chart (15)',
   'The schooner is drawn at her true size, twice as large as before (14)',
   'Fix: since BUILD 299 escorts hunting us on easy and normal stood still; now they attack again (14)']),
 ('310', '2026. dec. 26.', '26 Dec 2026',
  ['Valósághű szkúnerek: Szicília, Linosa és Lampedusa partja mentén hajóznak, a nyílt vízen ritkák (14)'],
  ['True-to-life schooners: they sail along the coasts of Sicily, Linosa and Lampedusa and are rare on the open sea (14)']),
 ('309', '2026. dec. 26.', '26 Dec 2026',
  ['Javítás: a már meglátott szkúner jele merülés után is a térképen marad 9 km-en belül, ha a TÉRKÉPJELÖLÉSEK be van kapcsolva (8, 14)'],
  ['Fix: the mark of a schooner you have sighted stays on the charts within 9 km after you dive, while CHART CONTACTS is on (8, 14)']),
 ('308', '2026. dec. 26.', '26 Dec 2026',
  ['A kézikönyvben új fejezet: német ROM és német billentyűzet (24)',
   'Javítás: a BILLENTYŰK oldalon a SPACE átállítása után nem marad ott az utolsó betűje (3)'],
  ['New chapter in the manual: German ROM and German keyboard (24)',
   'Fix: on the REDEFINE KEYS page the last letter of SPACE no longer stays behind after a change (3)']),
 ('307', '2026. dec. 26.', '26 Dec 2026',
  ['Gyorsabb hidrofon: kb. 16%-kal több kép, ha hajók hallatszanak, mert csak a megváltozott oszloprészek rajzolódnak újra (20)',
   'A kikötőben kb. 3%-kal több kép (20)'],
  ['Faster hydrophone: about 16% more pictures while ships are heard, because only the changed parts of the bars are redrawn (20)',
   'About 3% more pictures in harbour (20)']),
 ('306', '2026. dec. 26.', '26 Dec 2026',
  ['Gyorsabb játék: nyílt tengeren kb. 50%-kal, konvoj mellett, a partnál és a periszkópban kb. 30%-kal, a kikötőben 20%-kal, a hidrofonon 12%-kal több kép (20)',
   'A fölöttünk elmenő hajó a külső nézetben a saját rajzával látszik: teherhajó, romboló, szkúner, kórházhajó, bármi (7)',
   'A teljesített különleges bevetés sárgán a listában marad, de nem választható; a sikertelen újra próbálható (4)',
   'Javítás: magas árboc mellett a felirat betűinek teteje nem tűnik el (7)'],
  ['Faster game: about 50% more pictures at open sea, 30% near a convoy, at the coast and in the periscope, 20% in harbour, 12% on the hydrophone (20)',
   'A ship passing over us shows in the outside view with its own drawing: freighter, destroyer, schooner, hospital ship, any type (7)',
   'A completed special operation stays in the list in yellow but cannot be chosen; a failed one can be tried again (4)',
   'Fix: the tops of the label letters no longer vanish beside a tall mast (7)']),
 ('305', '2026. dec. 25.', '25 Dec 2026',
  ['A KARRIER FOLYTATÁSA almenüt nyit: következő karrierküldetés, különleges bevetések, vissza (3)', 'A KÜLÖNLEGES BEVETÉSEK az ÚJ JÁTÉK menüből ide került át (4)'],
  ['CONTINUE CAREER opens a submenu: next career mission, special operations, back (3)', 'SPECIAL OPERATIONS moved here from the NEW GAME menu (4)']),
 ('304', '2026. dec. 25.', '25 Dec 2026',
  ['TORPEDÓHIBÁK: BE / KI kapcsoló a beállításokban, alapból BE (3, 11)', 'Feleannyi hibás torpedó: kb. 5% nem robban, normál nehézségen kb. 1,6% kóborol el (11)',
   'Az elkóborolt torpedót csengő, üzenet és homokszínű jel mutatja a térképen, az idő X1-re áll (8, 11)'],
  ['TORPEDO FAULTS: ON / OFF switch in the settings, ON by default (3, 11)', 'Half as many faulty torpedoes: about 5% duds, about 1.6% erratic on normal difficulty (11)',
   'An erratic torpedo is shown by a bell, a message and a sand coloured mark on the chart, and time goes back to X1 (8, 11)']),
 ('303', '2026. dec. 25.', '25 Dec 2026',
  ['KÜLÖNLEGES BEVETÉSEK menüpont élő karrierrel: hat új bevetés (4)', 'Fényképezés a periszkópon át, aknarakás, emberi torpedók, kikötői rajtaütés; új billentyű: ENTER (4)',
   'Szicíliai kikötő horgonyzó hajókkal, hálóval és őrnaszádokkal (4)', 'Négy új kitüntetés a zubbonyon, tőrök a kalózlobogón, három új főcím a Máltai Hírlapban (3, 4)',
   'A hajók és a repülők egyenletesen mozognak a képen, nem másodpercenként ugranak (7)', 'Javítás: a véletlen küldetés újságján a küldetés saját dátuma áll (4)'],
  ['SPECIAL OPERATIONS menu item with a live career: six new operations (4)', 'Photography through the periscope, minelaying, human torpedoes, a harbour raid; new key: ENTER (4)',
   'A Sicilian harbour with ships at anchor, a net and guard boats (4)', 'Four new decorations on the jacket, daggers on the Jolly Roger, three new headlines in the Malta Dispatch (3, 4)',
   'Ships and aircraft move evenly in the picture, not in jumps once a second (7)', "Fix: the newspaper after a random mission shows the mission's own date (4)"]),
 ('302', '2026. dec. 25.', '25 Dec 2026',
  ['Sima fordulás: a kép minden képkockán fordul, nem ugrásokban (10)', 'Hajók közelében kb. harmadával több kép másodpercenként, ha a gépben legalább 320 KB memória van (20)'],
  ['Smooth turning: the view turns in every picture, not in jumps (10)', 'About a third more pictures a second near ships on machines with at least 320 KB of memory (20)']),
 ('299–301', '2026. dec. 25.', '25 Dec 2026',
  ['Vitorlás szkúnerek, némelyik rejtett ágyúval (14)', 'Nehéz fokozaton két romboló összehangoltan támad (14)',
   'Máltai Hírlap: újságoldal a küldetésedről (4)', 'Az utánpótlás mérlege: a sikereid gyengítik, a sikertelenség erősíti a következő kíséretet (4)',
   'Részletesebb parti löveg (14)', 'Ez a fejezet a kézikönyvben (23)'],
  ['Sailing schooners, some with a hidden gun (14)', 'On hard, two destroyers attack together (14)',
   'Malta Dispatch: a newspaper page about your mission (4)', 'The supply balance: your successes weaken the next escort, poor results strengthen it (4)',
   'More detailed coast battery (14)', 'This chapter in the manual (23)']),
 ('298', '2026. dec. 25.', '25 Dec 2026',
  ['Saját torpedóirányító: te becsülöd meg a cél adatait (11)', 'Parti célpontok: három vasúti híd, éjjeli lőszervonat, üzemanyagtároló, parti löveg (11)',
   'A hajó lefektethető a tengerfenékre (10)', 'Tapasztalatot szerző legénység a karrierben (4)', 'Javítás: a teljes térkép X1 nagyításnál lefagyhatott'],
  ['Your own torpedo director: you estimate the target yourself (11)', 'Targets on the coast: three railway bridges, a night ammunition train, a fuel depot, coast batteries (11)',
   'The boat can lie on the sea bottom (10)', 'The crew gains experience in the career (4)', 'Fix: the full chart could freeze at X1 zoom']),
 ('297', '2026. dec. 25.', '25 Dec 2026',
  ['Torpedóelemzés a küldetés után, találati arány a karrierben (4)', 'Hajófelismerő könyv a kézikönyvben (14)', 'Egyenletes szürke nappali köd (18)'],
  ['Torpedo analysis after the mission, hit rate in the career (4)', 'Ship recognition book in the manual (14)', 'Even grey fog by day (18)']),
 ('296', '2026. dec. 25.', '25 Dec 2026',
  ['Küldetés közben is változó időjárás (18)'], ['The weather changes during a mission (18)']),
 ('293–295', '2026. dec. 24.', '24 Dec 2026',
  ['Az útvonalad visszajátszása a térképen (4)', 'Négy karakteres küldetéskód a véletlen küldetésekhez (4)', 'KALÓZLOBOGÓM oldal (3)',
   'Rádióüzenet a teljesített bónuszfeladatról és a távozó konvojról (9)', 'Fekete éjszakai tenger, sötétkék ég (18)', '12–45 százalékkal több kép másodpercenként'],
  ['Replay of your route on the chart (4)', 'Four-character code for random missions (4)', 'MY JOLLY ROGER page (3)',
   'Radio messages when the bonus task is done and when the convoy has left (9)', 'Black sea and dark blue sky at night (18)', '12–45 per cent more frames per second']),
 ('291–292', '2026. dec. 24.', '24 Dec 2026',
  ['Figyelmeztetés, ha a karriert nem lehet elmenteni (3)', 'A leckékben nem fogy el a torpedó és a lövegtöltény (4)'],
  ['A warning when the career cannot be saved (3)', 'Torpedoes and shells do not run out in the lessons (4)']),
 ('281–290', '2026. dec. 23.', '23 Dec 2026',
  ['Tizenegy valódi világítótorony, a térképen is (8)', 'A közeli hajók csavarja a hajótesten át is hallatszik (21)', 'A saját hajónk sérülései a külső nézetben (10)',
   'A torpedótalálat vízoszlopa és a tűz a becsapódás helyén (11)', 'A H lap kiírja, hány hajót kell elsüllyeszteni; a bónuszfeladat hajói is célkeretet kapnak (8, 9)', 'Egyenletes kormányzás nyomogatva és nyomva tartva (10)'],
  ['Eleven real lighthouses, on the chart too (8)', 'The screws of near ships are heard through the hull (21)', 'Damage of our boat shown in the outside view (10)',
   'Water column and fire where the torpedo struck (11)', 'The H page tells how many ships to sink; bonus-task ships get a target frame too (8, 9)', 'Even helm, tapped or held (10)']),
 ('276–280', '2026. dec. 23.', '23 Dec 2026',
  ['Nyolc animált történelmi átvezető a karrierben (4)', 'A motorhang a hullámzúgás alatt is szól (21)', '512 KB-tól gyorsabb képváltás, memóriából töltve (2)'],
  ['Eight animated history scenes in the career (4)', 'The engine is heard under the waves (21)', 'Faster page changes from 512 KB, loaded from memory (2)']),
 ('267–275', '2026. dec. 22–23.', '22–23 Dec 2026',
  ['Rádiónapló a H lapon, a mentésben is (9)', 'Hat dallam küldetés közben (21)', 'Kikötéskor a küldetés azonnal véget ér', 'Az ERASE visszafelé lépteti az időgyorsítást (18)'],
  ['Radio log on the H page, kept in saved games (9)', 'Six tunes during missions (21)', 'Docking ends the mission at once', 'ERASE steps the time acceleration back (18)']),
 ('256–266', '2026. dec. 22.', '22 Dec 2026',
  ['Felderítő küldetésben a jelentés előtt tilos támadni (4)', 'A repülők 12 km-ről indulnak, a riasztás azonnal szól (14)', 'Gyorsabb játék a kikötőben',
   'Szélesebb semleges ballasztsáv: könnyebb mélységet tartani (10)', 'Szürke eső éjjel (18)'],
  ['Reconnaissance missions: no attack before the report (4)', 'Aircraft start from 12 km and the alarm sounds at once (14)', 'Faster game in the harbour',
   'Wider neutral ballast band: easier to hold the depth (10)', 'Grey rain at night (18)']),
 ('235–255', '2026. dec. 21.', '21 Dec 2026',
  ['A torpedó mindig az orr irányába indul (11)', 'Távcsöves löveg-irányzék (11)', 'A külső nézetben valódi méretarányú, részletes hajók és ütközés (7)',
   'Az O billentyű vált a célpontok között (9)', 'Részletes Grand Harbour és repülőgép-körvonalak (7)', 'Kék nappali, acélkék hajnali tenger (18)', 'ELŐREHALADÁS almenü (3)'],
  ['Torpedoes always leave along the bow (11)', 'Telescope gun sight (11)', 'True-scale, detailed ships and collisions in the outside view (7)',
   'The O key cycles through the targets (9)', 'Detailed Grand Harbour and aircraft outlines (7)', 'Blue sea by day, steel blue at dawn (18)', 'PROGRESS submenu (3)']),
 ('226–234', '2026. dec. 21.', '21 Dec 2026',
  ['Bónuszfeladatok tíz küldetésben, hat külön kitüntetéssel (4)'], ['Bonus tasks in ten missions, with six decorations of their own (4)']),
 ('214–225', '2026. dec. 19–20.', '19–20 Dec 2026',
  ['KARRIER FOLYTATÁSA, ZUBBONYOM, JÁTÉKÁLLÁS menü, kétoldalas BEÁLLÍTÁSOK (3)', 'Automatikus mentés a sikeres küldetés után (3)',
   'Rendellenesen futó torpedók a nehézség és a sérülés szerint (11)', 'Torpedók a térképen; Térképjelölések fejezet (8)', 'A konvojjelentés félóránként megismétlődik (9)'],
  ['CONTINUE CAREER, MY UNIFORM, SAVED GAMES menu, two SETTINGS pages (3)', 'Automatic save after a successful mission (3)',
   'Erratic torpedoes by difficulty and damage (11)', 'Torpedoes on the chart; Chart marks chapter (8)', 'The convoy report is repeated every half hour (9)']),
 ('191–213', '2026. dec. 18–19.', '18–19 Dec 2026',
  ['Buildszám a nyitóképen (3)', 'A karriermentés a parancsnokot és a hadinaplót is őrzi (3)', 'Javítás: lefagyás, ha a küldetés nyitott térképnél ért véget'],
  ['Build number on the opening screen (3)', 'Career saves keep the captain and the patrol log (3)', 'Fix: a hang when a mission ended with the chart open']),
 ('163–190', '2026. dec. 17.', '17 Dec 2026',
  ['Kétirányú rádió: a 7-es billentyűre a társak válaszolnak (15)', 'Folyamatos géppuskatűz, lelőtt gépek számlálása (11)', 'A repülő motorja közeledve erősödik (21)',
   'Egyoldalas „Első őrjárat” útmutató', 'Az olajcsel a külső nézetben is látszik (14)'],
  ['Two-way radio: friends answer the 7 key (15)', 'Continuous Lewis gun fire, aircraft shot down are counted (11)', 'The engine of a plane grows louder as it closes (21)',
   'One-page First patrol guide', 'The oil decoy is visible in the outside view (14)']),
 ('136–162', '2026. dec. 16.', '16 Dec 2026',
  ['Torpedósortűz, olajcsel, javítás a tengeren (10, 11, 14)', 'Olasz tengeralattjárók (14)', 'A karrier 35 küldetésre bővült (16)',
   'Löveg- és géppuska-irányzék (11)', 'Dombos partok, X8 térképnagyítás (7)', '9. és 10. lecke (4)'],
  ['Torpedo salvo, oil decoy, repairs at sea (10, 11, 14)', 'Italian submarines (14)', 'The career grows to 35 missions (16)',
   'Gun sight and Lewis gun sight (11)', 'Hilly coasts, X8 chart zoom (7)', 'Lessons 9 and 10 (4)']),
 ('97–135', '2026. dec. 16.', '16 Dec 2026',
  ['Négy repülőgéptípus és légitámadások (14)', 'Indulás a dokkból (17)', 'Lángoló, füstölő hajók (11)', '6., 7. és 8. lecke (4)', 'Kikapcsolható zene küldetés közben (3)'],
  ['Four aircraft types and air raids (14)', 'Start from the dock (17)', 'Burning, smoking ships (11)', 'Lessons 6, 7 and 8 (4)', 'Music in missions can be switched off (3)']),
 ('74–96', '2026. dec. 15.', '15 Dec 2026',
  ['Rádiólokátor (7)', 'Eső és borult ég (18)', '64 × 64 km-es őrjárati körzet, négyszer akkora, mint előtte (7)', 'Célzási segítség és hajójelek a térképen, kikapcsolhatók (8, 11)',
   'Szabad őrjárat saját beállításokkal (4)', 'Nyitókép, BEÁLLÍTÁSOK menü (3)'],
  ['Radar (7)', 'Rain and overcast sky (18)', 'A patrol area of 64 × 64 km, four times the old one (7)', 'Aiming aid and ship marks on the chart, both can be switched off (8, 11)',
   'Free patrol with your own settings (4)', 'Opening picture, SETTINGS menu (3)']),
 ('55–73', '2026. dec. 15.', '15 Dec 2026',
  ['Kórházhajó, amelyet tilos megtámadni (14)', 'Átállítható billentyűk (3)', 'Felhők, Nap, Hold, csillagok (18)', 'Vezetett kiképzés, öt lecke (4)',
   'Tengerfenék, mélységmérő, összeroppanási mélység (10)', 'Öt mentési hely (3)'],
  ['Hospital ship that must not be attacked (14)', 'Redefinable keys (3)', 'Clouds, sun, moon, stars (18)', 'Guided training, five lessons (4)',
   'Sea bottom, echo sounder, crush depth (10)', 'Five save slots (3)']),
 ('35–54', '2026. dec. 14–15.', '14–15 Dec 2026',
  ['Sérülésjelentés hat hajószakasszal (10)', 'Aknamezők (10)', 'Állítható torpedómélység (11)', 'Hullámzás és köd (18)', 'Partraszállás és repülők mentése (4)',
   'HADINAPLÓ és dicsőséglista (4)', 'A játék 128 KB memóriával is fut (2)'],
  ['Damage report with six hull sections (10)', 'Minefields (10)', 'Torpedo depth setting (11)', 'Swell and fog (18)', 'Beach landing and airmen rescue (4)',
   'Patrol log and hall of fame (4)', 'The game runs with 128 KB of memory (2)']),
 ('16–34', '2026. dec. 14.', '14 Dec 2026',
  ['Hajótípusok, brit társak, Force K, flottás küldetések és rádió (13, 15)', 'Szárazföld: Málta, Szicília, Lampedusa, Linosa (7)', 'Éjszakai fények, világítórakéták (18)',
   'A hadjárat záróképe (4)', 'Feladat és súgó a H, billentyűk a K lapon (9)'],
  ['Ship types, British comrades, Force K, fleet missions and radio (13, 15)', 'Land: Malta, Sicily, Lampedusa, Linosa (7)', 'Lights at night, star shells (18)',
   'The final picture of the campaign (4)', 'Task and hints on the H page, keys on the K page (9)']),
 ('1–15', '2026. dec. 14.', '14 Dec 2026',
  ['Az első változat: kabin, periszkóp, hidrofon, torpedó, löveg, repülők, karrier, eligazítás, zene, mentés, magyar és angol nyelv, joystick'],
  ['The first version: cabin, periscope, hydrophone, torpedoes, gun, aircraft, career, briefing, music, saved games, Hungarian and English, joystick']),
]

TEXT = {
 'manual.html': (1, 3, '23. Mi változott? Funkciók verziónként', 'Verzió', 'Új funkciók',
  'A legújabb változat van felül. A saját változatod számát a nyitókép jobb felső sarkában látod („BUILD” után). '
  'A zárójeles szám a kézikönyvnek az a fejezete, ahol a funkció leírása van. A lista a játékban látható újdonságokat és a fontosabb javításokat tartalmazza; '
  'a teljes lista a <code>changelog.txt</code> fájlban és a git-előzményben van. A BUILD 195 előtti változatok még nem írták ki a számukat.'),
 'manual_en.html': (2, 4, '23. What changed? Features by version', 'Version', 'New features',
  'The newest version is on top. The number of your own version is in the top right corner of the opening screen (after “BUILD”). '
  'The number in brackets is the chapter of this manual that describes the feature. The list has the new things you can see in the game and the important fixes; '
  'the full list is in <code>changelog.txt</code> (in Hungarian) and in the git history. Versions before BUILD 195 did not show their number yet.'),
}
A, B = '<!--versions-->', '<!--/versions-->'

for name, (dt, it, title, h1, h2, intro) in TEXT.items():
    s = '%s\n<h2 class="brk">%s</h2>\n<p>%s</p>\n<table class="recog"><tr><th style="width:21%%">%s</th><th>%s</th></tr>\n' % (A, title, intro, h1, h2)
    for r in ROWS:
        s += '<tr><td><b>BUILD %s</b><br>%s</td><td><ul style="margin:0;padding-left:12pt">%s</ul></td></tr>\n' % (
            r[0], r[dt], ''.join('<li>%s</li>' % x for x in r[it]))
    s += '</table>\n' + B
    p = os.path.join(D, name)
    t = open(p, encoding='utf-8').read()
    if A in t:
        t = t[:t.index(A)] + s + t[t.index(B) + len(B):]
    else:
        t = t.replace('</body>', s + '\n</body>')
    open(p, 'w', encoding='utf-8').write(t)
