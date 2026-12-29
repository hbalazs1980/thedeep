import sys; sys.path.insert(0,'/tmp/nv'); from film import *; import emu
# skip while the motors are loud: nothing may keep humming
for ram in (1024,128):
    d='/tmp/dt/nl_ih%d'%ram; e=emu.Emu(d,'hu',ram); e.d=d
    e.c('wait 700','type              load "file:thedeep.com"|')
    for i in range(1500):
        e.w(1)
        if e.b('mus_act') and e.b('scr_n16')==19: break
    f=lambda:[e.b('engine_vol'),e.b('engine_pulse'),e.rd(emu.SYM['hum_vol']+1,1) if hasattr(e,'rd') else None,sum(e.b('voices') for _ in '1')]
    e.w(400); a=f(); e.key('SPACE',3); e.w(100); print(ram,a,f()); e.p.kill()
