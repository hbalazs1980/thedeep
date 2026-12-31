# spl.py : start a special operation: sp(op,ram,lang,done=(..),mn=9) -> e
from nlib import *
def setlog(e,done,cap=b'BALAZS    '+b'\x11\x22'):
    b=bytearray(cap)+bytes(140)
    for i in range(9): b[12+4*i:16+4*i]=bytes([80,0,2,1])
    for o in done: b[12+4*(29+o)+1]|=16
    open(e.d+'/thedeep.log','wb').write(b)
def sp(op,ram,lang,done=(),mn=9,name='sp',pics=None,go=True):
    e=game(ram,lang,mn,'%s%d'%(name,op),stop='menu'); W=e.W
    setlog(e,done); e.goto(0); e.key('SPACE',W+200)   # CONTINUE CAREER -> SPECIAL OPERATIONS (BUILD 305)
    if pics is not None: shot(e,pics)
    e.key('DOWN',30)
    if pics is not None: shot(e,pics)
    e.key('SPACE',W+500)
    while e.pk3('so_sel')[0]!=op and op not in done: e.key('DOWN',30)       # BUILD 306: the cursor passes the done ones
    if pics is not None: shot(e,pics)
    if not go: return e
    e.key('SPACE',W+900)
    if pics is not None: shot(e,pics)
    e.key('SPACE',W+500)
    if pics is not None: shot(e,pics)
    for i in range(6):
        e.key('SPACE',W+800)
        if e.b('title_mode')==0: break
    e.w(700 if ram==128 else 300)
    for i in range(12):
        if e.w16('loop_cnt')>40: break
        e.w(150)
    e.w(100)
    if pics is not None: shot(e,pics)
    return e
