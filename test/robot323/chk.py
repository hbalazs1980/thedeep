# chk.py ram lang : the TAB chart after many small redraws = the chart drawn anew (nothing left behind, nothing missing)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import numpy as np; from PIL import Image
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,30,'chk'); noconv(e); calm(e); clr(e); hour(e,8); S=[]; bad=0
x,y=21500,29500; boat(e,x,y,10,4,11,3); e.poke('telegraph',3)
ship(e,15,8,x-3000,y-2600,200,12); ship(e,0,1,x+2500,y-5000,64,8); ship(e,1,2,x+6000,y-4500,64,10); ship(e,2,5,x+3000,y+3000,20,6); e.poke('air_st',0) if 0 else None
def im():
    e.c('shot f.ppm'); b=open(e.d+'/f.ppm','rb').read(); return np.frombuffer(b[-768*600*3:],np.uint8).reshape(600,768,3)[136:520,64:460]
e.key('TAB',150); e.poke('ul_h',0x88); e.poke('ul_x',110); e.poke('ul_y',80)
D=[]
for z in range(4):
    for w in (4,2,3):
        e.poke('time_scale',w); e.w(420); e.poke('time_scale',0); e.poke('sub_spd',0,0)
        if w==3: e.poke('ships+%d'%(15*34),0)
        [e.poke('ships+%d'%(34*i+10),0,0) for i in range(16)]; e.w(130); a=im(); shot(e,S) if w==2 else 0
        k=150 if z else 90
        [e.poke('ships+%d'%(34*i+10),0,0) for i in range(16)]; e.poke('sub_spd',0,0)
        for q in 'MN': e.key(q,k)
        L=set()
        for _ in range(12): e.w(9); L.add(e.b('loop_cnt'))
        if len(L)<2:
            for _ in range(6): e.w(2); print('STUCK',e.peek('clk_min',2),e.c('bt'),flush=True)
            print('pal',bytes(e.peek('pal_buf',64)).hex(),'ov',e.b('game_over'),e.c('regs')[1]); break
        e.w(70); b=im(); d=(a!=b).any(2); n=int(d.sum()); yy,xx=np.nonzero(d); print(z,w,'different',n,(yy.min(),yy.max(),xx.min(),xx.max()) if n else ''); D.append((n,a,b)); bad+=n>150
        e.poke('sub_spd',0,8)
    ship(e,15,8,x-3000,y-2600,200,12); e.key('M',150)
shots(S,'/tmp/r/chk%d.png'%ram); print('bad',bad)

D.sort(key=lambda t:-t[0]); im=Image.new('RGB',(1188,1152))
for i,(n,a,b) in enumerate(D[:3]):
    im.paste(Image.fromarray(a),(0,i*384)); im.paste(Image.fromarray(b),(396,i*384)); im.paste(Image.fromarray(((a!=b).any(2)*255).astype(np.uint8)),(792,i*384))
im.save('/tmp/r/chkd%d.png'%ram)
