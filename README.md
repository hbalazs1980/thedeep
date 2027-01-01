# THE DEEP – tengeralattjáró-szimulátor Enterprise 128-ra

Saját fejlesztésű játék, a 80-as évek tengeralattjárós játékainak (pl. a Nautilus) műfajában, de saját grafikával, pályával, szabályokkal, és az Enterprise hardverére szabva.

A karrier 1940 és 1944 között a Földközi-tengeren játszódik: a játékos a máltai 10. tengeralattjáró-flottilla egyik U-osztályú hajóját, a HMS UNDERTOW-et vezeti olasz és német konvojok ellen, tengerészkadétból indulva.

## Rendszerkövetelmény

* **Enterprise 128 (128 KB RAM)**, bővítés nem kell (bővített gépen is fut). Induláskor a játék ellenőrzi, hogy megkapja-e a három videoszegmenst és két szabad szegmenst; ha nem, kiírja: „128 KB SZABAD RAM KELL”.
* **Több memória:** 128 KB-nál nagyobb gépen a játék induláskor a THEDEEP.DAT-ot a memóriába másolja (kb. 225 KB szabad memória kell hozzá; kevesebbnél a fájl elejét; a történelmi átvezetőket az indulásukkor olvassa), és küldetés közben nem olvas a lemezről. 128 KB-on marad a lemezes betöltés.
* EXOS 2.x, IS-BASIC, és egy háttértár, ahonnan a két fájl betölthető (SD kártya / SDEXT, lemez).
* Német (BRD) ROM-mal is megy (emulátorban próbálva); ott az Y és a Z billentyű felcserélődik, a BILLENTYŰK oldalon átállítható (kézikönyv, 24. fejezet).

## Mit kell kimásolni az SD kártyára

Ugyanabba a könyvtárba (a kártya gyökerébe vagy egy saját mappába) ez a **két fájl** kell:

| Fájl | Mi ez |
|---|---|
| `THEDEEP.COM` | a program (EXOS 5-ös típusú gépi kódú fájl) |
| `THEDEEP.DAT` | adatfájl: képek, szövegek, küldetések, zenék és a program második fele. A játék futás közben olvassa, ezért a COM mellett kell lennie. |

A játék ide írja a mentéseit is (az első mentéskor jönnek létre):

| Fájl | Mi ez |
|---|---|
| `THEDEEP1.SAV` … `THEDEEP5.SAV` | játékállások, öt mentési hely (F1 ment, F2 tölt; a játék hozza létre) |
| `THEDEEP.CAR` | a karrier állása (rang, kitüntetések, következő küldetés); minden sikeres küldetés után automatikusan mentődik |
| `THEDEEP.LOG`, `THEDEEP.HOF` | a karrier hadinaplója (benne a teljesített bónuszfeladatok) és a dicsőséglista (öt legjobb karrier); automatikusan mentődnek |
| `THEDEEP.KEY` | az átdefiniált billentyűk (BEÁLLÍTÁSOK: BILLENTYŰK) és a nehézségi szint, a BEÁLLÍTÁSOK 3. oldalának kapcsolói |

Indítás IS-BASIC-ből, ha a kártyán abban a könyvtárban állsz:

```
LOAD "THEDEEP.COM"
```

Mappában például: `:CD \JATEKOK\THEDEEP`, utána `LOAD "THEDEEP.COM"`. A kártya legyen írható, különben a mentés nem működik.

Kilépés: a főmenü **KILÉPÉS** pontja visszaad az IS-BASIC-be.

**Emulátorban (ep128emu, Linux)** indítás előtt kapcsold ki a billentyűzet automatikus ismétlését, és játék után kapcsold vissza, különben a nyomva tartott billentyű (például a nyilak) gyors lenyomás–felengedés sorozatként jut el a játékhoz, és úgy tűnhet, hogy a játék nem reagál:

```
xset r off; ep128 ~/ep128emu/games/thedeep; xset r on
```

## Menük

