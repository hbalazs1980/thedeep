# kfix.py: REDEFINE KEYS refuses the fixed keys (4, 0, O, I, ERASE), takes K1 and a letter
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
e=game(1024,'hu',None,'kfix',stop='menu'); e.goto(2); e.key('SPACE',300); A=[]
for i in range(int(sys.argv[1])): e.key('DOWN',60)
e.key('SPACE',400); shot(e,A); B=lambda:e.peek('key_bind',34); a=B()
e.key('SPACE',200)
for k in ('1B','24','2C','4A','48','2E','18','1A','1C','28','2A'): e.key(k,60); d=[i for i,(x,y) in enumerate(zip(a,B())) if x!=y]; print(k,'changed' if d else 'refused',d); a=B()
shot(e,A); e.key('32',100); print('letter K',[i for i,(x,y) in enumerate(zip(a,B())) if x!=y]); shot(e,A); shots(A,'/tmp/dt/x.png'); e.p.kill()
