# pf.py new|<build dir> scen.. : loops/500 frames and, for new, a profile per scenario (-p)
import sys,re,bisect,collections,shutil,os
ver=sys.argv[1]; pr='-p' in sys.argv; sc=[a for a in sys.argv[2:] if a!='-p']
bd='/tmp/sub/build/' if ver=='new' else ver+'/build/'
sys.path.insert(0,'/tmp/sub/test/doc'); sys.path.insert(0,'/tmp/bot'); sys.argv=['x','hu','none']
import emu; SYM=emu.SYM; _i=emu.Emu.__init__
def ini(s,out,l='hu',r=None):
    c=shutil.copy; shutil.copy=lambda a,b:c(a.replace('/tmp/sub/build/',bd),b); _i(s,out,l,1024); shutil.copy=c
    for x in open(bd+'m.sym'):
        m=re.match(r'([\w.]+): EQU 0x([0-9A-F]+)',x)
        if m: SYM[m.group(1)]=int(m.group(2),16)
emu.Emu.__init__=ini
def boot(s):
    s.c('wait 700','type              load "file:thedeep.com"|','wait 1500'); s.key('SPACE',150); s.w(300)
emu.Emu.boot=boot
import gen62 as g
L=[];cur='lo'
if pr:
    for l in open(bd+'m.lst',errors='replace'):
        m=re.match(r'\s*\d+\+*\s+([0-9A-F]{4})\s(?:[0-9A-F ]{0,24})?\s*([A-Za-z_][\w]*):',l)
        if m:
            n=m[2]
            if n in('code2','code3','airc','subc','subd','subp','subq','subr','subt','subu','tourc','logc','carc','dmgc'): cur=n
            L.append((cur,int(m[1],16),n))
T={}
for s,a,n in L: T.setdefault(s,[]).append((a,n))
for s in T: T[s].sort()
def name(sec,a):
    t=T.get(sec); 
    if not t: return sec
    i=bisect.bisect_right([x[0] for x in t],a)-1; return t[i][1] if i>=0 else sec
def rep(fn,sx,sy,k=22):
    ex=collections.Counter(); inc=collections.Counter(); N=0
    mem={}
    def nm(pg,a):
        key=(pg,a)
        if key in mem: return mem[key]
        if a<0x8000: r=name('lo',a)
        elif a<0xC000:
            if pg==sx: r=name('code2',a)
            elif pg==sy: r=name('airc',a) if 0x8456<=a<0x8A44 else name('code3',a)
            else: r='pg%02X'%pg
        else: r='p3:%X'%(a>>8)
        mem[key]=r; return r
    for l in open(fn):
        p=l.split(); pg=int(p[0],16); n=int(p[8]); N+=n; f=nm(pg,int(p[1],16)); ex[f]+=n
        for w in {nm(pg,int(x,16)) for x in p[2:8]}|{f}: inc[w]+=n
    print('   excl:',', '.join('%s %.1f'%(a,100*b/N) for a,b in ex.most_common(k)))
    print('   incl:',', '.join('%s %.0f'%(a,100*b/N) for a,b in inc.most_common(k+8)),flush=True)
e,d=g.start('PF%d'%os.getpid(),5,2,1,0x0190,9,[])
for _ in range(4): e.key('UP',30)
e.key('SPACE',700)
for _ in range(9):
    if not e.b('title_mode'): break
    e.key('SPACE',800)
e.w(400)
def P(x,y,h,hr=10,sea=0,fog=0,rel=0,dep=4,zoom=0,ts=0,ships=()):
    hd=int(h/360*65536); e.poke('sub_x',x&255,x>>8); e.poke('sub_y',y&255,y>>8); e.poke('sub_head',hd&255,hd>>8); e.poke('clk_hour',hr); e.poke('conv_wait',0,0); e.poke('sub_spd',0,0); e.poke('sea_state',sea); e.poke('fog',fog); e.poke('peri_rel',0,rel)
    e.poke('sub_depth',0,dep); e.poke('peri_up',1); e.poke('ballast',128 if dep>4 else 0); e.poke('sub_vz',0,0); e.poke('telegraph',3); e.poke('zoom',zoom); e.poke('time_scale',ts); e.poke('game_over',0); e.poke('damage',0)
    e.poke('sec_cond',*[100]*6); e.poke('air_st',0) if 'air_st' in SYM else None
    for i in range(16): e.poke('ships+%d'%(i*34),0)
    for i,(t,dx,dy) in enumerate(ships):
        xx=x+dx; yy=y+dy; b='ships+%d'
        e.poke(b%(i*34),t); e.poke(b%(i*34+1),0); e.poke(b%(i*34+12),0); e.poke(b%(i*34+3),xx&255,xx>>8); e.poke(b%(i*34+6),yy&255,yy>>8); e.poke(b%(i*34+8),64); e.poke(b%(i*34+10),0,0); e.poke(b%(i*34+27),200)
    e.w(60)
CV=((1,-500,-1300),(2,0,-1100),(1,500,-1400),(3,-900,-2000),(4,900,-2100),(1,200,-2600))
SC=dict(sea=dict(),bcoast=dict(p=(8473,57630,299)),bcoastn=dict(p=(8473,57630,299),hr=2),dock=dict(p=(4240,60704,60)),dockn=dict(p=(4240,60704,60),hr=2),sicily=dict(p=(12000,16000,0)),
 conv=dict(ships=CV),convn=dict(ships=CV,hr=2),storm=dict(ships=CV,sea=3),rain=dict(ships=CV,sea=2,fog=3),
 peri=dict(dep=11,ships=CV),peri4=dict(dep=12,ships=CV,zoom=1),peris=dict(dep=12,ships=CV,sea=3),hydro=dict(dep=40,ships=CV),hydro0=dict(dep=40),
 warp8=dict(ships=CV,dep=40,ts=3),tab=dict(ships=CV,key='TAB'),tabc=dict(p=(8473,57630,299),key='TAB'),ext=dict(dep=40,ev=1),extb=dict(dep=40,ev=1,fl=40),extc=dict(dep=4,ev=1,fl=10))
def TW(tw):              # four torpedoes running away from us, set back every 100 frames
    for q in range(5):
        for i in range(tw):
            x=32000+15*i; y=31850-10*i; R=4570-160; e.poke('torps+%d'%(12*i+2),0,x&255,x>>8,0,y&255,y>>8,i,R&255,R>>8,0); e.poke('torps+%d'%(12*i),1)
        e.w(100)
SC.update({'t4_'+n:dict(SC[n],tw=4) for n in ('sea','conv','peri4','storm')})
SC.update({'tw_'+n:dict(SC[n],tw=1) for n in ('sea','conv','peri4','storm')})
for n in sc or SC:
    k=dict(SC[n]); tw=k.pop('tw',0); p=k.pop('p',(32000,32000,0)); key=k.pop('key',None); ev=k.pop('ev',0); fl=k.pop('fl',0); P(*p,**k); e.poke('ext_view',ev); e.poke('need_pal',1); e.poke('ext_ys_old',0xFE); fl and e.poke('floor_d',fl)
    if key: e.key(key,150)
    a=e.w16('loop_cnt'); TW(tw); b=e.w16('loop_cnt'); print(n,(b-a)&65535,'depth',e.b('sub_depth+1'),flush=True)
    if pr:
        e.shot('s'); shutil.copy(d+'/s.png','/tmp/dt/pf_%s.png'%n)
        r=e.c('profs 100 pf.txt'); f=d+'/pf.txt'
        rep(f,e.b('seg_x'),e.b('seg_y'))
    if key: e.key(key,150)
e.p.kill()