* **Intró:** induláskor kb. 14 másodperces jelenet a víz alatt: csend, egyre hangosabb szonárcsipogás és motorzúgás, a sötétből előtűnő tengeralattjáró felénk közeledik, lelassít, megáll, és kilő egy torpedót. SPACE átugorja (a 4. másodperctől halvány felirat jelzi), az ELŐREHALADÁS → TÖRTÉNELEM menüben újranézhető.
* **Nyitókép:** az intró után tengeri csata képe, „NYOMD MEG A SPACE-T!”, közben már szól a címzene.
* **Főmenü:** karrier folytatása (ha van karrier; almenü: következő karrierküldetés, különleges bevetések), új játék, játékállás (betöltés, mentés), előrehaladás (csak aktív karrierrel: napló és dicsőséglista, zubbonyom, kalózlobogóm, történelem), beállítások (nehézség, nyelv, irányítás, billentyűk, zene, segédek), kilépés. Minden almenü legalsó pontja a VISSZA. A menü mögött a periszkóp körbefordul, és egy konvoj felismerhető hajói látszanak (csak díszlet).
* **Beállítások:** zene, célzási segéd (sárga ▼, a cél sebességét törtcsomóra számolja, ezért nem ugrál; az O a következő hajóra váltja és ott tartja), térképjelölések, égbolt rajza, szonárhang, játékzene (küldetés közben hat váltakozó dallam), történelem (átvezetők). A kényelmi segédek kikapcsolhatók, ha valósághűbben játszanál. Az F3 bárhol ki-be kapcsolja a zenét.
* **Billentyűk átdefiniálása:** a játék 34 funkciója (kormány, ballaszt, torpedó, periszkóp, térkép, rádió stb.) bármelyik billentyűre tehető. Ha a választott billentyű egy másik funkcióé volt, a kettő helyet cserél. F1: eredeti kiosztás, ESC: mentés a THEDEEP.KEY fájlba. A menük, a joystick és a rögzített 4/5/6/7 és 8/9/0 gomb (torpedóirányító, illetve sortűz, olajcsel, vészjavítás, rádióválasz) nem változnak; a játék közbeni K oldal a saját kiosztást mutatja.
* **Mentés és kilépés:** játék közben F1 ment, F2 tölt: mindkettő előbb az öt mentési hely közül választat (játékmód, küldetés, nap és óra látszik). A főmenü JÁTÉKÁLLÁS almenüje betölt és ment: a menüből mentett állás a karriert (kapitány, karrier, hadinapló) menti, betöltése után a főmenüben folytatod; karrier nélkül: „CSAK AKTÍV KARRIER ESETÉN LEHETSÉGES.” A küldetés közben mentett állás a küldetést folytatja. Kilépés: ESC/STOP (szünet) → M (főmenü) → KILÉPÉS.
* **Játékmód:** kiképzés (külön menü tíz leckével: kezelőszervek, tájékozódás, merülés és mélységmérő, támadás, hazatérés, fegyverek, rejtőzés a repülő elől, társas küldetés, vészjavítás, olasz tengeralattjáró; az üzenetsor mindig kiírja a billentyűt is), szabad őrjárat (beállítható időjárás, napszak, hajók, repülők, olasz tengeralattjárók), véletlen küldetés, karrier (35 küldetés).
* **Karrier:** új karrier vagy a mentett folytatása. Új karriernél megadod a parancsnok nevét (begépelve, vagy fel/le léptetve, joystickkal is). A 35. küldetés után győzelmi zárókép és induló jön (hazatérés a Grand Harbourba), majd a dicsőséglista és vissza a főmenübe.
* **Történelmi átvezetők:** nyolc, kb. 15 másodperces animációs jelenet zenével és hangokkal: az 1., 6., 11., 16., 21., 26. és 31. karrierküldetés előtt (Taranto, Kerkennah, Force K, Málta ostroma, a júniusi konvojok, El Alamein, Tunisz) és a 35. után (hazatérés). SPACE átugorja, ismételt küldetésnél nem jön újra, a BEÁLLÍTÁSOK-ban kikapcsolható, az ELŐREHALADÁS → TÖRTÉNELEM menüben újranézhető.
* **Műszerfal:** a ballaszttartályok csöve felirata BALLASZT (korábban TANK).
* **Beállítások** (főmenü, három oldal, KÖVETKEZŐ / ELŐZŐ OLDAL): nehézség, nyelv, irányítás, billentyűk átdefiniálása, zene, játékzene; célzási segéd, térképjelölések (a térképen a futó torpedóid is), égbolt rajza, szonárhang, történelem; torpedóhibák, emelkedés lövéskor, olajnyom, becsült helyzet.
* **Zubbonyom** (főmenü): a mentett karrier szolgálati lapja bármikor, a rendfokozattal és a kitüntetésekkel, ünnepi zenével; karrier nélkül: „CSAK KARRIER ESETÉN ÉRHETŐ EL.”
* **Kalózlobogóm** (főmenü → előrehaladás): a sikeres karrierküldetések eredményei egy kalózlobogón, ahogy a brit tengeralattjárók tényleg hazatértek: fehér csík = teherhajó, piros csík = hadihajó, repülőgép = lelőtt gép, tőr = különleges küldetés, csillag = bónuszfeladat. Alul a pontos darabszámok.
* **Küldetéskód:** a véletlen küldetés négy karakteres kódot kap. Aki ugyanazt a kódot írja be, ugyanazt a feladatot, időjárást és konvojt kapja, így össze lehet mérni, ki teljesíti jobban. A kód és a nehézség az eligazításon és az értékelésen is látszik. (A PC-s és az Amiga-változat ugyanabból a kódból más küldetést készít.)
* **Hadinapló és dicsőséglista** (főmenü → előrehaladás): a karrier minden küldetése időponttal, tonnával, hajószámmal és a próbálkozások számával, utána az öt legjobb karrier (név, rang, tonna, küldetések).
* Minden küldetés előtt eligazítás: a flottilla tisztje felolvassa a parancsot, közben induló szól. Utána jön a feladat, az időkeret és a kíséret. Az időkeret a feladatra vonatkozik: ha az kész, a hazaútnak nincs határideje.
* Játék közben **ESC / STOP** = szünet; szünetben **M** = vissza a főmenübe, bármely más billentyű = folytatás.

## Nehézség

A beállított szintet a játék megjegyzi (`THEDEEP.KEY`); egy közös szint van, ezzel megy az új játék, a karrier és a betöltött játékállás is.

| | Könnyű | Normál | Nehéz |
|---|---|---|---|
| Ellenség ügyessége (észlelés, repülők gyakorisága) | a küldetésé −1 | a küldetésé | a küldetésé +1 |
| Kapott sérülés | fele | normál | másfélszeres |
| Két kísérő összehangoltan vadászik | nem | nem | igen |
| Felfegyverzett szkúner, rádiós halászbárka | minden 4. | minden 3. | minden 2. |
| Meglátják a periszkópot / a felszíni hajót (4 mp-enként, ha elég közel vannak) | 6% / 25% | 12% / 50% | 25% / 100% |
| Meghall a gyors vagy bombázó kísérő | 25% | 50% | 75% |
| Zavaros víz egy mélységi bomba után | 120 mp | 90 mp | 60 mp |
| Torpedó kilövését meghallják / csíkját meglátják | 25% / 3% | 50% / 6% | 75% / 9% |
| Rombolók Málta előtt az áttörésekben (legfeljebb 4) | a küldetésé | eggyel több | eggyel több |
| Bedőlnek az olajcselnek | 75% | 50% | 33% |
| A célzási segéd tévedése | pontos | kb. ±1° | kb. ±2° |
| Elkóborló torpedó | 0,8% | 1,6% | 2,3% |
| Emelkedés lövéskor (alapból) | KI | BE | BE |
| Olajnyom, becsült helyzet (alapból) | KI | KI | BE |

## A kabin (játékképernyő)

* **Felül a kémlelőnyílás:** periszkópkép, a felszínen hídnézet. Víz alatt ugyanitt van a zöld szonárképernyő (hidrofon), rajta a hallott hajók függőleges csíkok. A rombolók fényesebbek, a középső jel a saját orrirányod. Bekapcsolt térképjelölésekkel alul a kikötő távolsága és iránya is látszik.
* **Mutatós órák** balról jobbra:
  * MÉLYSÉG (0–250 m, 100 m-től piros zóna)
  * CSOMÓ (sebesség)
  * IRÁNY (iránytű, a piros háromszög jelöli az északot)
  * géptávíró (piros nyíl = hátra, 0 = állj, 1–3 = lassú, fél, teljes)

  Az első háromnak a számlapján számláló is van, a géptávíró alatt a parancs neve olvasható.
* **Üvegcsöves szintjelzők:**
  * AKKU, LEVEGŐ (sűrített levegő), OXIGÉN és OLAJ (üzemanyag): pirosra váltanak, ha kevés van belőlük.
  * TANK: a ballaszttartályok töltöttsége.
  * ÁLLAPOT: tele csík = ép hajó, súlyos sérülésnél piros, ha kiürül, elsüllyedünk.
