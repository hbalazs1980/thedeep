# brf.py lang ram missions : the briefing pages
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
lang,ram=sys.argv[1],int(sys.argv[2]); A=[]
for mn in map(int,sys.argv[3].split(',')):
    e=game(ram,lang,mn,'brf%s%d'%(lang,mn),stop='menu'); e.goto(0); e.key('SPACE',1500)
    for i in range(3):
        shot(e,A); e.key('SPACE',700)
        if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    e.p.kill()
shots(A,'/tmp/dt/brf_%s_%d.png'%(lang,ram))
