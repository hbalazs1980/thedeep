#!/usr/bin/env python3
"""tiny script compiler: 'poke sym+off val...' with symbols; w16 sym value"""
import sys,re
sym={}
for l in open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','build','m.sym')):
    m=re.match(r'(\S+): EQU 0x([0-9A-F]+)',l)
    if m: sym[m.group(1)]=int(m.group(2),16)
def addr(e):
    m=re.match(r'([A-Za-z_.0-9]+)(\+(\w+))?$',e)
    a=sym[m.group(1)]
    if m.group(3): a+=int(m.group(3),0)
    return a
out=[]
for l in open(sys.argv[1]):
    p=l.split()
    if not p: continue
    if p[0]=='pokes':   # pokes sym byte...
        out.append('poke %X %s'%(addr(p[1]),' '.join('%X'%(int(x,0)&255) for x in p[2:])))
    elif p[0]=='w16':
        v=int(p[2],0)&0xFFFF
        out.append('poke %X %X %X'%(addr(p[1]),v&255,v>>8))
    elif p[0]=='peeks':
        out.append('peek %X %s'%(addr(p[1]),p[2]))
    else: out.append(l.rstrip('\n'))
open(sys.argv[2],'w').write('\n'.join(out)+'\n')