* **Jelzőlámpák:**
  * TORP: a 4 torpedócső. Sárga: töltve, piros: töltés alatt, sötét: üres. Mellette a tartaléktorpedók száma.
  * DÍZEL / VILL: melyik motor megy.
  * KOMPR: kompresszor.
  * PERI: periszkóp fent.

  * RADAR / MÉLYSÉGMÉRŐ (legalsó sor): piros, amíg a radar ad, illetve a mélységmérő pingel.

  A KORM ablak a kormány állását, az IDŐ ablak az időgyorsítást mutatja. Jobbra lent a lőszer: L (löveg, 120 lövés) és G (géppuska). Az állapotsor jobb szélén az elsüllyesztett tonna: BRT. Előtte a hajó koordinátái: K24 É31 = 24 km-re keletre és 31 km-re északra a térkép délnyugati sarkától (minden nézetben; a TAB-térképen tizeddel).
* **Jobbra a térképasztal:**
  * fekete pont és vonal: saját hajó és orrirány
  * négy piros pont a hajótól: merre nézel a hídon, a periszkópban, a binokulárban vagy az irányzékokban (TÉRKÉPJELÖLÉSEK)
  * piros: ellenséges hajó (a nagyobb négyzet hadihajó)
  * fekete keretben piros: a küldetés célpontja
  * zöldesszürke: szövetséges egység (flottás küldetésben)
  * apró piros pont: torpedó, apró szürke pont: süllyedő hajó
  * kis fekete négyzet: kikötő

  A **teljes képernyős térkép** (<kbd>TAB</kbd>) a szárazföldet is mutatja, és az <kbd>M</kbd> nagyítja, az <kbd>N</kbd> kicsinyíti (X1, X2, X4, X8, körbefordul; X2-től a szárazföld egyszínű). Az iránytű piros mutatója és a saját hajótól induló sűrű piros pontsor (TÉRKÉPJELÖLÉSEK) azt mutatja, merre nézel; az iránytű alatt a lépték. Rajta a saját hajó fehér, az ellenség piros (hadihajó: csík), a célpont fehér keretes (a fő feladat, utána a bónuszfeladat hajói), a szövetséges homokszínű gyűrű, az aknazár sűrű piros pontozás, a világítótorony kis fehér kereszt piros középpel, a különleges küldetés találkozási pontja fehér keret fehér ponttal. Az iránytű alatt látszik a nagyítás (NAGYÍTÁS X2). A nyilakkal a térkép görgethető; **O** a saját hajót, **I** a következő látható ellenséges hajót, **U** a következő baráti hajót választja ki (fehér keret), az **ENTER** középre teszi és követi a kiválasztott hajót. Nyitott térképnél a nyilak nem kormányoznak. A térkép alatti üzenetsoron a rádióüzenetek nyitott térképnél is olvashatók.
* **Külső nézet** (<kbd>V</kbd>): ha a gerinc alatt kb. 15 m-nél kevesebb víz van, vagy leértünk, a tengerfenék is látszik, valódi arányban; a 160 m-en belüli hajó a saját rajzával látszik a felszínen, így látod, ha elhalad fölötted, és azt is, hogy mi az: teherhajó, romboló, szkúner, bármi (14 m-nél sekélyebben csak a 45 m-en belüli, mert az már nekünk ütközik: bármely felszíni hajó, nem csak a romboló), a csavar mögötti habzás a géptávírótól függ (ÁLLJ: semmi, TELJES: hosszú csík), merüléskor a hajó a képen lesüllyed a vízfelszín alá (48 m alatt a kép követi). Látszik a löveg, tüzeléskor a Lewis-géppuska, az olajcsel felszálló foltjai, és a fölöttünk elhúzó ellenséges torpedó is.

  Alatta a méretarány látható.

## Játékmenet

* **Feladat és súgó:** az üzenetsor mindig kiírja a következő feladatot (keresd meg a konvojt, süllyeszd el a célpontokat, térj vissza a kikötőbe). Játék közben a <kbd>H</kbd> megmutatja a feladatot, az állást, a hátralévő időt és egy helyzethez illő tippet, a <kbd>K</kbd> a billentyűkiosztást, a <kbd>D</kbd> a hajó állapotát.
* A körzet 64×64 km. Időnként rádióüzenet jelez egy konvojt, irányszöggel; amíg meg nem találod (9 km-en belülre nem érsz), a rádió 30 játékpercenként friss jelentést ad. A konvojt teherhajók és tankerek alkotják, rombolók kísérik. A konvojok cikcakkban haladnak, és később egyre nagyobbak.
* A felszínen gyors vagy (dízel), de messziről látnak. Periszkópmélységben felemelt periszkóppal közelebbről vesznek észre. Mélyen csak a hidrofonon hallasz. 80 m alatt (termoklin) fele akkora távolságról fognak be a rombolók szonárjai. A gyors haladás zajos.
* Ha a romboló felfedez, ASDIC-pingeléssel (sztereóban, a romboló irányából hallod) rád vadászik, és mélységi bombákat dob. Ezek a beállított mélységben robbannak. Kitérés: irányváltás, mélységváltás, termoklin alá bukás.
* **Mélységi bombák a külső nézetben (V):** látszik, ahogy süllyednek, a beállított mélységükben felrobbannak, és buborékok szállnak fel utánuk. A hajó ott sérül meg, ahol a bomba robban (orr, akkutér, torony, nyomásálló test, géptér, tat), és a sérülés képe is ott jelenik meg. A közeli robbanás is sebez, 75 m-en belül.

  | Süllyedő bombák | Robbanás az orrnál | Nappali löveg-irányzék | Viadukt és hajó a part előtt |
  |---|---|---|---|
  | ![Bombák](docs/img/v113_hu_dcfall.png) | ![Robbanás](docs/img/v113_hu_dcburst.png) | ![Löveg](docs/img/v41_hu_gsight.png) | ![Part](docs/img/v113_hu_coastday.png) |

