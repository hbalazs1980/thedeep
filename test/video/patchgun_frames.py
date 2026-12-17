import sys,glob; sys.path.insert(0,'/tmp/sub/test/doc'); import patchgun2 as patchgun, numpy as np
from multiprocessing import Pool
from PIL import Image
def one(p):
    f=np.array(Image.open(p).convert('RGB'))
    n=patchgun.patch(f)
    if n: Image.fromarray(f).save(p)
    return p if n else None
if __name__=='__main__':
    fs=sorted(glob.glob('/tmp/rg/vid[BC]_1024/*.ppm'))
    with Pool(8) as pl: r=[x for x in pl.map(one,fs,chunksize=50) if x]
    import collections, os, re
    c=collections.Counter(re.sub(r'_\d+\.ppm$','',os.path.basename(x))+'@'+x.split('/')[3] for x in r)
    print(len(fs),len(r),c)
