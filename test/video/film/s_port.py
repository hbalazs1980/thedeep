import sys; from film import *; part = sys.argv[1]
if part == 'port':                                           # the harbour from the dock, chart, keys
    e = game(1024, 'hu', 1, 'vpo'); F = Film(e); noconv(e); calm(e); hour(e, 9); print(e.w16('sub_x'), e.w16('sub_y'), e.b('sub_head+1')); quiet(e)
    F.start('port', 'Málta, Grand Harbour: kifutunk a dokkból'); F.sec(2); F.key('A', 1) if 0 else F.key('Q', 10); F.key('Q', 10); F.cap('Z / X: körbenézünk a hídról'); F.hold('Z', 110); F.sec(1); F.hold('X', 200); F.sec(1); F.key('R', 30)
    F.cap('TAB: a Földközi-tenger középső része, N: nagyítás'); F.key('TAB', 90); [F.key('N', 50) for _ in range(3)]; F.key('TAB', 10); F.end()
    boat(e, 5576, 60403, 176, 4, 0, 1); quiet(e); F.start('harb', 'A kikötő a tenger felől'); F.sec(3); F.hold('Z', 40); F.hold('X', 90); F.sec(1); F.end()
if part == 'light':                                          # lighthouse by night
    e = game(1024, 'hu', 31, 'vlt'); F = Film(e); noconv(e); clr(e); calm(e); e.poke('moon0', 1); boat(e, 9900, 57300, 160, 4); hour(e, 22, 30); boat(e, 9900, 57300, 160, 4); quiet(e)
    F.start('light', 'Éjjel a világítótornyok a valódi jelleget villogják'); F.sec(8); F.end()
print('done', flush=True); e.p.kill()