* **Becsapódások:** a mellément lövedék magas, szétszóródó vízoszlopot vág fel a hajó előtt (rövid) vagy mögött (hosszú), mély csobbanással; a találat robban, és a hajón tűz üt ki. A torpedótalálat narancssárga felvillanással kezdődik a hajótestnél, aztán jön a hajóhoz arányos vízoszlop, végül a tűz és a füst; ez 4–5 km-ről is látszik. A lelőtt repülőgép csobbanással, nagy vízoszloppal csapódik a tengerbe, a lángja kialszik, és elmerül. Az irányzék feliratai a löveg két oldalán, a horizont alatt állnak, így semmi sem takarja a hajót.

  | Rövid lövés | Hosszú lövés | Lelőtt repülőgép | Torpedótalálat: felvillanás | Torpedótalálat: vízoszlop |
  |---|---|---|---|---|
  | ![Rövid](docs/img/v41_hu_gshort.png) | ![Hosszú](docs/img/v41_hu_gover.png) | ![Repülő](docs/img/v43_hu_msink.png) | ![Felvillanás](docs/img/v31_hu_flash.png) | ![Torpedó](docs/img/v28_hu_flash_torp.png) |

* 100 m alatt recseg a hajótest és sérül (az U-osztály tesztmélysége kb. 60 m volt, a 100 m már a végső határ). A sérülés hat szakaszra oszlik (orr, torony, akkutér, géptér, tat, nyomásálló test). A **D** billentyű a hajó állapotát mutatja: oldalnézet színezett szakaszokkal és szakaszonként az állapot (100% a hibátlan). 50% alatt minden szakasznak van hatása (pl. géptér: fél sebesség, test: szivárgás, torony: rádió, 25% alatt periszkóp). Az összesített sérülés 100%-ánál elsüllyedsz. Teljesen csak a dokkban lehet javítani, lassan: szakaszonként 4 percenként 1%. A tengeren a vészjavítás (6) 60%-ig hozza rendbe a szakaszokat.
* Az oxigén csak víz alatt fogy, a felszínen pótlódik. Az akku villanymotorral fogy, dízellel töltődik, a valódi U-osztály adatai szerint: teljes sebességgel 2,5 óra, lassú menetben kb. 60 óra alatt merül le, a dízel 4,5–9 óra alatt tölti fel. Víz alatt menj lassan, éjjel a felszínen tölts. Az üzemanyag heteken át kitart.
* **Szárazföld:** Málta (Gozo, Comino), Szicília partja és hegyei, Lampedusa, Linosa, Lampione. A hídról és a periszkópból sziluettként látszik. Ha partnak futsz, megállsz, 3 csomó felett sérülsz. A partnak futó torpedó elvész, a hajók kikerülik a szárazföldet. A periszkópnézet felső sora a mélységet is mutatja.
* Utánpótlás: a délnyugati sarokban lévő kikötőben (a térképen kis négyzet). Állj meg a felszínen 900 m-en belül: torpedó, üzemanyag, akku, levegő, javítás.
* A hajó egy brit **U-osztályú** tengeralattjáró: a felszínen dízellel legfeljebb kb. 11 csomó, víz alatt villanymotorral kb. 9 csomó (az U-osztály valós adatai).
* **Fegyverzet:** 4 orrcső, összesen 8 Mk VIII torpedó (45 csomó, kb. 4,5 km hatótáv, kb. 5%-uk nem robban, néhány elkóborol, viharban többször; a BEÁLLÍTÁSOK → TORPEDÓHIBÁK ponttal kikapcsolható), újratöltés 3 perc játékidő. A torpedó mindig a hajó orra felé indul, mint a korabeli brit tengeralattjárókon: a hajóval kell célozni (periszkóp csak 14 m-nél sekélyebben). A löveg és a géppuska a nézettel fordul, a löveg másodpercenként legfeljebb 24, a géppuska 35 fokkal. Az **F** a futási mélységet váltja: sekély (3 m, minden hajót talál) vagy mély (5 m, átfut a rombolók és naszádok alatt, a teherhajókat középen töri ketté). A felszínen 12 fontos fedélzeti löveg (120 lövés; **G**: löveg-irányzék a löveg mögül nézve, fel/le a lőtáv, a lövedék íven repül, rövid/hosszú vízoszlop) és Lewis-géppuska a repülők ellen (**J**: gyűrűs irányzék, SPACE nyomva tartva lő; a lelőtt gép lángolva a tengerbe zuhan, a hadinapló számolja).
* **Ellenség:** a rombolók mélységi bombát dobnak, és ha a felszínen vagy 4,5 km-en belül, ágyúval lőnek. Egyes felfegyverzett teherhajók is visszalőnek. Nappal repülőgépek őrjáratoznak (olasz CANT Z.506B és SM.79, 1941-től német Ju 88 és Ju 87 Stuka, mindegyik saját sziluettel): a megfigyelők 12 km-ről jelzik őket, és 15 m-nél sekélyebben bombáznak minket, flottás küldetésben a társakat és a Force K-t is, Málta közelében pedig a kikötőt. A karrier küldetései a máltai kikötőből indulnak, az őrjárati pontot a térkép mutatja (kivéve az áttöréseket: ott az olasz rombolók a kikötő előtti vonalon őrjáratoznak, kb. 11 km-re keletre).
* **Hajótípusok:** teherhajó (egy torpedó), tartályhajó (két torpedó), romboló (Soldati/Navigatori: 32 csomóval vadászik, 6-os bombasorozat), torpedónaszád (Spica: kisebb, fordulékonyabb, 4-es sorozat). Minden típus a saját fordulóképességével, gyorsulásával és fegyverzetével mozog.
* **Szkúnerek és halászbárkák** Szicília, Linosa és Lampedusa partja előtt: csak löveggel süllyeszthetők el, a torpedó átfut alattuk. A szkúner lehet csapda (rejtett ágyú), a halászbárkán lehet rádió: ha a felszínen meglát, 2 perced van elhallgattatni, különben kísérőt és bombázót hív ránk. A bárka nem ad tonnát.
* **Túlélők:** az általunk elsüllyesztett szkúner vagy bárka helyén mentőcsónak marad. 200 m-en belül, a felszínen, 2 csomó alatt kihallgatjuk az embereit: elárulhatják, mikor és hol jár majd a konvoj, de minden harmadik hazudik.
* **Ultra-jelentések:** a konvojok kb. felénél Málta titkos hírt ad arról, mikor és hol lesz a konvoj („ULTRA: KONVOJ 01:20 032,3° 09 KM”). Csak periszkópmélységben vagy a felszínen vehető. A TAB térképen fehér kereszt jelzi, mellette az idő. Nem mindig pontos.
* **A hold:** a küldetések valódi napjainak holdja süt, naponta kb. 50 perccel később kel. Teliholdnál 6 km-re látunk (holdtalan éjjel 2,5 km-re), de minket is messzebbről látnak. A <kbd>H</kbd> lapon: „HOLD: 91%, 15:42-03:42” (megvilágított rész, kelés, nyugvás).

  | Telihold, 4,6 km | Újhold, 4,6 km | Halászbárka rádióval | Ultra-jel a térképen |
  |---|---|---|---|
  | ![Telihold](docs/img/v111_hu_moon4_full.png) | ![Újhold](docs/img/v111_hu_moon4_new.png) | ![Halászbárka](docs/img/v111_hu_radio.png) | ![Ultra](docs/img/v111_hu_ultra_chart.png) |

