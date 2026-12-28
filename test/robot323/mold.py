# mold.py dir script args.. : a robot on another build
import sys,shutil,re; bd=sys.argv[1]+'/build/'; sys.path.insert(0,'/tmp/bot'); sys.path.insert(0,'/tmp/sub/test/doc'); sys.path.insert(0,'/tmp/dt')
import emu
c=shutil.copy; shutil.copy=lambda a,b:c(str(a).replace('/tmp/sub/build/',bd),b)
for x in open(bd+'m.sym'):
    m=re.match(r'([\w.]+): EQU 0x([0-9A-F]+)',x)
    if m: emu.SYM[m.group(1)]=int(m.group(2),16)
sys.argv=sys.argv[2:]; exec(compile(open(sys.argv[0]).read(),sys.argv[0],'exec'))
