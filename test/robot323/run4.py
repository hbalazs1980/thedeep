# run4.py ram diff lang : the breakthrough missions' patrol, its radio text, and the convoy text of another mission
import sys; sys.path.insert(0,'/tmp/nv')
from film import *
ram,df,lang,mn,ne=int(sys.argv[1]),int(sys.argv[2]),sys.argv[3],int(sys.argv[4]),int(sys.argv[5])
e=game(ram,lang,mn-1,'r4%d%d%s%d%d%d'%(ram,df,lang,mn,ne,__import__('os').getpid())); e.poke('difficulty',df); e.w(40)
rec=e.peek('mis_rec',20)
if ne: e.poke('mis_rec+4',ne)
def sh():
    s=e.peek('ships',340); return [(s[34*k],s[34*k+1],(s[34*k+3]|s[34*k+4]<<8)//100,(s[34*k+6]|s[34*k+7]<<8)//100) for k in range(10) if s[34*k]]
a=sh(); [e.poke('ships+%d'%(34*k),0) for k in range(10)]; e.poke('conv_wait',2,0); e.w(400)
t=bytes(e.peek('m_convoy',34)).split(b'\0')[0]
print(mn,df,lang,ram,'rec',rec[:8],'start',a,'again',sh(),'wait',list(e.peek('conv_wait',2)),t,'lang',e.b('mission_no') if 'mission_no' in e.SYM else ''); e.p.kill()
