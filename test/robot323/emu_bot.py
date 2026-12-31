import subprocess,os,re,shutil,math,sys
sys.path.insert(0,'/tmp/sub/test/doc')
SYM={}
for l in open(os.environ.get('BD','/tmp/sub/build/')+'m.sym'):
    m=re.match(r'([\w.]+): EQU 0x([0-9A-F]+)',l)
    if m: SYM[m.group(1)]=int(m.group(2),16)
K=dict(Q='11',A='0E',LEFT='3D',RIGHT='3A',UP='3B',DOWN='39',W='16',S='0D',E='15',C='03',SPACE='46',F='0C',G='0A',J='30',
 P='4C',Z='06',X='05',R='13',N='00',B='02',V='04',TAB='17',M='40',T='14',H='08',K='32',D='0B',
 K1='19',K2='1E',K3='1D',K4='1B',K5='1C',K6='1A',K7='18',L='34',Y='12',U='10',SEMI='33',ESC='1F',ENTER='3E')
class Emu:
    def __init__(s,out,lang='hu',ram=None):
        shutil.rmtree(out,ignore_errors=True); os.makedirs(out)
        for f in ['thedeep.com','THEDEEP.DAT']: shutil.copy(os.environ.get('BD','/tmp/sub/build/')+f,out)
        env=dict(os.environ)
        if ram: env['EP_RAM']=str(ram)
        s.p=subprocess.Popen([os.environ.get('EPH','/tmp/mk/ephli'),'/tmp/h/roms',out,'-'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True,cwd=out,env=env)
        s.out=out; s.lang=lang; s.t=0; s.log=[]
    def c(s,*cmds):
        for x in cmds:
            s.p.stdin.write(x+'\n')
            if x.startswith('wait'): s.t+=int(x.split()[1])
        s.p.stdin.write('sync\n'); s.p.stdin.flush()
        r=[]
        while True:
            l=s.p.stdout.readline()
            if not l: raise RuntimeError('emu died')
            l=l.rstrip('\n')
            if l=='OK': return r
            r.append(l)
    def w(s,n): s.c('wait %d'%n)
    def key(s,k,w=40,h=14): s.c('down '+K.get(k,k),'wait %d'%h,'up '+K.get(k,k),'wait %d'%w)
    def hold(s,k,h): s.c('down '+K.get(k,k),'wait %d'%h,'up '+K.get(k,k))
    def peek(s,a,n=1):
        if isinstance(a,str):
            off=0
            if '+' in a: a,o=a.split('+'); off=int(o)
            a=SYM[a]+off
        r=s.c('peek %X %X'%(a,n))
        return [int(x,16) for x in r[-1].split()]
    def b(s,a): return s.peek(a)[0]
    def w16(s,a): v=s.peek(a,2); return v[0]|v[1]<<8
    def poke(s,a,*v):
        off=0
        if '+' in a: a,o=a.split('+'); off=int(o)
        s.c('poke %X '%(SYM[a]+off)+' '.join('%X'%x for x in v))
    def shot(s,n):
        s.c('shot %s.ppm'%n)
        from PIL import Image
        Image.open('%s/%s.ppm'%(s.out,n)).save('%s/%s.png'%(s.out,n)); os.remove('%s/%s.ppm'%(s.out,n))
    def pc(s): return s.c('bt')[-1]
    def boot(s):
        s.c('wait 700','type              load "file:thedeep.com"|','wait 1500')
        s.key('SPACE',520); s.poke('dc_seg',0)
        if s.lang=='en':
            for _ in range(2): s.key('DOWN')
            s.key('SPACE',150); s.key('DOWN',30); s.key('SPACE',620); s.key('ESC',320)
            for _ in range(2): s.key('UP')
        s.w(30)
    def ships(s):
        raw=s.peek('ships',34*16); L=[]
        for i in range(16):
            r=raw[i*34:(i+1)*34]
            if r[0]==0xFF or r[1]==0: pass
            L.append(dict(i=i,type=r[0],state=r[1],x=r[3]|r[4]<<8,y=r[6]|r[7]<<8,head=r[8],spd=(r[10]|r[11]<<8)/256,sink=r[12],
               dist=r[20]|r[21]<<8,brg=r[22]|r[23]<<8,seen=r[19],hp=r[32]))
        return L
def _pk2(s,name,n=1):
    a=SYM[name]; seg=s.b('seg_x')
    r=s.c('ppeek %X %X'%(seg*0x4000+(a-0x8000),n)); return [int(x,16) for x in r[-1].split()]
Emu.pk2=_pk2
def _pk3(s,name,n=1):
    a=SYM[name]; seg=s.b('seg_y')
    r=s.c('ppeek %X %X'%(seg*0x4000+(a-0x8000),n)); return [int(x,16) for x in r[-1].split()]
Emu.pk3=_pk3
