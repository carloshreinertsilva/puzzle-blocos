"""Ouve os áudios: transcrição, fonemas e nota de naturalidade."""
import sys, json, glob, torch, numpy as np, librosa
from torchaudio.pipelines import SQUIM_SUBJECTIVE
from transformers import AutoProcessor, AutoModelForSpeechSeq2Seq, Wav2Vec2ForCTC, Wav2Vec2FeatureExtractor
from huggingface_hub import hf_hub_download
D="cuda"
P="facebook/wav2vec2-lv-60-espeak-cv-ft"
import os
# Fala limpa usada como referência da nota de naturalidade.
REF=os.environ.get("VOZ_REF","art/voz/capi-voz-padrao.wav")
class Ouvido:
    def __init__(s):
        W="openai/whisper-large-v3-turbo"
        s.wp=AutoProcessor.from_pretrained(W); s.w=AutoModelForSpeechSeq2Seq.from_pretrained(W,dtype=torch.float16).to(D)
        s.pe=Wav2Vec2FeatureExtractor.from_pretrained(P); s.p=Wav2Vec2ForCTC.from_pretrained(P).to(D).eval()
        v=json.load(open(hf_hub_download(P,"vocab.json"),encoding="utf-8")); s.v={i:t for t,i in v.items()}
        s.m=SQUIM_SUBJECTIVE.get_model().to(D).eval(); s.ref=torch.tensor(librosa.load(REF,sr=16000)[0])[None].to(D)
    @torch.no_grad()
    def __call__(s,a,sr=16000):
        x=librosa.load(a,sr=16000)[0] if isinstance(a,str) else librosa.resample(np.asarray(a,dtype=np.float32),orig_sr=sr,target_sr=16000)
        f=s.wp(x,sampling_rate=16000,return_tensors="pt").input_features.to(D,torch.float16)
        t=s.wp.batch_decode(s.w.generate(f,language="pt",task="transcribe"),skip_special_tokens=True)[0].strip()
        i=s.p(s.pe(x,sampling_rate=16000,return_tensors="pt").input_values.to(D)).logits[0].argmax(-1).tolist()
        fo=[];u=None
        for k in i:
            if k!=u and not s.v[k].startswith("<"): fo.append(s.v[k])
            u=k
        mos=float(s.m(torch.tensor(x)[None].to(D),s.ref))
        f0=librosa.yin(x,fmin=70,fmax=500,sr=16000); e=librosa.feature.rms(y=x,frame_length=2048,hop_length=512)[0]; n=min(len(f0),len(e)); f0=f0[:n][e[:n]>e.max()*.15]
        return dict(texto=t,ipa=" ".join(fo),mos=round(mos,2),tom=int(np.median(f0)),variacao=round(float(12*np.std(np.log2(f0))),1),dur=round(len(x)/16000,1))
if __name__=="__main__":
    o=Ouvido()
    for p in sys.argv[1:]:
        for a in sorted(glob.glob(p)):
            r=o(a); print(f"\n{a} | mos {r['mos']} tom {r['tom']}Hz var {r['variacao']}st {r['dur']}s\n  {r['texto']}\n  {r['ipa']}",flush=True)
