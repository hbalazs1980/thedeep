# prgm.py ram lang : leaving a page of PROGRESS goes back to PROGRESS, on its line; BACK and ESC from there to the main menu (BUILD 334)
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
ram,lang=int(sys.argv[1]),sys.argv[2]; e=game(ram,lang,9,'prg%d%s'%(ram,lang),stop='menu'); W=1500 if ram==128 else 500; S=[]; bad=0
SY=e.SYM
def p3w(n): b=e.pk3(n,2); return b[0]+256*b[1]
def ck(n,ok,*v):
    global bad; bad+=not ok; print('ok' if ok else 'XX',n,*v,flush=True)
def at(): return 'PROG' if p3w('mn_title')==SY['y_mprog'] else 'MAIN' if p3w('mn_title')==SY['s_mmain'] else 'title %X'%p3w('mn_title'), e.sel()
print(at()); e.goto(3); e.key('SPACE',200); ck('submenu',at()==('PROG',0),at()); shot(e,S)
for i,(n,k) in enumerate((('log',('SPACE','SPACE','SPACE')),('uniform',('SPACE',)),('flag',('ESC',)),('history',('ESC',)))):
    e.goto(i); e.key('SPACE',W); shot(e,S)
    for q in range(4):
        e.key(k[min(q,len(k)-1)],W)
        if e.b('pic_on')==0 and at()[0] in('PROG','MAIN'): break
    e.w(W); ck(n,at()==('PROG',i),at()); shot(e,S)
e.key('ESC',300); ck('ESC: main menu on PROGRESS',at()==('MAIN',3),at()); shot(e,S)
e.key('SPACE',200); ck('again from its first line',at()==('PROG',0),at()); e.goto(4); e.key('SPACE',300); ck('BACK',at()==('MAIN',3),at())
e.goto(4); e.key('SPACE',300); e.key('ESC',300); ck('SETTINGS as before',at()==('MAIN',4),at())
print('bad',bad); shots(S,'/tmp/r/prgm_%d%s.png'%(ram,lang)); e.p.kill()
