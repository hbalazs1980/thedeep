# manual screenshot scripts (2026-12-16 refresh): building blocks
class S:
    def __init__(s, lang): s.lang=lang; s.o=[]
    def k(s,c,w=40,h=14): s.o += ['down %s'%c,'wait %d'%h,'up %s'%c,'wait %d'%w]; return s
    def w(s,n): s.o.append('wait %d'%n); return s
    def shot(s,n): s.o.append('shot %s.ppm'%n); return s
    def p(s,*l): s.o += list(l); return s
    def boot(s):
        s.o += ['wait 700','type              load "file:thedeep.com"|','wait 150','wait 400','wait 200','wait 100']
        s.k(46,150); s.p('pokes dc_seg 0')
        if s.lang=='en':
            for _ in range(2): s.k(39)     # SETTINGS (item 2 with no career) -> LANGUAGE (page 1 item 1)
            s.k(46,200); s.k(39); s.k(46,180); s.k('1F',60)
            for _ in range(2): s.k('3B')
        s.w(30); return s
    def noTour(s,n=6):
        for _ in range(n): s.p('pokes tr_seen 255','wait 30')
        return s
    def train(s,L):          # from the main menu (item 0): KIKÉPZÉS lesson L, in game
        s.k(46,60); s.k(46,300)
        if L>=5:                      # KIKÉPZÉS page 2 (OTHER PAGE = item 5)
            for _ in range(5): s.k(39,30)
            s.k(46,100); L-=5
        for _ in range(L): s.k(39,30)
        s.k(46,300); s.k(46,80); s.k(46,300); s.k(46,70)
        s.noTour(); s.w(200); return s
    def free(s,vals=(1,1,0,2,0,0,0,0)):   # from the main menu: free patrol; vals = presses per line
        s.k(46,60); s.k(39); s.k(46,60)
        for i,n in enumerate(vals):
            for _ in range(n): s.k(46,30)
            s.k(39,30)
        s.k(46,400); s.k(46,100); s.k(46,500); s.noTour(); s.w(100); return s
    def save(s,name): open('/tmp/sub/test/%s.src'%name,'w').write('\n'.join(s.o)+'\n')
