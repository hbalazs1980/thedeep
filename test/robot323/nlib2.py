# nlib.py : helpers of the BUILD 295 robots: game(ram, lang, mn) -> career mission mn (0-based) running; warp with a clean boat
import sys,os
def game(ram,lang,mn,tag='N',tries=None,bm=[],stop='game'):
    sys.path.insert(0,'/tmp/sub/test/doc'); sys.path.insert(0,'/tmp/bot'); a=sys.argv; sys.argv=['x',lang,'none']
    import emu,gen62 as g; sys.argv=a
    d='/tmp/dt/nl_%s_%d_%s%s'%(tag,ram,lang,'_o' if 'BD' in os.environ else ''); e=emu.Emu(d,lang,ram); guard(e,emu) if ram==128 else 0; W=300 if ram==128 else 120; e.W=W; e.SYM=emu.SYM; e.d=d
    e.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if ram==128 else 1500)); e.key('SPACE',1300 if ram==128 else 400+W)
    e.sel=lambda:e.pk3('mn_sel')[0]
    def goto(i):
        for _ in range(14):
            c=e.sel()
            if c==i: return
            e.key('DOWN' if c<i else 'UP',30)
    e.goto=goto
    if mn is not None: g.car(d+'/thedeep.car',mn,2,1,0x0190,9); g.mk_log(d+'/thedeep.log',mn,bm,tries)
    goto(2); e.key('SPACE',W)                       # SETTINGS (no career read yet)
    if lang=='en': goto(1); e.key('SPACE',W+500)
    e.key('ESC',W+200)
    if e.b('lang')!=(lang=='en'): raise RuntimeError('language')
    if stop=='menu': return e
    goto(0); e.key('SPACE',1500)
    for i in range(12):
        if e.b('title_mode')==0 and e.b('mus_tune')==emu.SYM['tune_buf']&255: break
        e.key('SPACE',900 if ram==128 else 700)
    else: e.ng=1; (print('tm',e.b('title_mode'),'tune',e.b('mus_tune'),emu.SYM['tune_buf']&255,'loop',e.b('loop_cnt'),e.pc(),e.pc()), e.c('shot ng.ppm')) if os.environ.get('NG') else 0; raise RuntimeError('no game')
    e.w(300); return e
def P3(e,l,*v): e.c('pokep %X '%(e.b('seg_y')*0x4000+e.SYM[l]-0x8000)+' '.join('%X'%x for x in v))
def clean(e): e.poke('damage',0); e.poke('sec_cond',*[100]*6); e.poke('oxygen',0xFF,0xFF); e.poke('battery',0xFF,0xFF); e.poke('fuel',0xFF,0xFF); e.poke('flood',0) if 'flood' in e.SYM else 0; P3(e,'pa_st',0)
def pos(e,x,y): e.poke('sub_x',x&255,x>>8); e.poke('sub_y',y&255,y>>8)
def warp(e,m,path=None):
    t0=e.w16('mis_elapsed'); t=t0+m
    for _ in range(600):
        n=e.w16('mis_elapsed')
        if n>=t: break
        if e.b('title_mode') or e.b('mis_result'): raise RuntimeError('left the game at %d'%n)
        if path: pos(e,*path(n))
        clean(e); e.poke('sub_depth',0,30); e.poke('sub_vz',0,0); e.poke('ballast',128); e.poke('time_scale',4); e.w(30)
    e.poke('time_scale',0); e.w(40)
def shots(S,f,crop=(64,0,704,600)):
    from PIL import Image
    im=Image.new('RGB',(4*474,394*((len(S)+3)//4)))
    for i,x in enumerate(S): im.paste(x,(i%4*474,i//4*394))
    im.save(f)
def shot(e,S):
    from PIL import Image
    e.shot('q'); S.append(Image.open(e.d+'/q.png').convert('RGB').crop((64,0,704,600)).resize((470,390)))

def guard(e,emu):
    # 128 KB: while EXOS reads the disk, page 1 is not the game's: wait until it is back before reading / writing 0x4000..0x7FFF
    a=emu.SYM['mul16x8']; w=open(e.out+'/thedeep.com','rb').read()[a-0x100+16:][:8]; p0,k0=e.peek,e.poke; assert 0x4000<=a<0x7FF0
    def ok(x):
        x=emu.SYM[x.split('+')[0]] if isinstance(x,str) else x
        if 0x4000<=x<0x8000:
            for _ in range(400):
                if bytes(p0(a,8))==w: return
                e.w(2)
    def pk(x,n=1): ok(x); return p0(x,n)
    def pok(x,*v): ok(x); k0(x,*v)
    e.peek,e.poke=pk,pok
