# manual picture of BUILD 305 (CONTINUE CAREER menu): v105_<lang>_cont.png : python3 test/doc/gen105.py hu|en
import sys, shutil
sys.path.insert(0, '/tmp/dt'); from nlib import *
lang = sys.argv[1]; e = game(1024, lang, 9, 'g105', stop='menu'); e.goto(0); e.key('SPACE', 400)
e.shot('cont'); shutil.copy(e.d + '/cont.png', '/tmp/sub/docs/img/v105_%s_cont.png' % lang); e.p.kill()
