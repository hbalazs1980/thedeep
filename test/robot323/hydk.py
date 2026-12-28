# hydk.py ram lang : the dock's distance and bearing in the hydrophone view, chart contacts on / off, back to the bridge (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'hydk%d%s'%(ram,lang)); noconv(e); clr(e); calm(e); hour(e,10); S=[]
def go(x,y,d): 
    boat(e,x,y,0,d,2,2); e.poke('peri_up',0 if d>6 else 1); e.w(150); boat(e,x,y,0,d,2,2); quiet(e); e.w(60)
go(32000,32000,40)
for i,(t,dx,dy) in enumerate(((1,-900,-2500),(3,300,-1500),(2,200,-3000))): ship(e,i,t,32000+dx,32000+dy,64,8)
e.w(150); shot(e,S); e.w(60); shot(e,S); go(8473,57630,25); shot(e,S); go(4500,60650,20); shot(e,S)
go(63000,900,60); shot(e,S); go(63000,900,4); shot(e,S); go(30000,30000,12); e.poke('peri_up',1); e.w(80); shot(e,S)
e.poke('aid_map',0); go(32000,32000,40); shot(e,S); shots(S,'/tmp/r/hydk_%d%s.png'%(ram,lang)); e.p.kill()
