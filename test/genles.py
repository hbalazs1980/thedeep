# generates KIKÉPZÉS lesson test scripts: test/les<N>_hu.src
import sys
def key(out,k,w=40,hold=14): out += [f'down {k}',f'wait {hold}',f'up {k}',f'wait {w}']
def head(n, tours=False):
    o=['wait 700','type              load "file:thedeep.com"|','wait 150','wait 400','wait 30','wait 100','down 46','wait 14','up 46','wait 150','pokes dc_seg 0']
    key(o,46,60); key(o,46,100)
    o.append('shot menu.ppm')
    for i in range(n): key(o,39,30,20)
    o.append('shot menu2.ppm')
    key(o,46,300); key(o,46,80); key(o,46,300); key(o,46,70)
    if not tours: o += ['pokes tr_seen 255','wait 30']*6
    o.append('wait 230')
    return o
def done(o):
    o += ['wait 400','shot done.ppm']; key(o,46,300); o.append('shot back.ppm')
L=[]
# lesson 0: tours on (ESC skips), rudder, telegraph x3 to full, T, T x4
o=head(0,True); o.append('shot t0.ppm'); key(o,'1F',200); o.append('shot t1.ppm')
key(o,'3D',60,40); key(o,11,60); o.append('shot q1.ppm'); key(o,11,40); key(o,11,60); o.append('shot q2.ppm')
for i in range(3): key(o,'0E',40)
o.append('shot q3.ppm'); key(o,'0E',60); o.append('shot q4.ppm')
for i in range(4): key(o,11,40)
o.append('shot q5.ppm')
o.append('shot s2.ppm'); key(o,14,60); o.append('shot s3.ppm')
for i in range(5): key(o,14,40)
done(o); L.append(o)
# lesson 1: skip to the end: poke step 10 (outside view) and press V twice
o=head(1); o += ['pokes tut_step 14','wait 50']; key(o,'04',200); key(o,'04',300)
o += ['wait 100','shot r0a.ppm','wait 140','shot r0b.ppm']; key(o,12,60); key(o,46,100); o += ['shot r1.ppm','w16 peri_rel 40000','wait 160','shot r2.ppm','peeks tut_step 1']
key(o,12,200); o += ['shot r3.ppm','peeks tut_step 1','peeks rad_tx 1']; key(o,10,100); o += ['peeks rad_tx 1','w16 peri_rel 0','wait 140','shot r4.ppm']; done(o); L.append(o)
# lesson 2: echo on/off steps: poke step 14, L, SPACE (on), ESC; then poke 16, L SPACE ESC; then poke 18 and E
o=head(2); o += ['pokes tut_step 22','wait 100','shot e0a.ppm','wait 100','shot e0b.ppm','wait 100','shot e0c.ppm','wait 100','shot e0d.ppm','wait 100','shot e0e.ppm','wait 100','shot e0f.ppm','wait 100','shot e0g.ppm','wait 100','shot e0h.ppm']; key(o,34,100); key(o,46,60); o.append('shot e1.ppm'); key(o,'1F',200)
o += ['shot e2.ppm','pokes tut_step 24','wait 150','shot e2b.ppm']; key(o,33,100); o += ['peeks echo_on 1','peeks tut_step 1']; o.append('shot e3.ppm'); o += ['pokes sub_depth+1 0','w16 sub_vz 0','pokes tut_step 26','pokes engine 1','wait 10']
done(o); L.append(o)
# lesson 3: attack start state
o=head(3); o += ['wait 200','shot a1.ppm','peeks sub_depth+1 1','peeks engine 1','peeks tut_step 1','peeks tut_les 1','peeks tut_end 1','peeks game_mode 1','peeks tr_seen 1']; o += ['pokes tut_step 30','pokes kills+1 1','wait 50']; done(o); L.append(o)
# lesson 4: dock -> poke docked
o=head(4); o += ['shot d1.ppm','pokes docked 1','wait 50']; done(o); L.append(o)
for i,o in enumerate(L): open(f'/tmp/sub/test/les{i}_hu.src','w').write('\n'.join(o)+'\n')

# guided tours per lesson, HU and EN, two shots 8 frames apart (the frame blinks)
def head_en(n, tours):
    L=open('/tmp/sub/test/tut_en.src').read().split('\n')
    o=L[:56]                      # boot, opening screen SPACE, language switch in the main menu
    key(o,46,300); key(o,46,100)  # NEW GAME -> mode menu, KIKÉPZÉS -> lesson menu
    o.append('shot menu.ppm')
    for k in range(n): key(o,39,30,20)
    key(o,46,300); key(o,46,80); key(o,46,300); key(o,46,70)
    if not tours: o += ['pokes tr_seen 255','wait 30']*6
    o.append('wait 230')
    return o
