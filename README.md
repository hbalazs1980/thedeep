# THE DEEP – tengeralattjáró-szimulátor Enterprise 128-ra

Saját fejlesztésű játék, a 80-as évek tengeralattjárós játékainak (pl. a Nautilus) műfajában, de saját grafikával, pályával, szabályokkal, és az Enterprise hardverére szabva.

## Futtatás

* `THEDEEP.COM` – EXOS 5-ös típusú (gépi kódú) program, kb. 28 KB, 128K-s gépen fut.
* SD kártyáról / lemezről IS-BASIC-ből: `LOAD "THEDEEP.COM"`
* Nyelv: a címképernyőn az **L** billentyű vált magyar és angol között. A választás a következő játékra is megmarad, amíg a programot újra nem töltöd. A mentésekbe nem kerül bele.
* Mentés: **F1**, betöltés: **F2** (a címképernyőn is). A mentés a `THEDEEP.SAV` fájlba kerül, az EXOS alapértelmezett eszközére, vagyis oda, ahonnan a játékot betöltötted. Meglévő mentést felülír.
* Emulátorban (ep128emu) is fut. Ha a FILE: eszközről töltöd be, a mentéshez fordítsd így: `./build.sh '-DSAVE_NAME="FILE:THEDEEP.SAV"'`.

## Irányítás

| Billentyű | Funkció |
|---|---|
| ← / → | kormány (amíg nyomod) |
| ↑ / ↓ | mélységi kormány: emelkedés / merülés (sebesség kell hozzá) |
| W / S | ballaszt elárasztása (merülés) / kifúvása sűrített levegővel |
| Q / A | géptávíró: HÁTRA – ÁLLJ – LASSÚ – FÉL – TELJES |
| E | dízel / villanymotor (dízel csak a felszínen, ez tölti az akkut) |
| C | kompresszor (a felszínen tölti a sűrített levegőt) |
| P | periszkóp fel/le (periszkópmélység: legfeljebb 14 m) |
| Z / X, R | periszkóp forgatása, R: vissza előre |
| N | periszkóp nagyítás ×1 / ×4 |
| SPACE | torpedó a periszkóp irányába (víz alatt a hajó orrirányába), legfeljebb 20 m mélyről; felengedéskor indul |
| SPACE + ↑ / ↓ | ballaszt kifúvása / elárasztása (ilyenkor nincs torpedó) |
| M | térkép méretaránya: 3 km / 12 km / teljes körzet |
| L (a címképernyőn) | nyelv: magyar / angol (English) |
| T | időgyorsítás ×1 / ×4 / ×8 (fontos eseménynél visszaáll ×1-re) |
| STOP / ESC | szünet |
| F1 / F2 | mentés / betöltés |

**Joystick:** a beépített botkormány és a két külső joystick (CONTROL 1 és CONTROL 2 aljzat) egyszerre használható. Balra/jobbra: kormány, fel: emelkedés, le: merülés (mélységi kormány). Tűzgombot nyomva tartva fel: ballaszt kifúvása, le: ballaszt elárasztása. A tűzgomb rövid megnyomása: torpedó (a címképernyőn és a játék vége után: indítás). A torpedó a gomb felengedésekor indul. Ugyanez billentyűzetről: SPACE + ↑/↓. A többi funkcióhoz billentyű kell.

## A kabin (játékképernyő)

* **Felül a kémlelőnyílás:** periszkópkép, a felszínen hídnézet. Víz alatt ugyanitt van a zöld szonárképernyő (hidrofon), rajta a hallott hajók függőleges csíkok. A rombolók fényesebbek, a középső jel a saját orrirányod.
* **Mutatós órák** balról jobbra:
  * MÉLYSÉG (0–250 m, 200 m-től piros zóna)
  * CSOMÓ (sebesség)
  * IRÁNY (iránytű, a piros háromszög jelöli az északot)
  * géptávíró (piros nyíl = hátra, 0 = állj, 1–3 = lassú, fél, teljes)

  Az első háromnak a számlapján számláló is van, a géptávíró alatt a parancs neve olvasható.
* **Üvegcsöves szintjelzők:**
  * AKKU, LEVEGŐ (sűrített levegő), OXIGÉN és OLAJ (üzemanyag): pirosra váltanak, ha kevés van belőlük.
  * TANK: a ballaszttartályok töltöttsége.
  * SÉRÜL.: a sérülés mértéke, sok sérülésnél piros.
* **Jelzőlámpák:**
  * TORP: a 4 torpedócső. Sárga: töltve, piros: töltés alatt, sötét: üres. Mellette a tartaléktorpedók száma.
  * DÍZEL / VILL: melyik motor megy.
  * KOMPR: kompresszor.
  * PERI: periszkóp fent.

  A KORM ablak a kormány állását, az IDŐ ablak az időgyorsítást mutatja.