* **Sortűz (4):** 1 → 2 → 3 → 4 torpedó, a SPACE ennyit indít 1,4°-os legyezőben (ahány cső töltve van).
* **Olasz tengeralattjárók:** néhány küldetésben (és a 11., 14., 18. küldetés célpontjaként) olasz tengeralattjáró jár: ránk vadászik, két torpedót lő (15 m alá merülve fölöttünk húznak el, a külső nézetben látszanak is), víz alatt csak 2,5 km-en belül hallani, elsüllyeszteni csak a felszínen lehet.
* **Olaj- és roncscsel (5):** 15 m alatt, őrjáratonként 2; a ránk vadászó kísérők nehézségtől függően 75/50/33% eséllyel bedőlnek, és elvonulnak.
* **Vészjavítás (6):** a javítócsapat a legrosszabb szakaszt 60%-ig javítja (2 játékpercenként +1%), ellenséges kísérő 5 km-en belül szünetel; 100%-ig csak a dokk javít.
* **Flottás küldetések és rádió** (a karrier 12., 13., 21., 23., 27., 28., 30., 34. és 35. küldetése): a tengeren vannak a 10. flottilla U-osztályú társhajói, és Máltán vár a Force K (cirkáló + romboló). Rádió csak 14 m-nél sekélyebben működik: <kbd>1</kbd> konvojjelentés (erre fut ki a Force K), <kbd>2</kbd> támadási jel a társaknak, <kbd>3</kbd> helyzetjelentés, <kbd>7</kbd> válasz a legutóbbi üzenetre („VETTEM!”). A rádió kétirányú: a jelentésre Málta és a társ is visszaigazol („MÁLTA: JELENTÉS VÉVE!”, „UPHOLDER: VETTEM, INDULOK!”), a támadási jelre a társ felel; ha egy társ jelenti a konvojt, és a 7-tel válaszolsz („VETTEM, JÖVÜNK, KÖVESSÉTEK!”), megvár, és 5 percenként jelenti a konvoj helyét. A társak jelentik a konvojt, követik és torpedóval támadják, a Force K éjszakai tűzharcot vív, a kísérők feléjük fordulnak. A flotta típusú feladatnál a közösen elsüllyesztett tonna számít. A hadjárat végén a küldetések hosszabbak (60–120 perc), több konvojjal.
* **Tengerfenék és mélységmérő:** a fenék mélysége a térképhez igazodik (a part mentén sekély, padok, nyílt tengeren kb. 180 m), sekély vízben a fenékre lehet ülni. Az **L** a Type 758N mélységmérő papírszalagját mutatja (fenék és saját mélység; a vízszintes tengelyen a megtett út méterben, **T** / **ERASE** nagyít és kicsinyít négy lépésben: 250, 125, 50, 25 m), SPACE be/ki, a **;** bármelyik nézetből be/ki kapcsolja (a műszerfal alsó sorában piros MÉLYSÉGMÉRŐ lámpa); bekapcsolva a kísérők kb. 2,5 km-rel messzebbről hallanak meg. 100 m alatt sérül a hajótest, 150 m alatt összeroppan.
* **Radar (Type 291W):** **Y** a radarnézet, benne **SPACE** az adás be/ki, **U** bármelyik nézetből be/ki; adás közben ég a piros RADAR lámpa, és a kísérők bemérhetnek (karrierben 1943-tól).
* **Aknazárak:** négy aknamező (Szicília előtt 60 m-ig, Lampedusa előtt 25 m-ig, Málta előtt 1942-től 40 m-ig), a térképen piros pontozás. Az aknák mélysége alatt biztonságban vagy, felette minden megtett méter kockázat.
* **Időjárás:** sima tenger, enyhe hullámzás, erős hullámzás, vihar, borús ég, eső, nyugodt időben néha köd. **Küldetés közben is változik**, lépésenként, az üzenetsor kiírja („KITÖRT A VIHAR!”). Változatlan marad a kiképzésben, a karrier első küldetésében, és ha a szabad őrjáratnál te választottad az időjárást. Viharban rövidebb a látótávolság és a hidrofon hallótávolsága, periszkópmélységben dobálnak a hullámok, a felszínen lassabb vagy, repülők nem jönnek. Ködben 2,5 km a látótávolság. A H oldal kiírja az időjárást.
* **Égbolt:** gomolyfelhők (a küldetéstől és az időjárástól függően, viharban borult ég), nappal a nap a valódi járása szerint, éjjel felhőtlen égen a hold (fázisokkal) és a csillagok. A BEÁLLÍTÁSOK ÉGBOLT RAJZA pontjával kikapcsolható, ha gyorsabb játék kell.
* **Kórházhajó:** néha egy kivilágított olasz kórházhajó halad át a körzeten (fehér test, piros keresztek; a térképen piros kereszt). Ha eltalálod, hadbíróság: az őrjárat nem számít, újra kell kezdeni.
* **Időgyorsítás (T):** X1 (a valós idő kétszerese), X4, X8, X16, X32; fontos eseménynél magától visszaáll X1-re.
* **Tűz és füst:** az eltalált hajón hegyes, lobogó lángnyelvek (vörös csúcs, narancs és sárga alj) és sodródó füst, süllyedéskor a víz eloltja a lángokat.
* **Mikor vesznek észre?** A periszkóp habcsíkja a sebességgel nő, a hullámzás elrejti; a felszínen oldalról messzebbről látszunk, mint szemből; a 18 csomónál gyorsabb vagy éppen bombázó romboló rosszul hall. Az esélyek a nehézségi szinttől függnek.
* **Torpedólövés után** könnyű az orr: a hajó lövésenként kb. 1 métert emelkedik (kapcsolható; alapból könnyűn KI).
* **Olajnyom:** az 50% alá sérült gépház vagy nyomástartó test olajat szivárogtat, amelyet nappal a kísérők követhetnek (kapcsolható; alapból csak nehezen BE).
* **Becsült helyzet:** a térkép a számított helyet mutatja, a tévedés percenként nő; helyzetpont a felszínen 3 perc alatt vagy a part közelében (kapcsolható; alapból csak nehezen BE).
* **A torpedó nyoma a vízen:** a torpedó valósághű buboréknyomot húz: a hegye fehér és keskeny, hátrafelé szélesedik, szürkül, foltokra szakad és eltűnik; éjszaka kékesen dereng. Az ellenséges torpedóé ugyanilyen.

  | Röviddel a lövés után | Később | Éjszaka | Keresztben futó torpedó |
  |---|---|---|---|
  | ![Lövés után](docs/img/v335_hu_wake1.png) | ![Később](docs/img/v335_hu_wake2.png) | ![Éjszaka](docs/img/v335_hu_wake3.png) | ![Keresztben](docs/img/v335_hu_wake4.png) |

