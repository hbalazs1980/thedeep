# blink.py ram lang group : pixels that change to another colour and back (A -> B -> A, B at most 30 pictures) in every view; out /tmp/r/bl_<group>_<ram>.png: picture, times blinked
import sys; sys.path.insert(0,'/tmp/nv'); from film import *
import numpy as np; from PIL import Image, ImageDraw
ram,lang,grp=int(sys.argv[1]),sys.argv[2],sys.argv[3]; only=sys.argv[4].split(',') if len(sys.argv)>4 else None
mn=dict(port=1,light=31,radar=30).get(grp,9); e=game(ram,lang,mn,'bl'+grp); S=[]; X=32000; W=60 if ram>128 else 300
def cap(): e.c('wait 1','shot f.ppm'); b=open(e.d+'/f.ppm','rb').read(); a=np.frombuffer(b[-768*600*3:],np.uint8).reshape(600,768,3)[::2,64:704:2].astype(np.uint32); return a[...,0]<<16|a[...,1]<<8|a[...,2]
def meas(n,N=160,each=None):
    if only and n not in only: return
    f=cap(); cur=f.copy(); prev=np.full(f.shape,0xFFFFFFFF,np.uint32); t=np.full(f.shape,-999); cnt=np.zeros(f.shape,int); l0=e.w16('loop_cnt')
    for i in range(N):
        if each: each(i)
        f=cap(); ch=f!=cur; cnt+=ch&(f==prev)&(i-t<=30); prev=np.where(ch,cur,prev); t=np.where(ch,i,t); cur=f
    rgb=np.stack([f>>16&255,f>>8&255,f&255],-1).astype(np.uint8); h=rgb//4; m=cnt>0; h[m]=np.stack([np.clip(90+cnt*25,0,255),np.clip(cnt*12-60,0,255),np.zeros_like(cnt)],-1)[m].astype(np.uint8)
    im=Image.fromarray(np.concatenate([rgb,h],1)).resize((960,450)); ImageDraw.Draw(im).text((4,2),n,fill=(255,255,0)); S.append(im)
    z=lambda a,b:(int((cnt[a:b]>0).sum()),int(cnt[a:b].max())); print('%-22s frames %3d  sky %s hor %s sea %s panel %s'%((n,(e.w16('loop_cnt')-l0)&0xFFFF)+tuple(z(*q) for q in((8,80),(80,104),(104,160),(160,300)))),flush=True)
def base(h,dep=4,hd=0,x=X,y=X,rel=0,sea=0,fog=0):
    clr(e); calm(e); noconv(e); e.poke('ext_view',0); e.poke('bino',0); e.poke('zoom',0); e.poke('gs_on',0); hold(dep,hd,x,y,rel)
    e.poke('sea_state',sea); e.poke('fog',fog)
    if getattr(base,'h',None)!=h: hour(e,h); base.h=h
    hold(dep,hd,x,y,rel)
def hold(dep,hd,x,y,rel): boat(e,x,y,hd,dep,0,1,rel); e.poke('peri_up',1)
noconv(e); calm(e); clr(e); 
for v in('tf_on','air_st'):
    try: e.poke(v,0)
    except Exception: pass
if grp=='surf':
    for h in(11,23):
        base(h); ship(e,0,1,X,X-900,64); ship(e,1,3,X+500,X-1500,64); ship(e,2,2,X-900,X-2500,64); e.w(W); quiet(e); meas('bridge %d'%h)
        e.key('B',W); quiet(e); meas('bino %d'%h); e.key('B',W)
        base(h,12); ship(e,0,1,X,X-900,64); ship(e,1,3,X+500,X-1500,64); e.w(W); quiet(e); meas('peri %d'%h); e.key('N',W); quiet(e); meas('peri x4 %d'%h); e.key('N',W)
        base(h); ship(e,0,2,X,X-900,64,0,1,o31=3); ship(e,15,8,X+350,X-900,64); ship(e,1,3,X-500,X-1000,64); e.w(W*2); quiet(e); meas('fire %d'%h); e.key('B',W); quiet(e); meas('fire bino %d'%h); e.key('B',W)
if grp=='wx':
    for h in(11,23):
        for n,sea,fog in(('fog',0,1),('overcast',1,2),('rain',2,3),('gale',3,3)):
            base(h,sea=sea,fog=fog); ship(e,0,1,X,X-700,64); ship(e,15,8,X+300,X-700,64); e.w(W*2); quiet(e); meas(n+' %d'%h)
if grp=='land':
    x,y=21500,31200
    for h in(6,11,18,23):
        for brg in(333,20,270):
            hd=int(brg*256/360); base(h,4,hd,x,y); ship(e,0,1,int(x+math.sin(math.radians(brg-8))*1500),int(y-math.cos(math.radians(brg-8))*1500),(hd+64)&255); ship(e,1,2,int(x+math.sin(math.radians(brg+8))*1200),int(y-math.cos(math.radians(brg+8))*1200),(hd+64)&255,0,1,o31=3)
            e.w(W*2); quiet(e); meas('land %d %d'%(h,brg)); e.key('B',W); quiet(e); meas('land bino %d %d'%(h,brg),100); e.key('B',W)