* **Jobbra a térképasztal:**
  * fekete pont és vonal: saját hajó és orrirány
  * zöldesszürke: teherhajók
  * piros: rombolók
  * piros pont: torpedó
  * kis fekete négyzet: kikötő

  Alatta a méretarány látható.

## Játékmenet

* A körzet 32×32 km. Időnként rádióüzenet jelez egy konvojt, irányszöggel. A konvojt teherhajók és tankerek alkotják, rombolók kísérik. A konvojok cikcakkban haladnak, és később egyre nagyobbak.
* A felszínen gyors vagy (dízel), de messziről látnak. Periszkópmélységben felemelt periszkóppal közelebbről vesznek észre. Mélyen csak a hidrofonon hallasz. 80 m alatt (termoklin) fele akkora távolságról fognak be a rombolók szonárjai. A gyors haladás zajos.
* Ha a romboló felfedez, ASDIC-pingeléssel (sztereóban, a romboló irányából hallod) rád vadászik, és mélységi bombákat dob. Ezek a beállított mélységben robbannak. Kitérés: irányváltás, mélységváltás, termoklin alá bukás.
* 200 m alatt recseg a hajótest és sérül. 50% sérülés felett szivárog a víz (nő a ballaszt), 60% felett felére esik a sebesség, 100%-nál elsüllyedsz.
* Az oxigén csak víz alatt fogy, a felszínen pótlódik. Az akku villanymotorral fogy, dízellel töltődik.
* Utánpótlás: a délnyugati sarokban lévő kikötőben (a térképen kis négyzet). Állj meg a felszínen 900 m-en belül: torpedó, üzemanyag, akku, levegő, javítás.
* A torpedók 40 csomóval futnak, 6 km-es hatótávval. Kb. 10%-uk nem robban. 4 orrcső van, 8 tartalék torpedó, újratöltés: 3 perc játékidő.

## Amiben az Enterprise-t használja ki

* **Nick, soronkénti palettával:** a periszkópkép 32 palettasávra oszlik, mindegyiknek saját palettája van. Így egy 4 színű, 320 pontos képen is folytonos égbolt- és tengerszínátmenet látszik, ami a napszakkal változik (hajnal, nappal, naplemente, éjszaka; 48 paletta). Víz alatt zöld, foszforfényű szonárképernyő látszik. A robbanásvillanás csak palettacsere.
* **Kerek kémlelőnyílás ingyen:** a periszkópkép soronként külön LPT-bejegyzés (128 db). A bal és jobb margó soronként változik, így a kép lekerekített szélét és a körülötte lévő acélkeretet maga a Nick rajzolja, a processzornak ez nem kerül semmibe.
* **Dupla pufferelés két LPT-vel:** két képpuffer váltja egymást, mindegyikhez saját LPT tartozik. A csere egyetlen portírás (83h) a képváltási megszakításban, ezért nincs villogás, és gyorsabb, mint az első változatban.
* **Előre megrajzolt műszerfal:** a számlapok, szegecsek, csövek és a térképasztal tömörítve (RLE) van a programban. A mutatók és jelek alól a háttér egy tiszta másolatból kerül vissza.
* **Dave:** sztereó hangok (a pingek és robbanások a forrásuk irányából szólnak), zajcsatornás dízel-, illetve villanymotor-hang, burkológörbés effektek (merülési sziréna, torpedóindítás, robbanások, hajótest-recsegés).
* **128K és EXOS:** a játék saját megszakításkezelővel fut. Mentéskor rövid időre visszaadja a gépet az EXOS-nak, és EXOS-csatornán ír, ezért SD kártyával és lemezzel is működik.
* Saját, ékezetes 8×8-as betűkészlet; a hajók méretezhető, tükrözhető vektoros (sávos) sziluettjei látószög szerint rövidülnek.

## Fordítás

Szükséges: Python 3 + Pillow, [sjasmplus](https://github.com/z00m128/sjasmplus).

```
./build.sh                # -> build/thedeep.com
```

* `tools/gen.py` – betűkészlet, magyar és angol szövegek, színpaletták, LPT, hajósziluettek, táblázatok generálása (`src/gen/`)
* `tools/panel_gfx.py` – a műszerfal háttérképe (számlapok, csövek, lámpák, térképasztal), RLE-tömörítve
* `src/` – Z80 forrás (main, video, text, math, sound, view, panel, sim, ships, game, vars)
* `test/` – fej nélküli ep128emu-futtató (`ephl.cpp`, az ep128emu könyvtáraihoz linkelve) és tesztszkriptek (képernyőkép, billentyűleütés, memória-írás, WAV-felvétel)

## Ismert korlátok (első változat)

* Nincs kilépés BASIC-be (reset).
* A térkép a látott vagy hallott hajókat mutatja, szárazföld és sekély víz nincs.
* Valódi gépen nincs kipróbálva, csak ep128emu-ban (EXOS 2.4, 128K). A mentést a FILE: eszközzel teszteltem.
