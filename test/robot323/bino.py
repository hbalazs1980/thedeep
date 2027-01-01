# bino.py ram lang : B from the chart, the outside view, the radar; back again
import sys; from nlib import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,30,'bin'); S=[]; bad=0
def st(): return (e.pk2('map_on')[0],e.b('ext_view'),e.b('bino'),e.b('zoom'))
def ck(n,want):
    global bad; g=st(); ok=g==want; bad+=not ok; print(' ' if ok else 'XX',n,g,want); shot(e,S)
def k(*a):
    for x in a: e.key(x,120 if ram>128 else 500)
clean(e); e.poke('sub_depth',0,4); e.poke('ballast',0); e.w(60)
ck('bridge',(0,0,0,0)); k('B'); ck('B',(0,0,1,1)); k('B'); ck('B again',(0,0,0,0))
k('TAB','B'); ck('chart B',(0,0,1,1)); k('B')
k('V'); ck('V',(0,1,0,0)); k('B'); ck('V B',(0,0,1,1)); k('V'); ck('B V',(0,1,1,1)); k('B'); ck('V B with bino',(0,0,1,1)); k('B'); ck('off',(0,0,0,0))
k('Y'); ck('Y',(0,2,0,0)); k('B'); ck('Y B',(0,0,1,1)); k('Y'); ck('B Y',(0,2,1,1)); k('Y'); ck('Y off',(0,0,1,1)); k('B'); ck('end',(0,0,0,0))
k('TAB','Y'); ck('chart Y',(0,2,0,0)); k('V'); ck('Y V',(0,1,0,0)); k('Y'); ck('V Y',(0,3,0,0)); k('V'); ck('VY V',(0,1,0,0)); k('V'); ck('V off',(0,0,0,0)); k('V'); k('B'); ck('YV B',(0,0,1,1)); k('B'); ck('end2',(0,0,0,0))
shots(S,'/tmp/r/bino%d%s.png'%(ram,lang)); print('bad',bad)
