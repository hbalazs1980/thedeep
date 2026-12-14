import re
import os
ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))
D=os.path.join(ROOT,'docs','img','ships')+'/'
def load(name):
    t=open(D+name+'.svg').read()
    w=float(re.search(r'width="([\d.]+)"',t).group(1))
    rects=re.findall(r'<rect [^>]*>',t)
    wl=float(re.search(r'y="([\d.]+)"',rects[1]).group(1))
    body=t[t.find('>',t.find('<rect'))+1:t.find(rects[1])]
    polys=re.findall(r'points="([^"]+)"',body)
    lines=re.findall(r'<line x1="([\d.]+)" y1="([\d.]+)" x2="([\d.]+)" y2="([\d.]+)" stroke="[^"]+" stroke-width="([\d.]+)"',body)
    return w,wl,polys,lines
def sil(name,x,y,s,fill,cid,flip=False,below=False,stroke=None,extra=''):
    """silhouette with waterline at (x,y), centered on x, scale s"""
    w,wl,polys,lines=load(name)
    sx=-s if flip else s
    tr=f'translate({x},{y}) scale({sx},{s}) translate({-w/2},{-wl})'
    st=f' stroke="{stroke}" stroke-width="0.8"' if stroke else ''
    g=''.join(f'<polygon points="{p}" fill="{fill}"{st}/>' for p in polys)
    g+=''.join(f'<line x1="{a}" y1="{b}" x2="{c}" y2="{d}" stroke="{fill}" stroke-width="{float(e)*1.3}" stroke-linecap="round"/>' for a,b,c,d,e in lines)
    clip=f'<clipPath id="{cid}"><rect x="-20" y="-400" width="{w+40}" height="{400+wl}"/></clipPath>' if not below else ''
    cl=f' clip-path="url(#{cid})"' if not below else ''
    return f'<g transform="{tr}" {extra}>{clip}<g{cl}>{g}</g></g>'
