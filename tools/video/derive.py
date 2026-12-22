import json,sys,re
NUM={'cero':'0','un':'1','uno':'1','dos':'2','tres':'3','cuatro':'4','cinco':'5','seis':'6','siete':'7','ocho':'8','nueve':'9','doce':'12','trece':'13','veintiuno':'21'}
def norm(z):
    z=z.strip(',.¿?¡!:;').lower()
    for a,b in [('á','a'),('é','e'),('í','i'),('ó','o'),('ú','u')]: z=z.replace(a,b)
    return z
def wmatch(a,b):
    a,b=norm(a),norm(b)
    if a==b: return True
    return NUM.get(a)==NUM.get(b) or NUM.get(a)==b or a==NUM.get(b)
def derive(topic):
    ws=json.load(open(f"/home/ubuntu/videos/{topic}/words.json"))
    lines=[l.strip() for l in open(f"/home/ubuntu/videos/{topic}/lines.txt") if l.strip()]
    out=[];pos=0
    for l in lines:
        first=l.split()[0]
        # anchor start: first word (skip up to 60 words)
        fi=None
        for k in range(pos,min(pos+60,len(ws))):
            if wmatch(ws[k][0],first):fi=k;break
        assert fi is not None,(topic,first)
        # anchor end: match last sentence word by word (up to 8 words), scanning forward
        sentences=re.split(r'[.!?]\s+',l)
        last=sentences[-1]
        lwords=[w for w in last.split() if w][-8:]
        best=None
        for k in range(fi,len(ws)):
            if wmatch(ws[k][0],lwords[0]):
                ok=True
                for j,w2 in enumerate(lwords[1:],1):
                    if k+j>=len(ws) or not wmatch(ws[k+j][0],w2): ok=False;break
                if ok: best=k+len(lwords)-1;break
        if best is None:
            # fallback: single last word
            for k in range(fi,len(ws)):
                if wmatch(ws[k][0],lwords[-1]):best=k;break
        assert best is not None,(topic,'end',l)
        s=ws[fi][1];e=ws[best][2]
        out.append([round(s+0.30,2),round(e-s+0.25,2)])
        pos=best+1
    print(topic,json.dumps(out))
    print("END",round(out[-1][0]+out[-1][1]+1.2,2))
for t in sys.argv[1:]: derive(t)
