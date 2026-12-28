import sys,shutil; sys.path.insert(0,'/tmp/bot'); import emu
bd,pad,N,ram=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]); bad=0; FB=list(open(bd+'/build/thedeep.com','rb').read()[0xA4:0xA7]); c0=shutil.copy
def cp(a,b):
    a=a.replace('/tmp/sub/build/',bd+'/build/'); c0(a,b)
    if a.endswith('.com') and pad:
        q=bytearray(open(a,'rb').read()); n=q[2]|q[3]<<8; n+=pad; q[2],q[3]=n&255,n>>8; q=q+bytes(pad) if pad>0 else q[:pad]; open(b+'/thedeep.com','wb').write(q)
shutil.copy=cp
for i in range(N):
    e=emu.Emu('/tmp/dt/nl_l4_%s_%d_%d'%(bd[-4:],pad,ram),'hu',ram); e.c('wait %d'%(700+(i*7 if len(sys.argv)>5 else 0))); e.c('type              load "file:thedeep.com"|','wait 700'); bad+=e.peek(0x194,3)!=FB; e.p.kill()
print(bd,pad,ram,'failed boots',bad,'of',N)
