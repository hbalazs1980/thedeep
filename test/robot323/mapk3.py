# mapk3.py op ram lang : special operation op (0 and 2 photographs, 1 mines, 3 and 5 divers, 4 raid): pages, chart, keys on the chart change nothing in its record but the clocks
import sys; from spl import *
op,ram,lang=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3]; e=sp(op,ram,lang,{2:(0,),4:(1,0,2,3,5),5:(3,)}.get(op,()),name='mapk3'); W=200 if ram>128 else 700
n=lambda:(e.peek('ships+%d'%(14*34),68),e.b('th_n')); e.w(100); bad=0; e.poke('time_scale',0)
for ks in ('wait','TAB','ENTER','SPACE','ENTER','TAB','H','ESC','K','ESC','L','ESC','D','ESC','TAB','G','G'):
    a=n(); e.w(W) if ks=='wait' else e.key(ks,W); b=n(); d=[(i,x,y) for i,(x,y) in enumerate(zip(a[0],b[0])) if x!=y]
    print(ks,d,a[1],b[1],e.pk2('map_on')); bad+=len([1 for i,x,y in d if i>=5])+(a[1]!=b[1])
print('bad',bad,e.b('title_mode'))
