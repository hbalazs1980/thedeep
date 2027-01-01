# THE DEEP – poszter és kazettaborító

Minden kép 300 dpi-s, magyar (HU) és angol (EN) változatban.

## Poszter
* `THEDEEP_poszter_HU_A3_kifutoval.pdf` / `_EN_`: A3 (297 × 420 mm), körben 3 mm kifutóval (a lap mérete 303 × 426 mm). Nyomdának ezt kell leadni. A2-re is felnagyítható, ott kb. 210 dpi lesz.
* `png/THEDEEP_poszter_HU.png`: ugyanez képként (3579 × 5031 px).

## Új poszter (a játék nyitóképével)
* `THEDEEP_poszter_uj_HU_A3_kifutoval.pdf` / `_EN_`, `png/THEDEEP_poszter_uj_HU.png` / `_EN`: ugyanaz a méret, mint az első poszteré (A3, 3 mm kifutóval, 303 × 426 mm, 3579 × 5031 px).
* `png/THEDEEP_facebook_poszter_HU.png` / `_EN.png`: 4:5 arányú kép (2160 × 2700 px) a telefonos hírfolyamhoz.
* Külön: `python3 tools/promo/fbposter.py [mappa]`, más buildszámmal: `BUILDNO=360 python3 tools/promo/fbposter.py`.

## Kazettaborító (J-card)
A méretek egy szabványos kazettatokhoz illenek. Magassága 101,6 mm, öt panelje balról jobbra (külső oldal):
fül 15,9 · gerinc 12,7 · borító 63,5 · 4. panel 63,5 · 5. panel 62 mm, ez összesen 217,6 mm.
A 4. és 5. panel a borító mögé hajtódik be. Az 5. panel 1,5 mm-rel keskenyebb, így befelé hajtva elfér.

* `THEDEEP_kazettaborito_HU_otthoni_A4.pdf`: otthoni nyomtatáshoz. A4 fekvő, vágójelekkel és szaggatott hajtásjelekkel.
  Nyomtasd **100%-os méretben** (ne „oldalhoz igazítva”), kétoldalasan, **a rövid él mentén fordítva**.
  Vágd körbe a sarokjeleknél, majd hajtsd meg a szaggatott jeleknél. Vastagabb (160–200 g-os) papíron a legjobb.
* `THEDEEP_kazettaborito_HU_nyomdai.pdf`: nyomdának. 2 oldal (külső és belső), vágott méret + 3 mm kifutó (223,6 × 107,6 mm).
  A hajtások a vágott széltől mérve, a külső oldalon: 15,9 / 28,6 / 92,1 / 155,6 mm.
* `png/…_kulso.png`, `png/…_belso.png`: a két oldal képként, kifutóval.

## Forrás
`promo-forras.zip`: a Python generátor (`build.py`, `render.py`). Chrome kell hozzá, és a játék repójának hajórajzai, illetve képernyőképei.
