# war.py mn lang ram : what the radio, the task line and the orders call the ships of career mission mn (0-based)
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
mn,lang,ram=int(sys.argv[1]),sys.argv[2],int(sys.argv[3]); A=[]
e=game(ram,lang,mn,'war%d'%mn,stop='menu'); W=e.W
T=('m_convoy','p_srch','r_cont','m_rnone')
def rd(): return [bytes(e.peek(t,33)).split(b'\0')[0] for t in T]
def pr(n): print(n,e.b('rn_txt'),[len(x) for x in rd()],rd()[1],flush=True)
pr('menu'); D=rd()
e.goto(0); e.key('SPACE',1500)
for i in range(12):
    if e.b('title_mode')==0 and e.b('mus_tune')==e.SYM['tune_buf']&255: break
    shot(e,A); e.key('SPACE',900)
e.w(300+W*3); pr('game'); a=rd()
e.poke('conv_wait',2,0); e.w(150+W*2); shot(e,A); pr('spawned'); print('ships',[e.b('ships+%d'%(34*k)) for k in range(10)])
e.key('H',W+100); shot(e,A); e.key('H',W+100)
e.key('27',400+W*3); e.key('SPACE',900+W*4)
e.poke('p_srch',65,65,0); e.poke('m_convoy',65,0)
e.key('26',400+W*3); shot(e,A); e.key('SPACE',1500+W*5); e.w(100); pr('loaded'); print('SAME' if rd()==a else 'XX differ','DEFAULT' if a==D else 'changed'); shot(e,A)
e.key('1',60); shot(e,A)
shots(A,'/tmp/dt/war%d%s.png'%(mn,lang)); e.p.kill()
