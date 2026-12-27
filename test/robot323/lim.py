# lim.py mode lang : time limit; ok = objective done, then past the limit, then docked; no = past the limit with the objective open
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
def mins():
    for i in range(2):
        a=e.b('clk_min')
        for k in range(600):
            e.w(10)
            if e.b('clk_min')!=a or e.b('mis_result'): break
X=32000; PX=int(__import__('re').search(r'^PORT_X.*0x(\w+)',open('/tmp/sub/build/m.sym').read(),8).group(1),16); PY=int(__import__('re').search(r'^PORT_Y.*0x(\w+)',open('/tmp/sub/build/m.sym').read(),8).group(1),16); S=[]; m,l=sys.argv[1:3]; e=game(1024,l,3,'li'+m+l); noconv(e); clr(e); calm(e); hour(e,12); boat(e,X,X,0,0)
lim=e.b('mis_rec+%d'%e.SYM.get('MR_LIMIT',0)) if 'MR_LIMIT' in e.SYM else '?'
e.poke('mis_elapsed',0,0); e.poke('mis_state',0); e.w(300); e.key('H',40); shot(e,S); e.key('H',40)
r0=(e.b('mis_state'),e.b('mis_result'))
if m in('ok','bo','bd'): e.poke('mis_state',1)
if m=='bo': e.poke('bn_st',0x41)
if m=='bd': e.poke('bn_st',0x61); e.poke('kills+%d'%e.SYM['T_DESTROYER'],1)
if m[0]=='b': e.key('H',40); shot(e,S); e.key('H',40)
e.poke('mis_elapsed',0x60,0x20); mins(); r1=(e.b('mis_state'),e.b('mis_result'))
if m!='no':
    if m=='bo': shot(e,S)
    print('bn_st %x'%e.b('bn_st'))
    e.key('H',40); shot(e,S); e.key('H',40); mins(); r1+=(e.b('mis_result'),); e.poke('docked',1); mins()
if m!="no":
    e.poke("docked",0)
    for k in range(60):
        pos(e,PX,PY); e.poke("sub_spd",0,0); e.w(20)
        if e.b("mis_result"): break
e.w(300); shot(e,S); print(m,l,lim,r0,r1,e.b('mis_result')); shots(S,'/tmp/r/li_%s%s.png'%(m,l)); e.p.kill()
