# hred.py ram lang : the hospital ship before the hills (no red land) and before the open sea (red crosses)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,30,'hred'); S=[]
def red(): return e.peek('hp_cur',4)
noconv(e); calm(e); clr(e)
for h in (8,23):
    hour(e,h)
    for brg,rng in ((333,2600),(333,900),(60,1200),(150,900)):
        clr(e); calm(e); x,y=21500,31200; boat(e,x,y); hd=int(brg*256/360); e.poke('sub_head',0,hd)
        ship(e,15,8,int(x+math.sin(math.radians(brg))*rng),int(y-math.cos(math.radians(brg))*rng),(hd+64)&255)
        for z in (0,1):
            if z: e.key('B',60)
            quiet(e); clean(e); e.w(30); shot(e,S); print(h,brg,rng,z,'red bands',red(),flush=True)
        e.key('B',60)
shots(S,'/tmp/r/hred%d%s.png'%(ram,lang))
