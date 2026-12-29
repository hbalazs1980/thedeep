import wave,array,numpy as np
from PIL import Image
w=wave.open('/tmp/dt/iv.wav');c=w.getnchannels();r=w.getframerate();x=np.array(array.array('h',w.readframes(w.getnframes())),float).reshape(-1,c)
h=r//10; print('peak',[int(np.abs(x[i:i+h]).max())//50 for i in range(0,int(12*r),h)]); print('rms ',[int(x[i:i+h].std())//10 for i in range(0,int(12*r),h)],'max',np.abs(x).max())
m=x.mean(1); n=4096; st=r//50; S=np.array([np.log10(1+np.abs(np.fft.rfft(m[i:i+n]*np.hanning(n)))[:int(3000*n/r)]) for i in range(0,int(12*r)-n,st)]).T[::-1]
S=(S-2.5)/(S.max()-2.5)*255; Image.fromarray(np.clip(S,0,255).astype('uint8')).resize((1500,600)).save('/tmp/dt/spec.png')
