#!/usr/bin/env python3
# Writes a harness script (jb.src) that plays every tune and sound effect of the
# real game code and records each one with the runner's `wav` command.
# Usage: python3 tools/jukebox.py OUTDIR   (after ./build.sh; tools/hangok.sh does it all)
import re, os, sys
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT=sys.argv[1] if len(sys.argv)>1 else '.'
sym={}
for l in open(os.path.join(ROOT,'build','m.sym')):
    m=re.match(r'(\S+): EQU 0x([0-9A-F]+)',l)
    if m: sym[m[1]]=int(m[2],16)
com=open(os.path.join(ROOT,'build','thedeep.com'),'rb').read()
def rd(a,n=1): return com[a-0x100+16:a-0x100+16+n]
def w16(a): b=rd(a,2); return b[0]|b[1]<<8
def tune_len(a):
    # frames until end (FE) or one loop (FF) of the longer channel
    best=0
    for ch in (w16(a+2),w16(a+4)):
        t=0;p=ch
        while True:
            b=rd(p)[0]
            if b in (0xFE,0xFF): break
            t+=rd(p+1)[0]; p+=2
        best=max(best,t)
    return best
# past the opening screen (SPACE): sound only plays from the title on
L=['wait 700','type              load "file:thedeep.com"|','wait 700','down 46','wait 14','up 46','wait 300']
MC=9
tunes=['title','brief','victory','sad','funeral','finale']
info=[]
for t in tunes:
    a=sym['tune_'+t]; h=rd(a,6); n=tune_len(a)
    m1,b1=w16(a+2),w16(a+4)
    L+=['pokes mus_act 0','wait 2',
        'pokes mus_ch %d %d %d %d 0 0 0 0 %d'%(m1&255,m1>>8,m1&255,m1>>8,h[0]),
        'pokes mus_ch+9 %d %d %d %d 0 0 0 0 %d'%(b1&255,b1>>8,b1&255,b1>>8,h[1]),
        'pokes music_on 1','pokes mus_act 1','clearaudio','wait %d'%(n+60),'wav m_%s.wav'%t]
    info.append((t,n))
# in-mission tunes (DAT entries tune0..5, assembled at tune_buf): copied into
# tune_buf, then played like the others
TB=sym['tune_buf']
for i in range(6):
    blob=open(os.path.join(ROOT,'build','dat','tune%d.bin'%i),'rb').read()
    def rb(a,n=1): return blob[a-TB:a-TB+n]
    def wb(a): x=rb(a,2); return x[0]|x[1]<<8
    n=0
    for ch in (wb(TB+2),wb(TB+4)):
        t=0;q=ch
        while rb(q)[0] not in (0xFE,0xFF): t+=rb(q+1)[0]; q+=2
        n=max(n,t)
    m1,b1=wb(TB+2),wb(TB+4)
    L+=['pokes mus_act 0','wait 2','pokes tune_buf '+' '.join(str(x) for x in blob),
        'pokes mus_ch %d %d %d %d 0 0 0 0 %d'%(m1&255,m1>>8,m1&255,m1>>8,blob[0]),
        'pokes mus_ch+9 %d %d %d %d 0 0 0 0 %d'%(b1&255,b1>>8,b1&255,b1>>8,blob[1]),
        'pokes music_on 1','pokes mus_act 1','clearaudio','wait %d'%(n+60),'wav m_game%d.wav'%i]
    info.append(('game%d'%i,n))
fx=[('ping',0,'sc_ping'),('torp',2,'sc_torp'),('boom',2,'sc_boom'),('klaxon',1,'sc_klaxon'),('beep',1,'sc_beep'),
('dchg',2,'sc_dchg'),('creak',1,'sc_creak'),('splash',2,'sc_splash'),('far',2,'sc_far'),('bell',1,'sc_bell'),
('gun',2,'sc_gun'),('mg',2,'sc_mg'),('plane',1,'sc_plane'),('wave',2,'sc_wave'),('wind',1,'sc_wind'),('rasp',2,'sc_rasp'),('squeal',1,'sc_squeal'),('sonar',1,'sc_sonar')]
L+=['pokes mus_act 0','pokes mus_ch+7 0','pokes mus_ch+16 0','wait 10']
for name,v,sc in fx:
    a=sym[sc]
    L+=['pokes engine_vol 0','pokes voices+%d %d %d 0 0 0 0 0 0 0'%(v*9,a&255,a>>8),'clearaudio','wait 200','wav f_%s.wav'%name]
# cable = rasp + squeal together
L+=['pokes voices+18 %d %d 0 0 0 0 0 0 0'%(sym['sc_rasp']&255,sym['sc_rasp']>>8),'pokes voices+9 %d %d 0 0 0 0 0 0 0'%(sym['sc_squeal']&255,sym['sc_squeal']>>8),'clearaudio','wait 150','wav f_cable.wav']
# deck gun in the gun sight: the shot, the shell in flight (~1 s at 2 km), then
# the impact as in shell.asm sh_land: a miss = splash, a hit = burst on the ship
def vp(sc): a=sym[sc]; return 'pokes voices+18 %d %d 0 0 0 0 0 0 0'%(a&255,a>>8)
for name,imp in (('gunmiss','sc_splash'),('gunhit','sc_far')):
    L+=[vp('sc_gun'),'clearaudio','wait 60',vp(imp),'wait 160','wav f_%s.wav'%name]
# aircraft (2026-12-17): the drone far (9 km), near, and a plane coming in
# from 9 km to overhead (air.asm sets sc_plane's volume by the distance)
pl=sym['sc_plane']; pv='pokes voices+9 %d %d 0 0 0 0 0 0 0'%(pl&255,pl>>8)
for name,vol in (('planefar',24),('planenear',60)):
    L+=['pokes sc_plane+3 %d'%vol,pv,'clearaudio','wait 200','wav f_%s.wav'%name]
L+=['clearaudio']
for vol in range(24,61,4): L+=['pokes sc_plane+3 %d'%vol,pv,'wait 40']
L+=['wait 60','wav f_planein.wav','pokes sc_plane+3 46']
open(os.path.join(OUT,'jb.src'),'w').write('\n'.join(L)+'\n'); print(info)
