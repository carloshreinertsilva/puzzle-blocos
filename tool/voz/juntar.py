"""Junta os áudios às cegas num arquivo só, com pausas: juntar.py saida.wav arquivos…"""
import sys,random,json,librosa,numpy as np,soundfile as sf
o,fs=sys.argv[1],sys.argv[2:]; random.Random(o).shuffle(fs); t=0; ps=[]; m=[]
for i,f in enumerate(fs):
    x=librosa.load(f,sr=24000)[0][:24000*16]; x=librosa.effects.trim(x,top_db=40)[0]; x=np.clip(x/np.sqrt((x**2).mean())*.08,-.98,.98)
    m.append(f"{i+1} {int(t//60)}:{t%60:04.1f} {f}"); ps+=[x,np.zeros(48000)]; t+=len(x)/24000+2
sf.write(o,np.concatenate(ps),24000,subtype="PCM_16"); open(o+".txt","w").write("\n".join(m)); print("\n".join(m))
