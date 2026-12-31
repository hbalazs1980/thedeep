import sys; from nlib2 import *
# into a mission, then ESC + M: the menu picture again, long idle, then a new mission
ram=int(sys.argv[1]); e=game(ram,'hu',15,'tsb'); print('mission',e.b('title_mode'))
e.key('ESC',400); e.key('M',2500); print('menu',e.b('title_mode')); e.shot('tsb_%d_a'%ram)
e.w(3000); e.shot('tsb_%d_b'%ram); d=e.b('sub_depth'); print('alive',e.b('title_mode'),d)
e.goto(0); e.key('SPACE',1500)
for i in range(12):
    if e.b('title_mode')==0: break
    e.key('SPACE',900)
print('again',e.b('title_mode'),i); e.w(500); e.shot('tsb_%d_c'%ram); print(e.d); e.p.kill()
