"""Corta cada tomada nas 4 falas do vídeo (pelas palavras do Whisper) e confere a pontuação ouvida em cada pedaço."""
import sys,glob,re,unicodedata,os,torch,numpy as np,librosa,soundfile as sf
from transformers import pipeline
n=lambda t:re.sub(r"[^a-z ]","",unicodedata.normalize("NFD",t.lower()).encode("ascii","ignore").decode()).strip()
asr=pipeline("automatic-speech-recognition",model="openai/whisper-large-v3-turbo",torch_dtype=torch.float16,device="cuda")
ouv=lambda x:asr(x.copy(),generate_kwargs={"language":"pt","task":"transcribe"})["text"].strip()
INI=["bom","no","era","bom"]  # primeira palavra de cada fala
ESP=[r"mais\s*\?$", r"c\s*\?$", r"^era no b\s*[!.]", r"capi"]
out=sys.argv[2]; os.makedirs(out,exist_ok=True)
for a in sorted(glob.glob(sys.argv[1])):
    x,sr=librosa.load(a,sr=None); x16=librosa.resample(x,orig_sr=sr,target_sr=16000)
    w=[(n(c["text"]),c["timestamp"]) for c in asr(x16.copy(),return_timestamps="word",generate_kwargs={"language":"pt","task":"transcribe"})["chunks"]]
    try:
        i1=next(i for i,(q,_) in enumerate(w) if q=="no"); i2=next(i for i,(q,_) in enumerate(w) if q=="era"); i3=next(i for i,(q,_) in enumerate(w) if i>i2 and q=="bom")
    except StopIteration: print("??",a); continue
    cs=[0]+[ (w[i-1][1][1]+w[i][1][0])/2 for i in (i1,i2,i3)]+[len(x)/sr]
    nota=0; txt=[]; nome=os.path.basename(a)[:-4]
    for k in range(4):
        s=x[int(cs[k]*sr):int(cs[k+1]*sr)]; s=librosa.effects.trim(s,top_db=40)[0]
        t=ouv(librosa.resample(s,orig_sr=sr,target_sr=16000)); txt.append(t)
        nota+=bool(re.search(ESP[k],t.lower())); sf.write(f"{out}/{nome}-{k+1}.wav",s,sr)
    print(nota,nome," || ".join(txt),sep=" | ",flush=True)