* **Ki veszi észre a torpedódat?** A kilövést csak az 1200 m-en belüli, lassú kísérő hallhatja meg, a buborékcsíkot nappal 400 m-ről, éjjel 200 m-ről láthatják; az esély a nehézségi szinttel nő. Találat után az 5 km-en belüli kísérők keresnek, de nem tudják, hol vagy.
* **Finom célzás:** a kormány koppintásra 0,1 fokot, a periszkóp és az irányzék egyetlen képpontot lép; a torpedó pontosan az orr irányába fut.
* **Hangok:** viharban és erős hullámzásban 20 m felett hallod a hajón átcsapó hullámokat, viharban a felszínen a szél süvítését is; az aknakábel csikorogva súrolja a hajótestet. Az összes zene és hangeffekt MP3-ban is meghallgatható (`hangok.zip`, `tools/jukebox.py` készíti az emulátorból).
* **Rádiónapló:** a H lap alján az összes rádióüzenet (RÁDIÓ:, MÁLTA:) és a repülőgép-riasztások idővel, a legújabb legfelül, legfeljebb 16; ha nem fér ki, a ▲▼ lapoz. Új küldetésnél kiürül; a játékállással együtt mentődik és visszatöltődik.
* **Felderítő küldetések** (3., 16., 21. és a véletlen felderítés): a konvojt 15 játékpercig 6 km-en belül kell követni, ekkor megy el a jelentés. **Addig tilos támadni:** egy torpedótalálat vagy elsüllyesztett hajó riadóztatja a konvojt, és a küldetés sikertelen. A jelentés után szabad támadni. Az eligazítás, az üzenetsor és a H lap végig kiírja, hol tartasz.
* **Különleges küldetések:** a 15. küldetésben (Ember a vízben) egy lelőtt Beaufort személyzetét kell kimenteni a gumicsónakból, a 33.-ban (Husky) partfelderítőket kell éjjel kajakkal a szicíliai strand elé vinni. A ponton (fehér jel a térképen) a felszínen kell állni néhány percig.
* **Kiképzés:** tizennyolc lecke négy oldalon (a 11–18. a nehezebb helyzeteket és a kikapcsolható nehézségeket gyakoroltatja: menekülés, torpedóirányító, becsült helyzet, parti célpont, térképjelölések nélkül, emelkedés lövéskor, olajnyom, torpedóhibák), mindegyik a feladatot és a billentyűt is kiírja, a H lap a lépés feladatát és tippjét mutatja.
* **Vészjelzés:** találatnál, közeli robbanásnál és veszélyes mélységben megszólal a vészcsengő, villog a piros keret és a RIADÓ lámpa.
* **Az útvonalad visszajátszása:** az értékelés után a térkép visszajátssza az őrjáratot: a megtett út, a torpedóindítások, az elsüllyesztett hajók, a lelőtt gépek, a sérülések, a fő feladat és a bónusz teljesítése. SPACE: tovább, R: újra. Sikertelen küldetés után az R hívja be. A mentés az útvonalat is megőrzi.
* **Torpedóelemzés:** a visszajátszás után egy lap mutatja az utolsó nyolc lövést: a célt, a futás hosszát, a becsapódás szögét, és ha mellément, hány méterrel, az orr előtt vagy a far mögött. Az őrjárat és a karrier találati aránya is látszik, a KALÓZLOBOGÓM is kiírja.
* **Hajófelismerő könyv a kézikönyvben:** a 14. fejezetben minden hajótípus körvonala, ismertetőjegyei, adatai, távolságbecslés a célkereszttel, irányszög, éjszakai sziluettek.
* **Torpedóirányító (8, 9, 0):** a ▼ jel helyett magad is becsülhetsz: a 8 lépteti a mezőket (típus, szög, távolság, sebesség), a 9 és a 0 csökkenti, növeli az értéket. Két jel mutatja, mekkorának kellene látszania a hajónak a beállított távolságon, a horizonton pedig egy kapu, hova kell érnie a célnak a lövéskor. A torpedóelemzés összeveti a becslésedet a valósággal.
* **Parti célpontok:** három vasúti híd Szicília partján és egy üzemanyagtároló Lampedusán (a térképen piros csík), löveggel rombolhatók. Éjjel lőszervonat jár a hidakon: az egyik hegyoldalból jön elő, és a másikban tűnik el. A célpontokat jobbról kétlöveges parti üteg védi. A leomlott híd letört végei között lobogó tűz ég. Nem kötelezők; az értékelésben és a kalózlobogón látszanak.

  | Híd binokulárban | Az utolsó találat | A leomlott híd | A parti üteg |
  |---|---|---|---|
  | ![Híd](docs/img/v98_hu_bridge4.png) | ![Találat](docs/img/v98_hu_boom.png) | ![Leomlott híd](docs/img/v98_hu_down4.png) | ![Parti üteg](docs/img/v98_hu_battery.png) |

