import sys; sys.path.insert(0,'/tmp/vv')
from vlib import R
L=open('/tmp/sub/test/vid3m.src').read().split('\n')
s=R()
s.o+=L[0:6]
s.rs('A1').mark('Nyitókép').r(120)
def play(lines):
    for x in lines:
        p=x.split()
        if not p: continue
        if p[0]=='wait': s.r(int(p[1]))
        else: s.o.append(x)
play([x for x in L[6:11] if 'dc_seg' not in x])
# main menu tour: settings
s.mark('Főmenü').r(60)
for _ in range(7): s.rk(39,20)
s.mark('Beállítások').rk(46,120)
for _ in range(4): s.rk(39,25)
s.r(60).rk('1F',60)
for _ in range(2): s.rk(39,20)
s.shot('chk_mm')
s.mark('Játékmód: kiképzés, szabad őrjárat, véletlen küldetés, karrier')
play(L[11:15])         # UJ JATEK
for _ in range(3): s.rk(39,25)
s.rk(46,120).rk('1F',60)
s.mark('Szabad őrjárat beállítása: időjárás, napszak, ellenség, repülők…')
s.shot('chk_mode')
play(L[15:95])
s.re()
s.shot('g0')
# A2: views
s.o.append('pokep 30CBCD 0 0')   # no scouts/bombers in the video's own patrol (Balázs: no bomb hit at the start)
s.w(300).k('33',40)
s.rs('A2').mark('Híd: kilátás a toronyból').r(120)
s.mark('Z / X: körbenézés')
s.o.append('down 06'); s.r(150); s.o.append('up 06'); s.r(40)
s.o.append('down 05'); s.r(150); s.o.append('up 05'); s.r(60)
s.mark('V: külső nézet').rk('04',150).mark('Híd').rk('04',100)
s.mark('TAB: teljes térkép, N: nagyítás').rk('17',150).rk('00',80).rk('00',80).rk('17',250)
s.mark('M: a kis térkép léptéke').rk('40',80).rk('40',80).rk('40',60)
s.mark('H: feladat és tipp').rk('08',200).rk('08',250)
s.mark('K: billentyűk').rk('32',200).rk('32',250)
s.mark('T: időgyorsítás').rk('14',100); [s.rk('14',60) for _ in range(4)]
s.r(60)
s.re()
# A3: dive
s.rs('A3').mark('Merülés: géptávíró, ballaszt, mélységi kormány, időgyorsítás').rk('04',60).rk('11',30).rk('11',30).rk('14',30).rk('14',30)
s.o.append('down 16'); s.r(150); s.o.append('up 16'); s.r(20)
s.o.append('down 39'); s.r(300); s.o.append('up 39')
for i in range(8):
    s.r(100); s.p('peeks sub_depth 2')
    if i==3: s.p('pokes sub_depth+1 70','pokes ballast 128','w16 sub_vz 0')   # in the cut after A3 560: the dive alone rose back to the surface
