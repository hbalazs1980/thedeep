# planes shot down: debriefing line + patrol log column (2026-12-17): dg26_hu / dg26_en
# new career, mission 1 from the dock, pokes 2 ships / 3 planes, mission accomplished,
# then main menu -> LOG: shots deb (debriefing), log (patrol log)
import sys; sys.path.insert(0,'/tmp/sub/test/doc')
from lib import S
for l in ('hu','en'):
    s=S(l).boot()
    s.k(46,60)                       # NEW GAME -> game mode menu
    for _ in range(3): s.k(39,30)    # CAREER
    s.k(46,200).shot('name')
    s.k(46,150).k('3E',150).shot('brief')      # NEW CAREER, name: default 'A', ENTER
    for _ in range(7): s.k(46,250)
    s.noTour().w(300).shot('game')
    # a longer log for the manual (13 missions done; this one becomes the 14th)
    s.p('pokes car_cap 74 46 32 72 65 82 68 89 32 32','pokes car_log 52 0 1 1 81 0 2 1 0 0 0 2 104 0 34 1 73 0 1 1 18 0 1 3 126 0 67 1 0 0 1 1 149 0 3 2 121 0 34 1 118 0 3 1 96 0 2 1 0 0 34 1','pokes mis_no 13','pokes car_rank 2','w16 car_tons 938','w16 car_ships 23')
    s.p('pokes air_k 1','pokes score_n 2','w16 score_t 87').w(50).p('pokes mis_result 1').w(700).shot('deb')
    for i in range(4): s.k(46,300)
    for i in range(4): s.k(46,250)
    s.noTour().w(900).shot('brief2').k('1F',150).k('40',400).shot('m1')
    s.k(39,30).k(39,30).k(46,300).shot('log').k(46,300).shot('hof')
    s.save('dg26_'+l)