def tour(o,pfx,n,last=250):
    for i in range(1,n+1):
        o += [f'shot {pfx}{i:02d}a.ppm','wait 8',f'shot {pfx}{i:02d}b.ppm']
        key(o,46,400 if (pfx=='pa' and i==6) else 60)
    o.append(f'wait {last}')
for lang in ('hu','en'):
    H = (lambda n: head(n,True)) if lang=='hu' else (lambda n: head_en(n,True))
    o=H(0); o.append('wait 100'); tour(o,'pa',11); o.append('shot pend.ppm')
    open(f'/tmp/sub/test/tour0_{lang}.src','w').write('\n'.join(o)+'\n')
    o=H(1); o.append('wait 100'); tour(o,'br',4)
    key(o,'02',300); tour(o,'bi',2); key(o,'02',100)
    key(o,17,300); tour(o,'ch',5); key(o,17,100)
    key(o,'04',300); tour(o,'ex',3); key(o,'04',100); o.append('shot end.ppm')
    open(f'/tmp/sub/test/tour1_{lang}.src','w').write('\n'.join(o)+'\n')
    o=H(2); o += ['pokes peri_up 0','pokes engine 0','pokes sub_depth+1 30','w16 sub_vz 0','pokes ballast 128','wait 300']; tour(o,'hy',3); o.append('shot end.ppm')
    open(f'/tmp/sub/test/tour2_{lang}.src','w').write('\n'.join(o)+'\n')
    o=H(3); o.append('wait 300'); o.append('shot nohy.ppm')
    key(o,'4C',300); tour(o,'pe',2); o.append('shot end.ppm')
    open(f'/tmp/sub/test/tour3_{lang}.src','w').write('\n'.join(o)+'\n')

# EN: lesson 2 (echo step) and lesson 4 (end page)
o=head_en(2,False); o += ['pokes tut_step 22','wait 100','shot e0a.ppm','wait 100','shot e0b.ppm','wait 100','shot e0c.ppm','wait 100','shot e0d.ppm','wait 100','shot e0e.ppm','wait 100','shot e0f.ppm','wait 100','shot e0g.ppm','wait 100','shot e0h.ppm']; key(o,34,100); key(o,46,60); o.append('shot e1.ppm'); key(o,'1F',200)
open('/tmp/sub/test/les2_en.src','w').write('\n'.join(o)+'\n')
o=head_en(1,False); o += ['pokes tut_step 15','wait 100','shot r0a.ppm','wait 140','shot r0b.ppm']; key(o,12,60); key(o,46,100); o += ['shot r1.ppm','w16 peri_rel 40000','wait 160','shot r2.ppm']
key(o,12,200); o += ['shot r3.ppm','peeks tut_step 1','peeks rad_tx 1']; key(o,10,100); o += ['peeks rad_tx 1','w16 peri_rel 0','wait 140','shot r4.ppm']; done(o)
open('/tmp/sub/test/les1_en.src','w').write('\n'.join(o)+'\n')
o=head_en(4,False); o += ['pokes docked 1','wait 50']; done(o)
open('/tmp/sub/test/les4_en.src','w').write('\n'.join(o)+'\n')

# RAM copy of THEDEEP.DAT (1 MB): no 'pokes dc_seg 0'; screens come faster, so one SPACE less
def head_c(n):
    o=['wait 700','type              load "file:thedeep.com"|','wait 150','wait 400','wait 30','wait 100','shot splash.ppm','peeks dc_seg 1']
    key(o,46,150)                       # opening screen -> title
    key(o,46,60); key(o,46,100)
    for i in range(n): key(o,39,30,20)
    o.append('shot menu2.ppm')
    key(o,46,300); key(o,46,300); key(o,46,70)
    o += ['pokes tr_seen 255','wait 30']*6
    o.append('wait 230')
    return o
o=head_c(1); o += ['pokes tut_step 14','wait 50']; key(o,'04',200); key(o,'04',300)
o += ['wait 100','shot r0a.ppm']; key(o,12,60); key(o,46,100); o += ['shot r1.ppm','w16 peri_rel 40000','wait 160','shot r2.ppm','peeks tut_step 1']
key(o,12,200); o += ['shot r3.ppm','peeks tut_step 1','peeks rad_tx 1']; key(o,10,100); o += ['peeks rad_tx 1','w16 peri_rel 0','wait 140','shot r4.ppm']
key(o,34,300); o += ['shot echo.ppm','peeks dc_seg 1']; key(o,34,200); done(o)
open('/tmp/sub/test/cache_hu.src','w').write('\n'.join(o)+'\n')
