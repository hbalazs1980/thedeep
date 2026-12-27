# r323z.py : detect_range / rl_fire / dr_min of real.asm run in a Z80 core (pip z80), statistics per difficulty
import z80,sys
B='/tmp/sub/build/'
S={}
for l in open(B+'m.sym'):
    k,v=l.split(': EQU '); S[k]=int(v,16)
M=z80.Z80Machine(); com=open(B+'thedeep.com','rb').read()
M.set_memory_block(0xF0,com); mem=M.memory
def poke(n,*v):
    a=S[n] if isinstance(n,str) else n
    for i,x in enumerate(v): mem[a+i]=x&255
def w(n,v): poke(n,v&255,v>>8&255)
def rw(n): a=S[n]; return mem[a]|mem[a+1]<<8
def call(n,lim=2000000):
    M.sp=0x4F00 if 0 else S['stack_top']; sp=M.sp-2; mem[sp]=0xE0; mem[sp+1]=0; M.sp=sp; M.pc=S[n]
    mem[0xE0]=0x18; mem[0xE1]=0xFE   # jr $
    M.set_breakpoint(0xE0)
    for _ in range(200):
        M.ticks_to_stop=20000; M.run()
        if M.pc==0xE0: return
    raise RuntimeError('no return %X'%M.pc)
IX=0x9000
def setup(diff,**k):
    poke('difficulty',diff); poke('fired_t',0); poke('oil_on',0); poke('dc_q',0); poke('echo_on',0); poke('bt_on',0); poke('sea_state',0); poke('peri_up',0); w('sub_spd',0); w('sub_depth',30<<8); w('cur_vis',12000); poke('tod_idx',20); poke(S['mis_rec']+S['MR_SKILL'],1)
    for i in range(34): mem[IX+i]=0
    w('sub_head',0)
    for a,v in k.items():
        if a[0]=='_': mem[IX+S[a[1:]]]=v
        else: poke(a,*([v] if v<256 else [v&255,v>>8]))
def rng(n=400):
    r={}
    for _ in range(n):
        M.ix=IX; call('detect_range'); r[M.hl]=r.get(M.hl,0)+1
    return {k:round(100*v/n) for k,v in sorted(r.items())}
if __name__=='__main__':
    print('vis',rw('cur_vis'))
    D=(0,1,2)
    T=[('ear 3 kn, escort 10',dict(sub_spd=3*256,_SH_SPD=0)),
       ('ear 3 kn, escort 20 kn',dict(sub_spd=3*256,**{'_SH_SPD+1':20})),
       ('ear 3 kn, escort 26 kn',dict(sub_spd=3*256,**{'_SH_SPD+1':26})),
       ('ear 3 kn after charges',dict(sub_spd=3*256,dc_q=50)),
       ('hunting, 15 kn',dict(sub_spd=3*256,**{'_SH_STATE':S['ST_HUNT'],'_SH_SPD+1':15})),
       ('hunting, 15 kn, charges',dict(sub_spd=3*256,dc_q=9,**{'_SH_STATE':S['ST_HUNT'],'_SH_SPD+1':15}))]
    for kn in (1,3,7):
        for sea in (0,1,2,3): T.append(('periscope %d kn sea %d'%(kn,sea),dict(sub_spd=kn*256,sub_depth=12*256,peri_up=1,sea_state=sea)))
    for b in (0,20,40,64,100,128,200): T.append(('surface brg %d'%b,{'sub_depth':0x300,'_SH_BRG+1':b}))
    T.append(('awash 6 m abeam',{'sub_depth':0x600,'_SH_BRG+1':64})); T.append(('gun flash',dict(fired_t=5,sub_depth=0x300)))
    T.append(('oil, hunting day',dict(sub_spd=0,oil_on=1,_SH_STATE=S['ST_HUNT']))); T.append(('oil, night',dict(oil_on=1,tod_idx=1,_SH_STATE=S['ST_HUNT'])))
    for n,k in T:
        k2={}
        for a,v in k.items():
            if '+' in a: S[a[1:]]=S[a[1:].split('+')[0]]+1
            k2[a]=v
        print('%-28s'%n,[rng2 for rng2 in (setup(d,**k2) or rng() for d in D)])
