# cut.py [out.mp4] : captions, text cards and the cut of the demo video from the segments of film.py (jobs run four at a time)
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
S = '/tmp/nv/seg/'; O = '/tmp/nv/cut/'; os.makedirs(O, exist_ok=True); FONT = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
B = os.environ.get('BUILD', '313')
K = lambda *t: ('card',) + t
P = [K('THE DEEP', 'Tengeralattjáró-szimulátor Enterprise 128-ra', 'Málta, 1940–1944 · bemutató · BUILD ' + B),
 ('splash', 0, 125), ('menu',), ('cine',), ('brief',),
 K('Az őrjárat indul', 'Málta, Grand Harbour'), ('port',), ('harb',), ('dive',), ('tap',), ('hydock',), ('echz',), ('floor', 60, None), ('bot', 170, None),
 K('Hírek a konvojról', 'titkosszolgálati jelentés érkezik'), ('ultra',), ('chmsg', 60, 226),
 K('Támadás', 'periszkópmélységen a konvoj útjában'), ('wake',), ('fan', 40, None), ('att',), ('sink',), ('dir',), ('far',),
 K('A vadászból üldözött lesz', '34 m mélyen, a kísérők fölöttünk'), ('dc', 80, None), ('oil',),
 K('A part mentén', 'szkúnerek, halászbárkák, repülők'), ('sch',), ('life',), ('radio',), ('air', 0, 690), ('wx_calm',), ('wx_gale',), ('wx_fog',),
 K('Éjszaka', 'hold, radar, világítótornyok, parti célpontok'), ('light',), ('moon',), ('dark',), ('dr1',), ('dr2', 110, None), ('nhit', 0, 90), ('nhit', 440, None), ('waken',), ('train',),
 K('Kiképzés', 'tizennyolc lecke, lépésről lépésre'), ('lmenu',), ('le12',), ('le11',), ('le17',), ('le15',), ('le15b',),
 K('Különleges bevetések', 'hat egyedi feladat külön kitüntetésekért'), ('list',), ('photo',), ('mines',), ('char',), ('char2', -390, None), ('raid', 130, None), ('raid2',),
 K('Hazatérés', 'értékelés, újság, kitüntetések'), ('deb',), ('route0',), ('route',), ('news',), ('uni',), ('flag',),
 K('THE DEEP', 'Enterprise 128 · 128 KB RAM-tól · magyar és angol nyelven', '35 karrierküldetés · 6 különleges bevetés · 18 kiképzési lecke')]
SOFT = {'splash', 'menu', 'deb', 'route0', 'route'}          # no cut mark between these
V = ['-c:v', 'libx264', '-crf', '18', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '25', '-video_track_timescale', '12800', '-c:a', 'aac', '-b:a', '160k', '-ar', '44100', '-ac', '2']
run = lambda a: subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y'] + a, check=True)
def text(n, i, t, size, col, y, en=''):
    f = O + '%s_%d.txt' % (n, i); open(f, 'w').write(t); return "drawtext=expansion=none:fontfile=%s:textfile=%s:fontsize=%d:fontcolor=%s:x=(w-text_w)/2:y=%s%s" % (FONT, f, size, col, y, en)
def piece(a):
    k, p = a; n = 'p%02d' % k; f = O + n + '.mp4'
    if p[0] == 'card':
        d = 5 if k in (0, len(P) - 1) else 3
        vf = [text(n, i, t, 90 if i == 0 else 44, '0xFFA040' if i == 0 else 'white', 480 if i == 0 else 620 + i * 70) for i, t in enumerate(p[1:])] + ['fade=t=in:d=0.25', 'fade=t=out:st=%.2f:d=0.25' % (d - .25)]
        run(['-f', 'lavfi', '-i', 'color=c=black:s=1536x1300:r=25:d=%d' % d, '-f', 'lavfi', '-i', 'anullsrc=r=44100:cl=stereo', '-t', str(d), '-vf', ','.join(vf)] + V + [f]); return f, d
    s = p[0]; J = json.load(open(S + s + '.json')); N = J['n']; a, b = (p[1], p[2]) if len(p) > 1 else (0, None); b = N if b is None else min(b, N); a = max(0, N + a) if a < 0 else a; L = b - a
    vf = ['trim=start_frame=%d:end_frame=%d' % (a, b), 'setpts=PTS-STARTPTS', 'scale=1536:1200:flags=neighbor', 'pad=1536:1300:0:0:black']
    for i, (x, t) in enumerate(J['caps']):
        e = J['caps'][i + 1][0] if i + 1 < len(J['caps']) else 10 ** 9; x, e = max(x, a), min(e, b)
        if x < e and t: vf.append(text(n, i, t, min(42, int(1480 / (.6 * len(t)))), 'white', '1250-text_h/2', ":enable='between(n,%d,%d)'" % (x - a, e - a - 1)))
    soft = lambda j: P[k][0] in SOFT and 0 <= j < len(P) and P[j][0] in SOFT
    if not soft(k - 1): vf.append('fade=t=in:st=0:d=0.25')
    if not soft(k + 1): vf.append('fade=t=out:st=%.2f:d=0.25' % (L / 25 - .25))
    af = 'atrim=start=%.3f:end=%.3f,asetpts=PTS-STARTPTS,aresample=44100,afade=t=in:st=0:d=0.15,afade=t=out:st=%.2f:d=0.15,apad' % (a / 25, b / 25, L / 25 - .15)
    run(['-i', S + s + '.mkv', '-i', S + s + '.wav', '-vf', ','.join(vf), '-af', af, '-t', '%.2f' % (L / 25)] + V + [f]); return f, L / 25
with ThreadPoolExecutor(4) as T: R = list(T.map(piece, enumerate(P)))
t = 0
for (f, d), p in zip(R, P): print('%d:%04.1f %5.1f %s' % (t // 60, t % 60, d, p[:2] if p[0] == 'card' else p[0])); t += d
open(O + 'list.txt', 'w').write(''.join("file '%s'\n" % f for f, _ in R)); out = sys.argv[1] if len(sys.argv) > 1 else '/tmp/nv/THEDEEP.mp4'
run(['-f', 'concat', '-safe', '0', '-i', O + 'list.txt', '-c', 'copy', '-movflags', '+faststart', out]); print('%.1f s' % t, os.path.getsize(out) // 1024, 'KB')
