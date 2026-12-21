import sys; lang=sys.argv[1]; sys.argv=['x',lang,'Z']
exec(open('/tmp/sub/test/doc/gen62.py').read().split("if 'A' in parts")[0])
from PIL import Image
e,d=start('F',35,5,0xFF,0x0E1A,87,[])
e.key('UP',30); e.key('SPACE',400); e.shot('fin'); e.p.kill()
Image.open(d+'/fin.png').convert('RGB').crop((64,138,704,538)).save('/tmp/sub/docs/img/uni/%s_final.png'%lang)
