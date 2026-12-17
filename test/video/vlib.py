import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
class R(S):
    def __init__(s,lang='hu'): S.__init__(s,lang); s.seg=None; s.caps=[]
    def mark(s,t): s.caps.append((s.seg,s.n,t)); return s
    def rs(s,name): s.seg=name; s.n=0; s.o.append('clearaudio'); return s
    def r(s,n):
        for _ in range(max(1,n//2)): s.o+=['wait 2','shot %s_%04d.ppm'%(s.seg,s.n)]; s.n+=1
        return s
    def rk(s,c,after=30,hold=14):
        s.o.append('down %s'%c); s.r(hold); s.o.append('up %s'%c); s.r(after); return s
    def savecaps(s,f):
        import json; json.dump(s.caps,open(f,'w'))
    def re(s): s.o.append('wav %s.wav'%s.seg); s.seg=None; return s
