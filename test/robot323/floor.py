# floor.py ram lang : the bottom in the outside view: depths, clearances, lying on it, running, damage, night (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'floor%d%s'%(ram,lang)); noconv(e); clr(e); calm(e); hour(e,10); S=[]
boat(e,32000,32000,0,40,0,1); e.poke('floor_d',180); e.key('V',10); e.w(60)
def at(d,f,spd=0,tel=1,w=40):
    boat(e,32000,32000,0,d,spd,tel); e.w(12); e.poke('floor_d',f); e.poke('ext_ys_old',0xFE); e.w(w); shot(e,S)
    print(d,f,'by',e.b('ext_by'),'ys',e.b('ext_ys'),'fr',e.b('ext_fr'),'fd',e.b('ext_fd'),flush=True)
quiet(e)
for d,f in ((4,12),(4,30),(10,20),(20,45),(40,66),(40,60),(40,55),(40,52),(40,45),(40,40),(90,95),(90,90),(130,140),(15,15)): at(d,f)
for i in range(3): at(40,46,6,4,30)
at(40,40); e.poke('sec_cond',80,60,40,20,10,30); e.w(20); shot(e,S); e.poke('sec_cond',10,10,10,60,60,10); e.w(20); shot(e,S)
shots(S,'/tmp/r/floor_%d%s.png'%(ram,lang)); e.p.kill()
