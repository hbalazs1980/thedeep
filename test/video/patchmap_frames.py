import sys,glob; sys.path.insert(0,'/tmp/sub/test/doc'); import patchmap, numpy as np
from multiprocessing import Pool
from PIL import Image
def one(p):
    f=np.array(Image.open(p).convert('RGB'))
    if (f[140:540,64:450]==patchmap.SEA).all(axis=2).mean()<0.3: return None
    n=patchmap.patch(f)
    if n: Image.fromarray(f).save(p)
    return p if n else None
if __name__=='__main__':
    fs=sorted(glob.glob(sys.argv[1]))
    with Pool(8) as pl: r=[x for x in pl.map(one,fs,chunksize=20) if x]
    print(len(fs),len(r),r[:1],r[-1:])
