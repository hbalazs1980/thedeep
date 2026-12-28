# mapm.py ram lang : radio messages below the key row of the TAB chart (BUILD 333)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'mapm%d%s'%(ram,lang)); clr(e); calm(e); boat(e,20000,40000,0,4); hour(e,12); e.poke('conv_wait',0,0); e.w(700); boat(e,20000,40000,0,4)
S=[]; sh=lambda t:(shot(e,S),print(t,e.w16('msg_timer')))
e.poke('msg_timer',1,0); e.w(60); e.key('TAB',150); sh('empty'); P3(e,'ul_c',e.b('conv_num')); P3(e,'ul_w',1); e.poke('clk_sec',50)
for i in range(400):
    e.w(5)
    if e.b('ul_h'): break
e.w(25); sh('ultra'); w=0
while e.w16('msg_timer') and w<900: e.w(10); w+=10
print('gone after',w); e.w(20); sh('gone'); e.key('N',60); e.poke('clk_sec',50); P3(e,'ul_c',e.b('conv_num')); e.poke('ul_h',0) ; e.key('TAB',60); sh('closed')
e.key('F',12); sh('F on bridge'); e.key('TAB',60); sh('open with message'); e.key('H',120); sh('H'); e.key('ESC',100); sh('back'); shots(S,'/tmp/r/mapm_%d%s.png'%(ram,lang)); e.p.kill()