* **Vitorlás szkúnerek:** bármelyik küldetésen feltűnhet egy kis vitorlás, a valósághoz hűen többnyire Szicília, Linosa vagy Lampedusa partja mentén. A torpedó átfut alatta, löveggel 3–4 találat süllyeszti el. Némelyik ágyút rejt: 1800 m-en belül leveti az álcát és tüzel.
* **Két kísérő együtt (nehéz fokozaton):** az egyik lassan kering és hallgat, a másik az ő irányítása szerint, ping nélkül támad, aztán cserélnek.
* **Különleges bevetések** (karrier folytatása → különleges bevetések, csak élő karrierrel): hat önálló bevetés négyféle feladattal. **Fényképezés a periszkópon át** (közelről, oldalról, nappal), **aknarakás** a konvoj pontozott útjára, **emberi torpedók** egy szicíliai kikötő ellen, és **kikötői rajtaütés** a háló kapuján át. Az új billentyű az ENTER. Négy saját kitüntetés jár értük a zubbony másik oldalán, és tőrök a kalózlobogón; a karrier küldetéseit nem változtatják meg. A teljesített bevetés sárgán a listában marad, de már nem választható; a sikertelen újra próbálható.
* **Egyenletes mozgás:** a hajók és a repülők minden képkockán haladnak a képen, nem másodpercenként ugranak.
* **Máltai Hírlap:** a karrier és a véletlen küldetés után a sziget lapja a te eredményedről ír, képpel, valódi számokkal.
* **Utánpótlási mérleg:** a karrierben az utolsó négy teljesített küldetés tonnái döntik el, erősödik vagy gyengül-e a következő küldetés kísérete; a mérleg az újság alján látszik.
* **Fenékre ülés:** 15–100 m mély vízben, állva, elárasztott ballaszttal a hajó lefekszik a tengerfenékre, és a kísérők csak a szokásos távolság negyedéről veszik észre, amíg csend van a hajón.
* **Tapasztalt legénység:** a karrierben 5, 12 és 22 teljesített küldetés után a legénység gyorsabban tölt újra és javít, és messzebbről hallja a hajókat (kezdő, gyakorlott, tapasztalt, veterán).
* **Rádió:** jelzi, ha a bónuszfeladat teljesült, és ha a jelentett konvoj elhagyta a körzetet.
* **Elveszett küldetés:** ha elsüllyesztenek, temetési zene és az elsüllyedt hajó képe jön, és a küldetés újrakezdhető. A játéknak ettől nincs vége.
* **Sikeres küldetés:** diadalzene, értékelés, majd a zubbony az új rangjelzéssel és kitüntetésekkel (tengerészkadéttól sorhajókapitányig, 1939–45 Csillagtól a Viktória-keresztig).
* **Bónuszfeladatok és különleges kitüntetések:** 10 karrierküldetésben (5., 7., 9., 12., 17., 20., 23., 27., 30., 33.) a fő feladat után a rádió nem kötelező bónuszfeladatot ad (pl. „BÓNUSZ: SÜLLYESZD EL A KÍSÉRŐT IS!”), a máltai kikötésig, a küldetés időkeretén belül teljesíthető (ha lejár az idő, a bónusz sikertelen, de a már teljesített küldetés sikeres marad); a H lap alja és az értékelés mutatja. Hat kitüntetés csak érte jár (Görög Háborús Kereszt, Lengyel Vitézségi Kereszt, Francia hadikereszt pálmával, Érdemlégió, OBE, DSO harmadszor), szalagjuk és érmük a zubbonyon a rendes szalagok és érmek alatt egy újabb szalag- és éremsorba kerül; a hadinaplóban B jelzi.

## Amiben az Enterprise-t használja ki

* **Nick, soronkénti palettával:** a periszkópkép 32 palettasávra oszlik, mindegyiknek saját palettája van. Így egy 4 színű, 320 pontos képen is folytonos égbolt- és tengerszínátmenet látszik, ami a napszakkal változik (hajnal, nappal, naplemente, éjszaka; 48 paletta). Hajnalban és alkonyatkor a tenger tompa acélkék, nem élénk kék. Víz alatt zöld, foszforfényű szonárképernyő látszik. A robbanásvillanás csak palettacsere.
* **Kerek kémlelőnyílás ingyen:** a periszkópkép soronként külön LPT-bejegyzés (128 db). A bal és jobb margó soronként változik, így a kép lekerekített szélét és a körülötte lévő acélkeretet maga a Nick rajzolja, a processzornak ez nem kerül semmibe.
* **Dupla pufferelés két LPT-vel:** két képpuffer váltja egymást, mindegyikhez saját LPT tartozik. A csere egyetlen portírás (83h) a képváltási megszakításban, ezért nincs villogás, és gyorsabb, mint az első változatban.
* **Előre megrajzolt műszerfal:** a számlapok, szegecsek, csövek és a térképasztal tömörítve (RLE) van a programban. A mutatók és jelek alól a háttér egy tiszta másolatból kerül vissza.
* **Gyors képfrissítés:** nyílt tengeren 50, a kikötőben kb. 42, a hidrofonon kb. 43, hathajós konvojnál 20–24 (128 KB-on 18–19) kép másodpercenként. A műszerek és a feliratok csak akkor rajzolódnak újra, ha változik valami. 128 KB-nál több memóriánál a kiszámolt hajóképek eltárolódnak, és csak átmásolódnak. Forduláskor a hajó orra minden képnél lép egyet. A feliratokból és az állapotsorból csak a megváltozott betűk rajzolódnak újra, csak az a sáv törlődik, ahol hajó vagy part volt, a szárazföld adatai gyorsítótárból jönnek, a hidrofonon csak a csíkok megváltozott része rajzolódik újra, gyors függőleges kitöltéssel.
* **Dave:** sztereó hangok (a pingek és robbanások a forrásuk irányából szólnak), zajcsatornás dízel-, illetve villanymotor-hang, burkológörbés effektek (merülési sziréna, torpedóindítás, robbanások, hajótest-recsegés).
* **128 KB és EXOS:** a program két további része két külön RAM-szegmensben van, és felváltva kerül a 2. lapra (küldetés alatti kód, illetve menük és küldetésképernyők), a képek, szövegek és zenék az adatfájlból töltődnek be, amikor kellenek. A játék saját megszakításkezelővel fut. Mentéskor rövid időre visszaadja a gépet az EXOS-nak, és EXOS-csatornán ír, ezért SD kártyával és lemezzel is működik.
* Saját, ékezetes 8×8-as betűkészlet; a hajók méretezhető, tükrözhető vektoros (sávos) sziluettjei látószög szerint rövidülnek.

## Fordítás mai Linuxon (pl. Manjaro)

Kell hozzá: **git**, **Python 3** a **Pillow** csomaggal, egy C++ fordító és a **sjasmplus** assembler (1.20 vagy újabb; ezzel teszteltem: 1.24.1).

```
# 1. eszközök (Manjaro / Arch)
sudo pacman -S --needed git base-devel python python-pillow

# 2. sjasmplus forrásból (vagy AUR-ból: yay -S sjasmplus-z00m128)
git clone --recursive https://github.com/z00m128/sjasmplus.git
cd sjasmplus && make && sudo make install && cd ..

# 3. a játék fordítása (a forráskönyvtárban)
./build.sh
```

Az eredmény a `build/` könyvtárban:

* `build/thedeep.com` → ezt másold a kártyára **THEDEEP.COM** néven,
* `build/THEDEEP.DAT` → ezt pedig mellé **THEDEEP.DAT** néven.

