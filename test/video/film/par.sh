# par.sh : lines "script part"; four at a time
xargs -P4 -L1 sh -c 'python3 /tmp/nv/$0.py $1 > /tmp/nv/log_$1.txt 2>&1; echo "== $0 $1"; tail -${T:-14} /tmp/nv/log_$1.txt | cut -c1-300'
