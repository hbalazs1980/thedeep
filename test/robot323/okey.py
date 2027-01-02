# okey.py ram lang [BD=build]: O steps the aiming mark from ship to ship and it stays there (mission 9), at several
# directions of the periscope (a ship dead ahead used to take the mark back: BUILD 367); alone: one ship only
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,8,'okey%s%d'%(lang,ram)); noconv(e); calm(e); S=[]; hour(e,8,25)
X=23*1024+300; Y=(64-40)*1024-200; W=20 if ram>128 else 60; bad=0
L=((1,-1150,-4150,130,8),(2,-300,-4550,130,8),(1,-250,-3900,130,8),(2,-250,-3300,130,8),(3,0,-2950,64,15))
def put(rel,n):
    clr(e); boat(e,X,Y,0,11,0,1); e.poke('peri_up',1); e.poke('peri_rel',0,rel)
    for k,(t,dx,dy,hd,sp) in enumerate(L[:n]): ship(e,k,t,X+dx,Y+dy,hd,sp)
for rel,n in ((252,5),(253,5),(245,5),(0,5),(5,5),(253,1),(245,1)):
    put(rel,n); e.w(W*3); seq=[]
    for i in range(n+2):
        e.c('down 4A'); e.w(8); e.c('up 4A'); e.w(W); v=[]
        for j in range(12): e.w(3); v.append(e.b('aim_sl'))
        m=max(set(v),key=v.count); seq.append(m if v.count(m)>9 else v)  # one odd reading: the loop over the ships was running
        if (rel,n)==(252,5): shot(e,S)
    sl=[16-(x&127) if isinstance(x,int) and x&128 else 'X' for x in seq]
    ok='X' not in sl and len(set(sl))==n and all(sl[i+n]==sl[i] for i in range(2)); bad+=not ok
    print(rel,n,'ships in turn',sl,'ok' if ok else 'BAD',[['%02X'%q for q in x] for x in seq if isinstance(x,list)][:2],flush=True)
shots(S,'/tmp/r/okey%d.png'%ram); print('bad',bad); e.p.kill()