### Kézikönyvek és puskalapok (PDF)

```
sudo pacman -S --needed chromium python-pillow python-img2pdf python-pypdf python-reportlab   # Chromium/Chrome, Pillow, img2pdf, pypdf, reportlab (vagy: pip install img2pdf pypdf reportlab)
./docs.sh
```

A hat PDF (magyar és angol kézikönyv, puskalap és egylapos „Első őrjárat” útmutató: `THEDEEP_elso_orjarat.pdf` / `THEDEEP_first_patrol.pdf`) a `build/docs/` könyvtárba kerül. A kézikönyvekben a tartalomjegyzék oldalszámos és kattintható, az oldalak alján oldalszám van, és a fejezetek könyvjelzőként is megjelennek (`tools/toc.py`, a `docs.sh` hívja). A reklámplakát (A3, kifutóval) és a kazettaborító (nyomdai és otthoni A4-es változat) magyarul és angolul a `build/docs/promo/` mappába kerül, PNG-ben is (`promo/png/`); ezeket a `tools/promo/` készíti. Ugyanitt van az új poszter is, ugyanabban a méretben és formátumban (`promo/THEDEEP_poszter_uj_HU_A3_kifutoval.pdf`, `promo/png/THEDEEP_poszter_uj_HU.png`, és ugyanez `_EN`), valamint a Facebookra szánt, 4:5 arányú változata (`promo/png/THEDEEP_facebook_poszter_HU.png`, `_EN.png`). Az új poszter fő képe a legutóbbi `./build.sh` nyitóképe, a sarkában a build száma áll. Ha a `python-pypdf` vagy a `python-reportlab` hiányzik, a `docs.sh` szól, és a kézikönyveket tartalomjegyzék-oldalszámok nélkül készíti el. Más helyre: `./docs.sh /út/a/mappához`. Másik böngészővel: `BROWSER=google-chrome ./docs.sh`. A szöveg a `docs/*.html` fájlokban van, a hajórajzokat a `tools/shipsvg.py` készíti (a `docs.sh` ezt is lefuttatja).

### Zenék és hangeffektek MP3-ban

```
bash tools/hangok.sh
```

A játék összes zenéje (7) és hangeffektje (25, köztük a löveglövés becsapódással: mellé és találat, és a repülőgép távol, közel és közeledve) MP3-ba kerül a `hangok/` mappába, és egy `hangok.zip` is készül. Más helyre: `bash tools/hangok.sh /út/a/mappához`. A hangokat a valódi játékkód adja: egy ablak nélküli ep128emu futtatja a játékot, a szkript lejátszatja vele a dallamokat és az effekteket, WAV-ba veszi, majd ffmpeg-gel MP3-at csinál.
Első futáskor a szkript feltelepíti a szükséges csomagokat (pacman, sudo jelszót kér), letölti és lefordítja az ep128emu-t (`~/src/ep128emu`) és a sjasmplus-t (`~/src/sjasmplus`), és letölti a ROM-okat az ep128.hu-ról. Ez pár perc. Utána egy újabb futás kb. 10 másodperc. Csomagtelepítés nélkül: `THEDEEP_NOPKG=1 bash tools/hangok.sh`.

Ha a sjasmplus nincs a PATH-on: `SJASMPLUS=/út/a/sjasmplus ./build.sh`. Debian/Ubuntu alatt az első lépés helyett: `sudo apt install git build-essential python3 python3-pil`.

A forrás felépítése:

* `tools/gen.py` – betűkészlet, magyar és angol szövegek, paletták, LPT, hajósziluettek, táblázatok (`src/gen/`). Meghívja ezeket is:
  * `tools/missions.py` – a 35 karrierküldetés és az eligazítások,
  * `tools/pics.py` – a zubbony, az elsüllyedt hajó és az eligazító tiszt képe,
  * `tools/music.py` – a zenék.
* `tools/land.py` – a szárazföld 64×64-es cellatérképe és a látóhatár-sziluettek adatai (`src/gen/land.inc`).
* `tools/shipsvg.py` – a kézikönyv hajórajzai (`docs/img/ships/`).
* `tools/finale.py` – a hadjárat végi győzelmi zárókép.
* `tools/promo/` – a plakát, a Facebook-poszter és a kazettaborító (a `docs.sh` hívja).
* `tools/panel_gfx.py` – a műszerfal háttérképe, RLE-tömörítve.
* `tools/mkdat.py` – összerakja a `THEDEEP.DAT`-ot.
* `tools/jukebox.py` – emulátorszkriptet ír, amely felveszi a zenéket és a hangeffekteket (WAV); a `tools/hangok.sh` ebből csinál MP3-at.
* `tools/hangok.sh` – minden zene és effekt MP3-ba, egy paranccsal (lásd fent).
* `tools/prof.py`, `tools/prof3.py` – profilozó: az emulátor `bt` mintáiból függvényenkénti időt számol (lásd CLAUDE.md).
* `src/` – Z80 forrás. A 0. és 1. lapon futó rész a COM-ban van, a 2. lapra töltött két bővítés a DAT-ban: `code2` (szimuláció, nézetek, fegyverek, társak, súgó) és `code3` (menük, eligazítás, küldetés vége, finálé). A memóriatérkép és a lapváltás szabályai a `CLAUDE.md`-ben.
* `test/` – fej nélküli ep128emu-futtató (`ephl.cpp`) és tesztszkriptek.

## Fejlesztés Claude-dal

A `CLAUDE.md` minden fejlesztői tudnivalót tartalmaz (fordítás, memóriatérkép, emulátoros tesztek, kézikönyv-szabályok). Ha más is fejlesztene: a git bundle-t és a `CLAUDE.md`-t kell odaadni a Claude-nak.

## Ismert korlátok

* A szárazföld 512 m-es cellákból áll, a partvonal ezért lépcsős, és a tengerfenék mélysége is cellánként (512 m-enként) változik.
* Az időgyorsítás flottás küldetésben kb. 30%-kal lassabb (több hajót számol a gép).
* Valódi Enterprise 128-on is kipróbálva (2026. december 17.): minden rendben működik. A fejlesztés közbeni tesztek ep128emu-ban futnak (EXOS 2.4, 128 KB és 1 MB).
* **Buildszám:** a nyitókép jobb felső sarkában („BUILD 197 1A2B3C4”): a commitok száma és annak a git commitnak a rövid azonosítója, amelyből a program készült (`git show 1A2B3C4`). A `+` jel nem commitolt változást jelez.
