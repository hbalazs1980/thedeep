# unexp.py ram lang state.. : in each state press every key; what changes, does it recover
import sys; from nlib import *
sys.path.insert(0,'/tmp/bot'); from emu import K
ram,lang=int(sys.argv[1]),sys.argv[2]; bad=0
V=['ext_view','bino','gs_on','peri_up','rad_tx','echo_on','zoom','map_scale','time_scale','telegraph','engine','compressor','ballast','planes','tdepth','salvo_n','rp_on','oil_used','reserve','tubes','tubes+1','tubes+2','tubes+3','gun_ammo','mg_rnd','mg_rnd+1','game_mode','title_mode','mis_result','tc_on' ]
ENT=dict(chart=(4,['TAB']),chart12=(12,['TAB']),chart30=(30,['TAB']),H=(4,['H']),K=(4,['K']),D=(4,['D']),L=(4,['L']),chartH=(4,['TAB','H']),chartK=(4,['TAB','K']),chartD=(4,['TAB','D']),chartL=(4,['TAB','L']),pause=(4,['26x']),
 bridge=(4,[]),peri=(12,[]),hydro=(30,[]),radar=(4,['Y']),outside=(4,['V']),bino=(4,['B']),gun=(4,['G']),lewis=(4,['J']),periV=(12,['V']),hydV=(30,['V']),slot=(4,['27']),slot2=(4,['26']))
extra={'F1':'27','F2':'26','F3':'22','F4':'2E'}
keys=dict(K); keys.update(extra); keys.pop('LEFT',0) 
def enter(s):
    d,ks=ENT[s]; stopd(d); 
    for k in ks: e.key(K['ESC'] if k=='26x' else k,90)
def stopd(d):
    clean(e); e.poke('sub_spd',0,0); e.poke('telegraph',1); e.poke('sub_depth',0,d); e.poke('sub_vz',0,0); e.poke('ballast',0 if d<6 else 128); e.poke('planes',0)
def loop():
    a=e.w16('loop_cnt'); e.w(40); return e.w16('loop_cnt')!=a
def mo(): return e.pk2('map_on')[0]
def rec():
    for i in range(8):
        if loop() and not mo() and not e.b('ext_view') and not e.b('gs_on') and not e.b('bino'): return i
        if e.b('title_mode'): return 'menu'
        if not loop(): e.key('ESC',80)
        elif mo(): e.key('TAB',80)
        elif e.b('ext_view') or e.b('bino') or e.b('gs_on'): e.key('ESC' if 0 else 'V',60); e.b('ext_view') and e.key('V',60); e.b('gs_on') and e.key('G',60); e.b('gs_on') and e.key('J',60); e.b('bino') and e.key('B',60)
    return 'STUCK'
e=game(ram,lang,0,'un'+sys.argv[3])
base=None; B0=[e.b(v) for v in V if v in e.SYM]; V=[v for v in V if v in e.SYM]
for s in sys.argv[3:]:
    R=rec(); enter(s); m0=mo(); l0=loop(); b0=[e.b(v) for v in V]; print('==',s,'map',m0,'loop',l0,dict((v,x) for v,x in zip(V,b0) if v in('ext_view','bino','gs_on','peri_up')))
    for n,k in keys.items():
        if rec() in('menu','STUCK'): print('  GONE before',n); break
        for v,x in zip(V,B0):
            if v not in('title_mode','game_mode','mis_result'): e.poke(v,x)
        enter(s); b1=[e.b(v) for v in V]; m1=mo(); e.key(k,70,10); b2=[e.b(v) for v in V]; m2=mo(); lp=loop(); d=['%s %d>%d'%(v,x,y) for v,x,y in zip(V,b1,b2) if x!=y]
        vis='' if m2==0 else ' (chart still open)'; r=rec()
        print('  %-6s map %d>%d loop %d rec %s %s%s'%(n,m1,m2,lp,r,' '.join(d),vis if d else ''),flush=True)
        if r=='menu': e.ng=1; break
