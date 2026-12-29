# manual pictures of BUILD 336 (lessons 11-18): python3 gen336.py hu|en L   (L = 11..18; uses les3.py of tesztrobot in /tmp/dt)
import sys, shutil
lang, L0 = sys.argv[1], int(sys.argv[2]); src = open('/tmp/dt/les3.py').read(); sys.argv = ['les3.py', str(L0 - 1), lang]
exec(src[:src.index('cur=-1; t0=e.t')])
OUT = '/tmp/sub/docs/img/v336_%s_%s.png'
def keep(n): e.shot('k'); shutil.copy(e.out + '/k.png', OUT % (lang, n))
def text(i):                     # wait until the message line shows the task (0) or the hint (1) of the step
    e.w(60)
def upto(s, lim=20000):
    t = e.t
    while e.t - t < lim:
        n = e.b('tut_step')
        if n > 20: e.w(50); continue            # (a load: another page is mapped)
        if n >= s: break
        h(n)
if L0 in (11, 16): shutil.copy(e.out + '/menu.png', OUT % (lang, 'menu3' if L0 == 11 else 'menu4'))
e.w(1200)
if L0 == 11: upto(1); view_to(e.ships()[0]); e.w(150); keep('esc1'); upto(6); e.key('V', 300); keep('esc2')
if L0 == 12: upto(3); w = round(e.ships()[0]['dist'] / 100); e.poke('td_rg', w & 254); e.w(30); keep('dir1'); upto(5); e.w(60); keep('dir2')
if L0 == 13: e.key('TAB', 600); keep('rec1'); e.key('TAB', 300); upto(3); e.w(100); keep('rec2')
if L0 == 14: upto(3); e.w(60); [h(3) for _ in range(5)]; e.w(120); keep('cst1')
if L0 == 15:
    e.key('TAB', 600); keep('map1'); e.key('TAB', 500); print('s', e.b('tut_step')); e.key('TAB', 600); keep('map2'); e.key('TAB', 200)
if L0 == 16: upto(1); e.w(60); keep('bow1')
if L0 == 17: e.key('D', 400); keep('oil1'); e.key('D', 400); upto(2); keep('oil2')
if L0 == 18: upto(1); e.w(700); keep('tft1')
print(L0, lang, 'step', e.b('tut_step')); e.p.kill()
