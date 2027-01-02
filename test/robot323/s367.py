import sys; sys.path.insert(0,'/tmp/nv'); from film import *
lang=sys.argv[1]; X=32000; e=game(1024,lang,9,'s367'+lang); noconv(e); clr(e); calm(e); hour(e,12); e.poke('tf_on',0)
def st(rng,hd,z=1): boat(e,X,X,0,12); e.poke('peri_up',1); e.poke('zoom',z); ship(e,0,1,X+5,X-rng,hd)
def snap(n): quiet(e); e.shot(n); import shutil; shutil.copy(e.d+'/%s.png'%n,'/tmp/r/v367_%s_%s.png'%(lang,n))
st(2400,64); e.w(60); e.key('28',60); print('f',e.b('td_f')); 
for _ in range(9): st(2400,64); e.w(40)
snap('type')
e.key('28',60); e.key('28',60); e.poke('td_an',6); e.poke('td_rg',20); st(2000,43); e.w(60); 
for _ in range(6): st(2000,43); e.w(40)
snap('range'); print(e.b('td_f'))
for _ in range(3): 
    if e.b('td_f'): e.key('28',50)
print('f',e.b('td_f'))
# burning ships
st(900,64,0); ship(e,0,2,X+60,X-900,64,0,1,o31=3); e.w(150); quiet(e); e.w(6); snap('burn')
ship(e,0,2,X-120,X-900,64,0,1,o31=3); ship(e,15,8,X+290,X-800,64); e.w(150); snap('hosp'); e.p.kill()
