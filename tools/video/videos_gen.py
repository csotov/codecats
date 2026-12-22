import json, os, base64, subprocess, sys, urllib.request, numpy as np
topic=sys.argv[1]
D=os.path.expanduser(f"~/videos/{topic}")
os.makedirs(D,exist_ok=True)
subprocess.run(["cp",os.path.expanduser(f"~/repos/codecats-fib/tools/video/{topic}/lines.txt"),f"{D}/lines.txt"],check=True)
lines=[l.strip() for l in open(f"{D}/lines.txt") if l.strip()]
K=os.environ["GEMINI_API_KEY"]
u="https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash-lite-tts:generateContent?key="+K
b=json.dumps({"contents":[{"parts":[{"text":"\n\n".join(lines)}]}],"generationConfig":{"responseModalities":["AUDIO"],
    "speechConfig":{"voiceConfig":{"prebuiltVoiceConfig":{"voiceName":"Orus"}}}}}).encode()
r=json.load(urllib.request.urlopen(urllib.request.Request(u,data=b,headers={"Content-Type":"application/json"}),timeout=400))
open(f"{D}/full.pcm","wb").write(base64.b64decode(r["candidates"][0]["content"]["parts"][0]["inlineData"]["data"]))
subprocess.run(["ffmpeg","-y","-loglevel","error","-f","s16le","-ar","24000","-ac","1","-i",f"{D}/full.pcm",f"{D}/full.wav"],check=True)
dur=float(subprocess.run(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",f"{D}/full.wav"],capture_output=True,text=True).stdout)
print("DUR",dur,"lines",len(lines))
from faster_whisper import WhisperModel
m=WhisperModel("small",compute_type="int8")
segs,_=m.transcribe(f"{D}/full.wav",language="es",word_timestamps=True)
ws=[(w.word.strip(),round(w.start,2),round(w.end,2)) for s in segs for w in s.words]
json.dump(ws,open(f"{D}/words.json","w"),ensure_ascii=False)
# energy: find line starts as onsets after gaps >= 0.45s
x=np.frombuffer(subprocess.run(["ffmpeg","-loglevel","error","-i",f"{D}/full.wav","-f","f32le","-ac","1","-ar","24000","-"],capture_output=True).stdout,np.float32)
w=240;n=len(x)//w;r=np.sqrt((x[:n*w].reshape(n,w)**2).mean(1));db=20*np.log10(r+1e-9);thr=db.max()-35
onsets=[];quiet=True;gap=0.0
for k in range(n):
    sp=db[k]>thr
    if sp and quiet and gap>=0.35: onsets.append(k*w/24000)
    if sp:
        if quiet and gap<0.35 and not onsets: onsets=[0.0]
        quiet=False;gap=0.0
    else: gap+=w/24000;quiet=quiet or gap>=0.2
    if not sp: quiet=gap>=0.2
# fallback: also collect every speech-run start
runs=[];cur=None
for k in range(n):
    sp=db[k]>thr
    if sp and cur is None: cur=k*w/24000
    if not sp and cur is not None: runs.append((cur,k*w/24000));cur=None
if cur is not None: runs.append((cur,len(x)/24000))
gaps=[(runs[i][1],runs[i+1][0]-runs[i][1],runs[i+1][0]) for i in range(len(runs)-1)]
print("nruns",len(runs),"big gaps",[(round(a,2),round(g,2),round(b,2)) for a,g,b in gaps if g>0.45])
