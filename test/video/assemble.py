import json, subprocess, os
O='/tmp/vv/out'
capsA=json.load(open('/tmp/vv/capsA.json'))
caps={}
for seg,n,t in capsA+json.load(open('/tmp/vv/capsC.json')): caps.setdefault(seg,[]).append((n,t))
caps['A4']=[(0,'Torpedótámadás periszkópmélységből a konvoj ellen'),(150,'A ▼ jel a célzási pont: oda kell lőni, ahol a hajó lesz'),(500,'Amikor a ▼ a periszkóp vonalára ér: SPACE, torpedó!'),(600,'A torpedó a vonal mentén fut, a hajó belefut')]
caps['A5']=[(0,'Mélységi bombák: a kísérők vadásznak ránk'),(282,'5: olajat és roncsot lökünk ki, hogy azt higgyék, elsüllyedtünk'),(398,'Bedőltek: a kísérők abbahagyják a vadászatot')]
caps['A1'].append((1240,'Eligazítás, aztán indul az őrjárat'))
caps['A3']=[(n,('L: mélységmérő: a tengerfenék a szalagon' if t.startswith('L:') else t)) for n,t in caps['A3']]
caps['B1']=[(0,'Riadó: repülő közeledik. B: binokulárral megkeressük')]
caps['B2']=[(0,'J: Lewis-géppuska irányzék, ↑ ↓ célzás, SPACE nyomva: tűz'),(262,'Találat! A lángoló gép a tengerbe zuhan és elsüllyed')]
caps['C1']=[(0,'Fedélzeti löveg a felszínen, a konvoj 2 km-re'),(110,'G: löveg-irányzék, ↓: lőtáv 1950 m, SPACE: tűz'),(400,'Találat: a tanker ég. Közben a kísérők ránk lőnek')]
D={'A':'/tmp/rg/vidA_1024','B':'/tmp/rg/vidB_1024','C':'/tmp/rg/vidC_1024'}
def cnt(seg): return len([f for f in os.listdir(D[seg[0]]) if f.startswith(seg+'_')])
caps['C1']+=[(n,t) for g,n,t in json.load(open('/tmp/vv/capsC.json')) if g=='C1' and t.startswith('D:')]
K=lambda *t: ('card',list(t))
pieces=[('A1',0,75),('A1',160,260),('A1',330,420),('A1',540,600),('A1',800,960),('A1',1280,1400),
 K('Az őrjárat indul','Szabad őrjárat Málta előtt, délelőtt'),('A2',0,None),('A3',0,560),
 K('Később','70 m mélyen, a konvojt keressük'),('A3',848,1230),
 K('Megvan a konvoj','periszkópmélységen, támadóállásban'),('A4',0,260),('A4',480,None),('A4b',0,300),K('Kicsivel később','a teherhajó elsüllyed'),('A4b',640,940),
 K('A támadás után','mélyre merülünk, a kísérők vadásznak ránk'),('A5',0,600),
 K('Új jelenet','a felszínen, a konvoj 2 km-re'),('C0',0,None),
 K('Új jelenet','légitámadás a felszínen'),('B1',0,None),
 K('Közeledik a gép','a Lewis-géppuskához'),('B2',0,None),
 K('Új jelenet','párbaj a fedélzeti löveggel'),('C1',0,950)]
FONT='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
parts=[]
def card(name,lines,secs=4):
    tf=[]
    for i,l in enumerate(lines):
        p='%s/%s_%d.txt'%(O,name,i); open(p,'w').write(l); tf.append(p)
    dt=','.join("drawtext=fontfile=%s:textfile=%s:fontsize=%d:fontcolor=%s:x=(w-text_w)/2:y=%d"%(FONT,p,(90 if i==0 else 44),('0xFFA040' if i==0 else 'white'),(480 if i==0 else 620+i*70)) for i,p in enumerate(tf))
    f='%s/%s.mp4'%(O,name)
    subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-f','lavfi','-i','color=c=black:s=1536x1300:r=25:d=%d'%secs,'-f','lavfi','-i','anullsrc=r=44100:cl=stereo','-t',str(secs),'-vf',dt,'-c:v','libx264','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k',f],check=True)
    return f
parts.append(card('title',['THE DEEP','Tengeralattjáró-szimulátor Enterprise 128-ra','Málta, 1940–1944 · bemutató']))
for k,pc in enumerate(pieces):
    if pc[0]=='card': parts.append(card('k%02d'%k,pc[1],3)); continue
    seg,a,b=pc
    if os.environ.get('ONLY') and k not in [int(v) for v in os.environ['ONLY'].split(',')]: parts.append('%s/p%02d.mp4'%(O,k)); continue   # keep the other pieces as built
    n=cnt(seg); b=n if b is None else b
    L=b-a
    cl=[(x,t) for x,t in caps.get(seg,[])]
    # captions active in [a,b)
    act=[]
    for i,(x,t) in enumerate(cl):
        e=cl[i+1][0] if i+1<len(cl) else 10**9
        s0=max(x,a); e0=min(e,b)
        if s0<e0: act.append(((s0-a)/25,(e0-a)/25,t))
    if not act and cl:
        prev=[t for x,t in cl if x<=a]
        if prev: act.append((0,L/25,prev[-1]))
    vf=['scale=1536:1200:flags=neighbor','pad=1536:1300:0:0:black']
    for i,(t0,t1,t) in enumerate(act):
        p='%s/c_%d_%d.txt'%(O,k,i); open(p,'w').write(t)
        vf.append("drawtext=fontfile=%s:textfile=%s:fontsize=40:fontcolor=white:x=(w-text_w)/2:y=1228:enable='between(t,%.2f,%.2f)'"%(FONT,p,t0,t1))
    # a cut: every piece fades through black (Balazs: a jump must show)
    d=0.25; A1=lambda j: 0<=j<len(pieces) and pieces[j][0] in ('A1','A2','A3') and not (pieces[j]==('A3',848,1230))
    if not (A1(k) and A1(k-1)): vf.append('fade=t=in:st=0:d=%.2f'%d)      # menus: no cut mark (his wish)
    if not (A1(k) and A1(k+1)): vf.append('fade=t=out:st=%.2f:d=%.2f'%(L/25-d,d))
    f='%s/p%02d.mp4'%(O,k)
    subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-framerate','25','-start_number',str(a),'-i','%s/%s_%%04d.ppm'%(D[seg[0]],seg),
        '-ss','%.2f'%(a/25),'-t','%.2f'%(L/25),'-i','%s/%s.wav'%(D[seg[0]],seg),
        '-vf',','.join(vf),'-af','afade=t=in:st=0:d=0.15,afade=t=out:st=%.2f:d=0.15'%(L/25-0.15),'-frames:v',str(L),'-c:v','libx264','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k','-ar','44100','-ac','2','-shortest',f],check=True)
    parts.append(f); print(f,L)
parts.append(card('end',['THE DEEP','Enterprise 128 · 128 KB RAM, Z80','A kiképzés 10 leckéje a játékban']))
open(O+'/list.txt','w').write(''.join("file '%s'\n"%p for p in parts))
subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-f','concat','-safe','0','-i',O+'/list.txt','-c:v','libx264','-crf','23','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k',O+'/THEDEEP_teljes_bemutato.mp4'],check=True)
