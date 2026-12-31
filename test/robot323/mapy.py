import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
K=sys.argv[2]; sys.path.insert(0,'/tmp/bot'); from emu import K as emuK; e=game(1024,'hu',None,'mapx'+sys.argv[1],stop='menu'); W=e.W
e.goto(0); e.key('SPACE',400); 
for _ in range(2): e.key('DOWN',60)
e.key('SPACE',900+W)
for i in range(10):
    if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    e.key('SPACE',900+W)
e.w(200); bad=[]; M=0; n=int(sys.argv[3])
for i in range(n):
    e.key('TAB',150)
    if not e.pk2('map_on')[0]: e.key('TAB',150)
    e.w(i*3%50); L=[]
    e.c('down '+emuK.get(K,K))
    for q in range(40):
        if q==14: e.c('up '+emuK.get(K,K))
        e.w(1); L.append((q,e.w16('loop_cnt'),[x for x in e.peek('kbd',10) if x!=255],[x for x in e.peek('klatch',11)if x],[x for x in e.peek('kpress',10) if x],e.b('kbd_busy'),e.b('cur_p2'),e.pk2('map_on')[0],e.pc()[:14]))
    e.w(60)
    if e.pk2('map_on')[0]: bad.append(i*3%50); print(*L,sep='\n')
    if e.pk2('map_on')[0]: e.key('TAB',100)
# longest loop while the chart is open
e.key('TAB',150) if not e.pk2('map_on')[0] else 0; l=e.w16('loop_cnt'); c=0
for _ in range(200):
    e.w(1); c+=1; q=e.w16('loop_cnt')
    if q!=l: M=max(M,c); c=0; l=q
print(K,'lost',len(bad),'of',n,bad,'longest loop',M)
