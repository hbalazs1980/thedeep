# c2chk.py : which bytes of code2 differ from the file after playing (they would be lost when the intro is played again)
import sys; sys.path.insert(0,'/tmp/dt'); from nlib2 import *
import re
def syms():
    o=[]
    for l in open('/tmp/sub/build/m.sym'):
        m=re.match(r'(\S+): EQU 0x(\w+)',l)
        if m and 0x8000<=int(m[2],16)<0xC000: o.append((int(m[2],16),m[1]))
    return sorted(o)
e=game(1024,'hu',9,'c2'); f=open('/tmp/sub/build/dat/code2.bin','rb').read()
def cmp_(t):
    sx=e.b('seg_x'); m=[]
    for a in range(0,len(f),256):
        m+=[int(x,16) for x in e.c('ppeek %X %X'%(sx*0x4000+a,min(256,len(f)-a)))[-1].split()]
    d=[i for i in range(len(m)) if m[i]!=f[i]]; S=syms(); out={}
    c=[n for n in S]
    for i in d:
        q=[n for a,n in c if a<=0x8000+i][-1:]; out.setdefault(hex(0x8000+i),(f[i],m[i],q))
    print(t,len(m),len(d),out)
cmp_('at the start of the game')
R=__import__('random').Random(5); K=__import__('emu').K; ks=[k for k in K.values()]
for i in range(260):
    k=R.choice(ks) ; e.c('down '+k,'wait %d'%R.choice((4,20,60)),'up '+k,'wait 6')
cmp_('after playing %d %d'%(e.b('title_mode'),e.b('mis_result')))
e.p.kill()
