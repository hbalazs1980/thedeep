# mapk2.py ram lang : mine laying: ENTER on the chart must not lay a mine (op 1), in the patrol view it must
import sys; from spl import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=sp(1,ram,lang,(),name='mapk2'); W=200 if ram>128 else 700
n=lambda:e.peek('ships+%d'%(14*34),20)
e.poke('sub_depth',0,14); e.poke('ballast',128); e.w(100)
sn=lambda:(e.b('ships+%d'%(14*34+SN)),e.b('ships+%d'%(14*34+CD)))
import re
t=open('/tmp/sub/src/spcom.asm').read()+open('/tmp/sub/src/vars.asm').read()+''.join(open('/tmp/sub/src/'+f).read() for f in ('spchar.asm','spfoto.asm','spmine.asm'))
SN,CD=[int(re.search(r'^%s\s+equ\s+(\d+)'%x,t,re.M)[1]) for x in ('S_N','S_CD')]
print('start',sn()); e.w(300); print('wait',sn()); e.key('TAB',W); print('TAB',sn(),e.pk2('map_on'))
for i in range(3): e.key('ENTER',W); print('chart ENTER',sn())
e.key('TAB',W); print('closed',sn())
for i in range(40):
    if sn()[1]==0: break
    e.w(100)
a=sn()[0]; e.key('ENTER',W); print('view ENTER',a,sn()); print('bad',int(sn()[0]!=a+1))
