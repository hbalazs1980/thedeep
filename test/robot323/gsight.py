# gsight.py ram lang : gun sights with B, V, Y, TAB in between
import sys,os; from nlib import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,30,'gsi'+os.environ.get('T','0')); S=[]
def st(): return dict(map=e.pk2('map_on')[0],ext=e.b('ext_view'),bino=e.b('bino'),zoom=e.b('zoom'),gs=e.b('gs_on'),dep=e.w16('sub_depth')//256)
def k(x): e.key(x,140 if ram>128 else 500)
clean(e); e.poke('sub_depth',0,int(os.environ.get('DP','4'))); e.poke('ballast',int(os.environ.get('BL','0'))); e.w(60)
def reset():
    for n in ('ext_view','bino','zoom','gs_on'): e.poke(n,0)
    if e.pk2('map_on')[0]: k('TAB')
    e.w(40)
L=('G','J','G G','J J','G J','J G','G B','J B','G B B','G B G','B G','B G G','B G B','G V','G V G','G V J','G V B','G Y','G Y G','G TAB','G TAB G','G TAB J','J TAB G','J TAB J','G TAB B','G TAB TAB','TAB G','TAB J','V G','Y G','N G','N G G','G N')
if len(sys.argv)>3: L=sys.argv[3].split(',')
for seq in L:
    reset()
    for x in seq.split(): k(x)
    print('%-10s'%seq,st(),flush=True)
    if seq=='V G' and os.environ.get('X'):
        e.shot('x'); print('dep',e.b('sub_depth+1') if 0 else e.w16('sub_depth')/256,'over',e.b('game_over'),'loop',e.w16('loop_cnt'),'tut',e.b('tut_step'),'bal',e.b('ballast'),'hr',e.b('clk_hour'))
        for _ in range(3): e.w(300); print(st(),e.w16('sub_depth')/256,e.w16('loop_cnt'))
        e.shot('y'); k('G'); print(st()); e.shot('z'); break
