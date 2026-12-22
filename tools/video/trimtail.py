import sys, numpy as np, subprocess
D=sys.argv[1]; endw=float(sys.argv[2])
x=np.frombuffer(subprocess.run(["ffmpeg","-loglevel","error","-i",f"{D}/full.wav","-f","f32le","-ac","1","-ar","24000","-"],capture_output=True).stdout,np.float32)
sr=24000
cut=endw+0.5
samp=int(cut*sr)
# clamp trailing noise: anything beyond cut zeroed by atrim; check nothing loud before cut after speech
seg=x[int(endw*sr):samp]
if len(seg): print("max tail db before cut:", round(20*np.log10(np.abs(seg).max()+1e-9)))
subprocess.run(["ffmpeg","-y","-loglevel","error","-i",f"{D}/full.wav","-af",
  f"atrim=0:{cut:.3f},asetpts=N/SR/TB,afade=t=out:st={cut-0.08:.3f}:d=0.08,adelay=300:all=1,apad=pad_dur=1.6",
  "-ar","24000","-ac","1",f"{D}/narracion.wav"],check=True)
print(subprocess.run(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",f"{D}/narracion.wav"],capture_output=True,text=True).stdout.strip())
