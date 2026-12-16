# old career-mission tests, re-started for the current menus (extra briefing page) in both languages
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for t in ('nd','dfire_hu','land','aid_hu','mine_hu','edge_hu','car1','v6doc_hu','sp2','torp2_hu','radar_hu','hosp_hu'):
    L=open('/tmp/sub/test/%s.src'%t).read().rstrip('\n').split('\n')
    assert L[10]=='pokes dc_seg 0', t
    body=L[11:]
    i=next(j for j,x in enumerate(body) if x.startswith(('pokes','w16','shot')))
    for l in ('hu','en'):
        s=S(l).boot(); s.o.pop()   # drop the closing wait 30 of boot (old scripts go on directly)
        s.p(*body[:i]); s.k(46,300); s.k(46,300); s.noTour(); s.p(*body[i:])
        s.save('dc_%s_%s'%(t.replace('_hu',''),l))
