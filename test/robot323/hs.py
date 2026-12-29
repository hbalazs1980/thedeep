import sys,shutil; sys.path.insert(0,'/tmp/bot'); from emu import Emu,SYM
ram=int(sys.argv[1]); s=ram==128; e=Emu('/tmp/dt/hs_%d'%ram,'hu',ram); shutil.copy('/tmp/dt/new.sav',e.out+'/thedeep1.sav'); shutil.copy('/tmp/dt/lk_0_8/thedeep.car',e.out)
e.c('wait 700','type              load "file:thedeep.com"|','wait %d'%(3000 if s else 1500)); e.key('SPACE',1100 if s else 400); e.poke('dc_seg',0); e.shot('m0')
n=0
for a in sys.argv[2:]: 
    e.key(a,900 if a=='SPACE' else 60)
    if a=="SPACE": n+=1; e.shot("m%d"%n); e.w(500); e.shot("n%d"%n)
