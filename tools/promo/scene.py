import random, math
from ships import sil
def bomber(x, y, w, rot, col):
    """Blenheim from the front: two engines (British: the searchlight and flak are Italian)"""
    return (f'<g transform="translate({x},{y}) rotate({rot}) scale({w/100})" fill="{col}"><path d="M-50 -5 L-8 1 L8 1 L50 -5 L50 -3.5 L8 6 L-8 6 L-50 -3.5Z"/>'
            '<ellipse cx="0" cy="1" rx="6" ry="8"/><circle cx="-17" cy="1" r="4.6"/><circle cx="17" cy="1" r="4.6"/>'
            '<path d="M-1.2 -16 L1.2 -16 L1.8 -4 L-1.8 -4Z"/><path d="M-15 -7.5 H15 V-6 H-15Z"/>'
            '<g fill="none" stroke="#cfe6ff" stroke-opacity=".35" stroke-width=".7"><circle cx="-17" cy="1" r="9"/><circle cx="17" cy="1" r="9"/></g></g>')


def scene(p, W=1000, H=1040, reticle=True, k=0.42, night=False):
    """Painted 80s box-art scene. p = id prefix. night = the moonlit drawing of the poster (BUILD 364), else the sunset (J-card)."""
    R=random.Random(7)
    SY=760
    U=lambda y, _k=k: SY+(y-SY)*_k
    o=[]
    o.append(f'''<defs>
<linearGradient id="{p}sky" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#07061c"/><stop offset=".28" stop-color="#1d1450"/>
 <stop offset=".52" stop-color="#5a1f6e"/><stop offset=".72" stop-color="#b8325f"/>
 <stop offset=".88" stop-color="#f2683c"/><stop offset="1" stop-color="#ffb347"/></linearGradient>
<linearGradient id="{p}sun" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#fff3a0"/><stop offset=".45" stop-color="#ffb13b"/><stop offset="1" stop-color="#ff3d6e"/></linearGradient>
<linearGradient id="{p}sea" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#2a4f86"/><stop offset=".08" stop-color="#173a6a"/>
 <stop offset=".45" stop-color="#0a2140"/><stop offset="1" stop-color="#020812"/></linearGradient>
<radialGradient id="{p}glow" cx=".5" cy=".5" r=".5">
 <stop offset="0" stop-color="#fff" stop-opacity=".95"/><stop offset=".15" stop-color="#ffe9a8" stop-opacity=".8"/>
 <stop offset=".5" stop-color="#ffb347" stop-opacity=".25"/><stop offset="1" stop-color="#ffb347" stop-opacity="0"/></radialGradient>
<radialGradient id="{p}fire" cx=".5" cy=".7" r=".6">
 <stop offset="0" stop-color="#fff6c0"/><stop offset=".35" stop-color="#ffc23d"/><stop offset=".7" stop-color="#ff5a1f"/><stop offset="1" stop-color="#ff5a1f" stop-opacity="0"/></radialGradient>
<radialGradient id="{p}smoke" cx=".5" cy=".5" r=".5">
 <stop offset="0" stop-color="#140c18" stop-opacity=".95"/><stop offset=".7" stop-color="#2a1628" stop-opacity=".7"/><stop offset="1" stop-color="#2a1628" stop-opacity="0"/></radialGradient>
<linearGradient id="{p}beam" x1="0" y1="1" x2="0" y2="0">
 <stop offset="0" stop-color="#fffbe0" stop-opacity=".55"/><stop offset="1" stop-color="#fffbe0" stop-opacity="0"/></linearGradient>
<linearGradient id="{p}ray" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#9fe3ff" stop-opacity=".22"/><stop offset="1" stop-color="#9fe3ff" stop-opacity="0"/></linearGradient>
<linearGradient id="{p}rim" x1="0" y1="0" x2="0" y2="1">
 <stop offset="0" stop-color="#7fe0ff"/><stop offset="1" stop-color="#1a6080"/></linearGradient>
<mask id="{p}sunmask"><rect x="0" y="0" width="{W}" height="{H}" fill="#fff"/>''')
    y=560; h=3
    while y<SY:
        o.append(f'<rect x="0" y="{y}" width="{W}" height="{h:.1f}" fill="#000"/>')
        y+=h+14-h*0.6; h*=1.35
    o.append('</mask></defs>')
    if night:
        d=''.join(o)
        for a,b in [('#1d1450','#08173f'),('#5a1f6e','#0d3468'),('#b8325f','#17608f'),('#f2683c','#3aa0b4'),('"1" stop-color="#ffb347"/></linearGradient>\n<linearGradient id="'+p+'sun"','"1" stop-color="#b9ecdc"/></linearGradient>\n<linearGradient id="'+p+'sun"'),
                    ('#fff3a0','#ffffff'),('#ffb13b','#e6f4ff'),('#ff3d6e','#8fc4e8'),('#2a4f86','#1c6a86'),('#173a6a','#0d4562'),('#0a2140','#06263c')]:
            assert d.count(a)==1,a
            d=d.replace(a,b)
        o=[d]
    o.append(f'<rect width="{W}" height="{SY}" fill="url(#{p}sky)"/>')
    for i in range(160):
        x=R.uniform(0,W); yy=R.uniform(0,430)**1.0; r=R.choice([.8,.8,1,1.2,1.8])
        o.append(f'<circle cx="{x:.0f}" cy="{yy:.0f}" r="{r}" fill="#fff" opacity="{R.uniform(.35,1)*(1-yy/520):.2f}"/>')
    # retro sun
    o.append(f'<circle cx="640" cy="{SY}" r="270" fill="url(#{p}sun)" mask="url(#{p}sunmask)"/>')
    if night:   # seas of the moon
        for (x,y,q) in [(560,600,34),(610,565,24),(735,610,40),(690,545,18),(545,670,26),(800,690,30)]:
            o.append(f'<ellipse cx="{x}" cy="{y}" rx="{q}" ry="{q*.72:.0f}" fill="#7fb4dc" opacity=".28" mask="url(#{p}sunmask)"/>')
    else:
        # star shell
        o.append(f'<path d="M120 590 C 118 620, 116 660, 114 700" stroke="#ffe2b0" stroke-opacity=".35" stroke-width="3" fill="none" stroke-dasharray="2 7"/>')
        o.append(f'<circle cx="120" cy="580" r="110" fill="url(#{p}glow)"/><circle cx="120" cy="580" r="7" fill="#fff"/>')
        o.append(f'<path d="M120 540 L124 576 L158 580 L124 584 L120 622 L116 584 L82 580 L116 576Z" fill="#fff" opacity=".9"/>')
    # distant land: Sicily
    land='M0 {y} L0 690 L40 676 L80 684 L120 660 L150 640 L178 650 L210 628 L250 655 L290 668 L300 {y}Z'.format(y=SY)
    o.append(f'<path d="{land}" fill="{"#0c3456" if night else "#3b1b4f"}" opacity=".85"/>')
    o.append(f'<path d="M0 {SY} L0 720 L60 712 L110 724 L170 716 L190 740 L230 {SY}Z" fill="{"#071f3a" if night else "#2a1240"}"/>')
    # searchlight from destroyer
    o.append(f'<polygon points="360,712 20,180 140,140" fill="url(#{p}beam)"/>')
    o.append(f'<polygon points="360,712 470,40 560,60" fill="url(#{p}beam)" opacity=".6"/>')
    if night:   # bombers in the searchlight, flak
        for (x,y,q) in [(60,610,13),(205,545,11),(395,600,14),(440,560,10),(120,655,9)]:
            o.append(f'<circle cx="{x}" cy="{y}" r="{q*2.4:.0f}" fill="url(#{p}glow)"/><path d="M{x} {y-q} L{x+2} {y-2} L{x+q} {y} L{x+2} {y+2} L{x} {y+q} L{x-2} {y+2} L{x-q} {y} L{x-2} {y-2}Z" fill="#fff"/>')
        o.append(bomber(285,578,125,-7,'#04101f')+bomber(130,568,95,-5,'#04101f')+bomber(415,640,72,-6,'#04101f'))
    # smoke plume of tanker
    for i in range(14):
        cx=700-i*12+R.uniform(-8,8); cy=690-i*32; r=26+i*7
        o.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r}" fill="url(#{p}smoke)"/>')
    # ships
    SC='#030c18' if night else '#12081e'
    o.append(sil('freighter',890,SY,.42,SC,p+'c1',flip=True))
    o.append(sil('tanker',700,SY,.72,SC,p+'c2',flip=True))
    o.append(sil('ldd',330,SY,.85,SC,p+'c3',flip=True))
    # fire on tanker
    for (x,w,hh) in [(660,70,90),(700,90,130),(745,60,80),(620,40,55)]:
        o.append(f'<ellipse cx="{x}" cy="{SY-30-hh/3:.0f}" rx="{w/2}" ry="{hh/2}" fill="url(#{p}fire)"/>')
    o.append(f'<path d="M662 {SY-14} q8 -60 20 -40 q6 -50 18 -82 q10 40 16 70 q10 -30 22 -24 q4 30 6 76Z" fill="#ffd23d" opacity=".9"/>')
    # torpedo hit water column at bow
    o.append(f'<path d="M790 {SY} q-14 -90 -4 -150 q8 30 12 0 q10 40 10 -10 q12 60 6 160Z" fill="#fff4dc" opacity=".85"/>')
    # surface
    o.append(f'<rect x="0" y="{SY}" width="{W}" height="{H-SY}" fill="url(#{p}sea)"/>')
    for i in range(10):
        yy=SY+4+i*i*2.2; ww=260-i*20
        o.append(f'<rect x="{640-ww/2+R.uniform(-30,30):.0f}" y="{yy:.0f}" width="{ww}" height="{2+i*.3:.1f}" fill="{"#dff4ff" if night else "#ffb347"}" opacity="{.55-i*.05:.2f}"/>')
    o.append(f'<line x1="0" y1="{SY}" x2="{W}" y2="{SY}" stroke="{"#d6fbff" if night else "#ffd9a0"}" stroke-width="2.5" opacity=".9"/>')
    # god rays
    for i in range(9):
        x=R.uniform(0,W); w=R.uniform(20,70); d=R.uniform(-120,120)
        o.append(f'<polygon points="{x:.0f},{SY} {x+w:.0f},{SY} {x+w+d+60:.0f},{H} {x+d-40:.0f},{H}" fill="url(#{p}ray)"/>')
    # depth charges sinking + explosion
    for (x,y) in [(250,U(880)),(300,U(960)),(205,U(930))]:
        o.append(f'<g transform="translate({x},{y}) rotate(15)"><rect x="-9" y="-12" width="18" height="24" rx="4" fill="#0a0f18" stroke="#5aa8c8" stroke-width="1.2"/></g>')
        for k in range(5):
            if night and y-20-k*14<SY+6: continue   # no bubbles above the water
            o.append(f'<circle cx="{x+R.uniform(-6,6):.0f}" cy="{y-20-k*14:.0f}" r="{2+R.random()*2:.1f}" fill="none" stroke="#bfefff" stroke-opacity=".5"/>')
    o.append(f'<circle cx="180" cy="{U(1030)}" r="50" fill="#dff6ff" opacity=".18"/><circle cx="180" cy="{U(1030)}" r="28" fill="#fff" opacity=".25"/>')
    for k in range(40):
        a=R.uniform(0,6.28); d=R.uniform(15,75)
        o.append(f'<circle cx="{180+math.cos(a)*d:.0f}" cy="{U(1030)+math.sin(a)*d*.8:.0f}" r="{R.uniform(1.5,6):.1f}" fill="none" stroke="#e8fbff" stroke-opacity=".6"/>')
    # torpedo tracks
    for (x2,y2) in [(760,U(800)),(840,U(820))]:
        x1,y1=(610 if night else 560),U(1050)
        for k in range(26):
            t=k/25; x=x1+(x2-x1)*t+R.uniform(-5,5); y=y1+(y2-y1)*t+R.uniform(-5,5)
            o.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{1.5+R.random()*3.5:.1f}" fill="none" stroke="#e8fbff" stroke-opacity="{.25+.5*t:.2f}"/>')
        a=math.degrees(math.atan2(y2-y1,x2-x1))
        o.append(f'<g transform="translate({x2},{y2}) rotate({a:.0f})"><rect x="-22" y="-4" width="34" height="8" rx="4" fill="#d9e4ea"/><rect x="-26" y="-6" width="5" height="12" fill="#8aa"/></g>')
    sc=1.3 if night else 1.05   # night: the periscope reaches the surface
    # submarine, rim lit
    o.append(sil('uclass',330,U(1080),sc,'url(#'+p+'rim)',p+'s0',below=True,extra='opacity=".9" transform-origin="0 0"'))
    o.append(f'<g transform="translate(3,4)">'+sil('uclass',330,U(1080),sc,'#06121c',p+'s1',below=True)+'</g>')
    for k in range(18):
        if night and U(960)-k*7<SY+6: continue
        o.append(f'<circle cx="{350+R.uniform(-25,25):.0f}" cy="{U(960)-k*7:.0f}" r="{R.uniform(1.5,4):.1f}" fill="none" stroke="#cdf3ff" stroke-opacity=".45"/>')
    # seabed
    bed=f'M0 {H} L0 {U(1230)} '+' '.join(f'L{x} {U(1230)+R.uniform(-20,15):.0f}' for x in range(40,W+40,40))+f' L{W} {H}Z'
    o.append(f'<path d="{bed}" fill="#02060c"/>')
    if reticle:
        cx,cy,r=700,690,175
        o.append(f'<g stroke="#e9fff2" stroke-opacity=".55" fill="none" stroke-width="2"><circle cx="{cx}" cy="{cy}" r="{r}"/>'
                 f'<line x1="{cx-r}" y1="{cy}" x2="{cx-30}" y2="{cy}"/><line x1="{cx+30}" y1="{cy}" x2="{cx+r}" y2="{cy}"/>'
                 f'<line x1="{cx}" y1="{cy-r}" x2="{cx}" y2="{cy-30}"/>'
                 + ''.join(f'<line x1="{cx+k*25}" y1="{cy-6}" x2="{cx+k*25}" y2="{cy+6}"/>' for k in range(-6,7) if k)
                 + '</g>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" preserveAspectRatio="xMidYMid slice" width="100%" height="100%">'+''.join(o)+'</svg>'
if __name__=='__main__':
    open('scene_test.svg','w').write(scene('t'))