if grp=='port':
    for h in(9,22):
        for x,y,hd in((None,0,0),(5576,60403,176),(7600,58000,160)):
            if x is None: x,y,hd=e.w16('sub_x'),e.w16('sub_y'),e.b('sub_head+1')
            for rel in(0,40,216): base(h,4,hd,x,y,rel); e.w(W*2); quiet(e); meas('port %d %d rel %d'%(h,x,rel),120)
if grp=='under':
    for n,keys in(('hydro',''),('ext','V'),('echo','SEMI'),('chart','TAB'),('chart x4','TAB M M'),('help H','H'),('keys K','K'),('state D','D')):
        for dep in(25,70):
            base(11,dep); ship(e,0,3,X+300,X-500,64,10); ship(e,1,1,X-800,X-1500,64,6); ship(e,15,8,X-200,X-900,64,6); e.w(W)
            for k in keys.split(): e.key(k,W*2)
            quiet(e); meas('%s %d'%(n,dep),200)
            for k in ((keys.split() or [''])[:1]): e.key(k,W*2) if k else 0
if grp=='sights':
    for h in(11,23):
        base(h); ship(e,0,1,X,X-900,64); ship(e,1,2,X+300,X-900,64,0,1,o31=3); e.w(W)
        for k,n in(('G','gun'),('J','lewis'),('Y','radar'),('V','ext')):
            e.key(k,W*3); quiet(e); meas('%s %d'%(n,h)); e.key(k,W*3)
        e.key('TAB',W*2); quiet(e); meas('chart %d'%h,200); e.key('TAB',W*2)
if grp=='more':
    def torp(k,x,y,h,run=1400): e.poke('torps+%d'%(12*k+2),0,x&255,x>>8,0,y&255,y>>8,h,run&255,run>>8,0); e.poke('torps+%d'%(12*k),1)
    def notorp():
        for k in range(4): e.poke('torps+%d'%(12*k),0)
    for h in(11,23):
        base(h); ship(e,15,8,X+200,X-700,64); e.w(W); torp(0,X,X-300,0); torp(1,X+80,X-200,64); e.w(20); meas('wake %d'%h,80); notorp()
        base(h); ship(e,0,1,X,X-900,64); e.key('G',W*2); torp(0,X,X-300,0); e.w(20); meas('gun wake %d'%h,80); notorp(); e.w(W); quiet(e); meas('gun %d'%h,60); e.key('G',W*2)
        x,y=21500,31200; base(h,4,237,x,y); ship(e,0,1,x-600,y-1100,64); e.w(W); torp(0,x-150,y-280,237); e.w(20); meas('wake land %d'%h,80); notorp()
    base(11); e.w(W); e.key('V',W); torp(0,X+20,X-60,200); e.w(20); meas('ext torp',80); notorp(); e.key('V',W)
    base(7,4,57); ship(e,1,2,X+900,X-50,0,0,1,o31=3); e.w(W*2); quiet(e); meas('sun fire 7'); base(8,4,70); ship(e,1,2,X+850,X+200,0,0,1,o31=3); e.w(W*2); quiet(e); meas('sun fire 8')
if grp=='move':
    x,y=21500,31200
    def go(n,sp=10,tel=3,N=160):
        e.poke('sub_spd',0,sp); e.poke('telegraph',tel); meas(n,N)
    for h in(11,23):
        base(h,4,237,x,y); ship(e,0,1,x-600,y-1100,64,8); ship(e,1,3,x-900,y-1300,64,12); ship(e,15,8,x-200,y-1500,64,8); e.w(W); quiet(e); e.c('down '+K['X']); go('turn %d'%h); e.c('up '+K['X']); go('way %d'%h); e.key('TAB',W*2); e.key('M',W*2); e.key('M',W*2); e.poke('time_scale',1); meas('chart warp %d'%h,200); e.poke('time_scale',0); e.key('N',W); e.key('N',W); e.key('TAB',W*2)
if grp=='radar':
    for h in(11,23):
        base(h); ship(e,0,1,X,X-3900,64); ship(e,1,3,X+900,X-2900,64); e.w(W); e.key('Y',W*2); e.key('SPACE',W); quiet(e); meas('radar %d'%h,200); e.key('Y',W*2)
for k in range(0,len(S),8):
    L=S[k:k+8]; o=Image.new('RGB',(1920,450*((len(L)+1)//2)))
    for i,x in enumerate(L): o.paste(x,(i%2*960,i//2*450))
    o.save('/tmp/r/bl_%s_%d_%d.png'%(grp,ram,k//8))
e.p.kill()
