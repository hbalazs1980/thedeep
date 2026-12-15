# figure shots for the manual (cabin with the lamp row, radar not transmitting / transmitting)
# test/fig_hu.src, test/fig_en.src  (head = radar_*.src up to the empty sea)
def key(o,k,w=40,hold=14): o += [f'down {k}',f'wait {hold}',f'up {k}',f'wait {w}']
for lang in ('hu','en'):
    L=open(f'/tmp/sub/test/radar_{lang}.src').read().split('\n')
    i=L.index('shot r_no.ppm')
    o=L[:i-5]                      # up to (not incl.) the first Y press
    o += ['pokes mis_no 24',
          'pokes ships+0 1 0 0 200 62 0 176 54 64 0 0 0 0 0 0 0 0',
          'pokes ships+17 0 0 0 0 0 0 0 0 0 0 0 0 0 50 0 5 0',
          'pokes ships+34 2 0 0 8 62 0 144 51 64 0 0 0 0 0 0 0 0',
          'pokes ships+51 0 0 0 0 0 0 0 0 0 0 0 0 0 50 0 5 0','wait 30']
    key(o,33,60)                   # ; echo sounder on
    key(o,'00',120)                # N: X4
    o += ['shot c_cab.ppm']
    key(o,'00',60)                 # back to X1
    key(o,12,100)                  # Y: radar view, not transmitting
    o += ['shot c_radoff.ppm']
    key(o,46,160)                  # SPACE: transmit
    o += ['shot c_radon.ppm']
    key(o,12,100)                  # Y: back to the bridge, still transmitting
    o += ['shot c_tx.ppm','peeks rad_tx 1']
    key(o,10,60)                   # U: transmitter off
    key(o,33,60)                   # ; sounder off
    o += ['shot c_off.ppm','peeks rad_tx 1','peeks echo_on 1']
    open(f'/tmp/sub/test/fig_{lang}.src','w').write('\n'.join(o)+'\n')
