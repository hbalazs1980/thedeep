# 2026-12-20 manual chapter "Chart marks": cut every mark out of the gen59 shots, enlarged
# (nearest neighbour). run after gen59.py hu|en: python3 test/doc/crop59.py
from PIL import Image
D='/tmp/sub/docs/img/'
def cut(src,box,name,l,z=2):
    im=Image.open(src).crop(box); im=im.resize((im.width*z,im.height*z),Image.NEAREST)
    im.save(D+'v59_%s_m_%s.png'%(l,name))
def c(cx,cy,w=48,h=36): return (cx-w//2,cy-h//2,cx+w//2,cy+h//2)
for l in ('hu','en'):
    T='/tmp/c59_%s/tab.png'%l; O='/tmp/c59_%s/taboff.png'%l; C='/tmp/c59_%s/cab.png'%l
    X='/tmp/c59b_%s/x1.png'%l; B='/tmp/c59b_%s/bridge.png'%l
    cut(O,c(274,341,52,44),'own',l)
    cut(T,c(287,257),'target',l)
    cut(O,c(255,239),'war',l)
    cut(T,c(255,239),'hunt',l)
    cut(T,c(339,319),'enemy',l)
    cut(T,c(171,407),'ally',l)
    cut(T,c(377,419),'hosp',l)
    cut(T,c(189,305),'plane',l)
    cut('/tmp/sub/docs/img/v55_%s_tabtorp.png'%l,c(309,293,28,14),'torp',l,3)   # gen59's torpedo touches the own-boat frame
    cut(T,c(209,385,28,24),'etorp',l,3)
    cut(T,(140,226,212,270),'mines',l)
    cut('/tmp/sub/docs/img/v26_%s_mapaid.png'%l,(10,346,240,376),'port',l)
    cut(X,c(137,445),'wp',l)
    cut('/tmp/sub/docs/img/v14_%s_spmap.png'%l,c(311,301),'spot',l)
    cut(X,(64,140,172,196),'land',l)
    cut(T,(464,140,704,538),'compass',l,1)
    # cabin chart table
    k=lambda cx,cy,w=24,h=20: (cx-w//2,cy-h//2,cx+w//2,cy+h//2)
    cut(C,k(608,418,32,24),'c_own',l,3)
    cut(C,k(620,356),'c_target',l,3)
    cut(C,k(598,347),'c_war',l,3)
    cut(C,k(578,397),'c_war2',l,3)
    cut(C,k(545,463),'c_ally',l,3)
    cut(C,k(679,470),'c_hosp',l,3)
    cut(C,k(655,398),'c_sink',l,3)
    cut(C,k(568,444),'c_torp',l,3)
    cut(C,k(552,388),'c_plane',l,3)
    cut(C,(512,322,704,552),'c_chart',l,2)
