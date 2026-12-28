# echz.py ram lang : the zoom of the depth sounder page (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *; K['ERASE']='2E'
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'echz%d%s'%(ram,lang)); noconv(e); clr(e); calm(e); hour(e,10); S=[]
n=100; b=[]
for i in range(n): b+=[int(70-20*math.sin(i/25)+(i%5==0)), int(20+i*0.25)]
boat(e,32000,32000,0,45,0,1); e.poke('echo_buf',*b[:128]); e.poke('echo_buf+128',*b[128:]); e.poke('echo_n',n); e.poke('echo_pos',n); e.poke('echo_on',1); e.poke('floor_d',b[-2])
def z(): return e.b('ech_z')
e.key('L',60); shot(e,S)
for i in range(4): e.key('T',30); print('T',z(),end=' '); (i<3 and shot(e,S))
for i in range(4): e.key('ERASE',30); print('E',z(),end=' ')
shot(e,S); e.key('T',30); e.key('SPACE',30); shot(e,S); e.key('T',30); shot(e,S); e.key('ESC',80); shot(e,S)
b[-2]=170; boat(e,32000,32000,0,150,0,1); e.poke('echo_buf+198',170,150); e.poke('sub_depth',0,150); e.key('L',60); print('kept',z()); shot(e,S); e.key('ESC',60)
e.poke('echo_n',0); e.key('L',60); e.key('T',30); shot(e,S)
print(); shots(S,'/tmp/r/echz_%d%s.png'%(ram,lang)); e.p.kill()