s.rk('14',30).rk('14',30).rk('14',30).rk('14',30)
s.p('pokes sub_depth+1 70','pokes ballast 128','w16 sub_vz 0','pokes force_full 2','pokes need_pal 1','pokep %X %s'%(0x304000+0x585A-0x4000,' '.join(['BA 46']*16)),'pokes echo_n 16','pokes echo_pos 16','pokes echo_on 1')   # after the card: the sounder tape shows the last minutes at 70 m over a 186 m seabed (Balázs: the tape showed us on the surface): 70 m (the dive alone rose back to the surface in this build)
s.mark('Mélyen: kívülről, aztán a hidrofon: a konvoj hajóit hallja').rk('04',150).rk('04',60).rk('00',100).rk('00',60)
s.mark('L: mélységmérő: a tengerfenék és a mi mélységünk szalagja').rk('34',300).rk('34',200)
s.re()
# A4: attack (vid3m placement + recording)
i0=L.index('wait 2400')+1; GSDONE=False
import os
FIRE=int(os.environ.get('FIRE','100000'))   # A4 frame where SPACE fires (Balázs: fire when the yellow marker is on the line)
nfire=0; nshot=0
s.rs('A4').mark('Torpedótámadás periszkópmélységből a konvoj ellen'); s.seg=None
for x in L[i0:]:
    if x in ('down 46','up 46') and nfire<4: nfire+=1; continue   # no torpedoes before the recording
    if x.startswith('pokes torps+') and nshot==0: continue
    if x.startswith('shot v'):
        if nshot==FIRE: s.o.append('down 46')
        if nshot==FIRE+7: s.o+=['up 46','pokes torps+11 0','pokes torps+23 0','pokes torps+35 0','pokes torps+47 0']
        nshot+=1
    if x.startswith('shot v'): x='shot A4_'+x[6:]
    if x.startswith('wav'): x='wav A4.wav'
    s.o.append(x.replace('w16 sub_head 37376','w16 sub_head 35840'))
    if x=='w16 sub_spd 0': s.o+=['w16 rnd_state 12345','pokes ext_view 0','pokes force_full 2','pokes need_pal 1']   # repeatable convoy moves
    if x=='pokes telegraph 1' and not GSDONE:   # the whole game state at the attack start (saved from a good run): A4 no longer depends on A3
        g=open('/tmp/sub/test/video/a4_gs.bin','rb').read(); r=open('/tmp/sub/test/video/a4_rnd.bin','rb').read()
        s.o.append('pokep %X %s'%(0x304000+0x54CD-0x4000,' '.join('%X'%v for v in g)))
        s.o.append('pokep %X %s'%(0x304000+0x544D-0x4000,' '.join('%X'%v for v in r)))
        s.o+=['pokes ext_view 0','pokes force_full 2','pokes need_pal 1']; GSDONE=True

s.o.append('dump %X 220 shipsb.bin'%(0xC1*0x4000+0x1529)); s.o.append('dump 3054E0 8 subb.bin')
s.rs('A4b').p('pokes ships+171 0','pokes ships+198 190','pokes ships+205 0','pokes ships+232 190','pokes ships+239 0','pokes ships+266 190','w16 peri_rel 63370','pokes ships+112 0','pokes ships+113 0','pokes telegraph 1','w16 sub_spd 0','pokes sub_depth+1 11','pokes ballast 128','w16 sub_vz 0').mark('A torpedótalálat után a teherhajó lángol és lassan elsüllyed').r(1900).re()
s.o.append('dump 3054E0 8 subc.bin')
SX,SY=2846,40688   # our position at A5 (we stop in A4b)
P=[]
def w(o,v): P.append('pokes ships+%d %d'%(o,v))
for base,dx,dy,hd in ((170,253,0,192),(204,-297,66,64)):   # two escorts close by, hunting us
    x,y=SX+dx,SY+dy
    w(base+1,1); w(base+28,0); w(base+17,0); w(base+8,hd); w(base+9,hd)
    w(base+3,x&255); w(base+4,x>>8); w(base+6,y&255); w(base+7,y>>8)
    w(base+13,SX&255); w(base+14,SX>>8); w(base+15,SY&255); w(base+16,SY>>8)
w(239,0); w(266,190)   # the third escort stays away (deaf)
s.rs('A5').mark('Mélységi bombák. 5: olajat és roncsot lökünk ki, hogy azt higgyék, elsüllyedtünk').p(*P).p('pokes sub_depth+1 28','pokes ballast 128','w16 sub_vz 0','pokes ext_view 1','pokes force_full 2','pokes need_pal 1').r(560).p('w16 rnd_state 31337').rk('1C',300).r(900).re()
s.o.append('dump %X %d ships.bin'%(0xC1*0x4000+0x1529,544))
s.o.append('dump 3054E0 8 sub.bin')
s.save('vidA'); s.savecaps('/tmp/vv/capsA.json')
