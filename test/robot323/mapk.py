# mapk.py ram lang keys... : what each key does on the open TAB chart (mission 0-based 30, periscope depth 4 m)
import sys,os; from nlib import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,30,'mk'+os.environ.get('T','0')); L=sys.argv[3:]
e.SYM['KU']=0
V=[v for v in 'ext_view bino zoom gs_on rad_tx echo_on torps tb_n gun_ammo peri_rel peri_up telegraph engine compressor time_scale map_scale'.split() if v in e.SYM]
def st(): d={v:e.b(v) for v in V}; d['map']=e.pk2('map_on')[0]; return d
def k(x): e.key(x,160 if ram>128 else 600)
clean(e); e.poke('sub_depth',0,4); e.poke('ballast',0); e.poke('time_scale',0); e.w(60)
for x in L:
    sh='+' in x; pre,x=(x.split('+') if sh else (None,x))
    if sh: k(pre)
    if not e.pk2('map_on')[0]: k('TAB')
    a=st(); e.key(x,160 if ram>128 else 600); b=st()
    print('%-8s'%((pre+'+' if sh else '')+x),'chart' if a['map'] else 'NO CHART',{v:(a[v],b[v]) for v in a if a[v]!=b[v]},flush=True)
    for v in ('ext_view','bino','zoom','gs_on','rad_tx','echo_on'): e.poke(v,0)
    e.poke('sub_depth',0,4); e.w(300 if x=='SPACE' else 20)
