"""Ordena tomadas: texto certo e timbre parecido com a voz-padrão."""
import sys,glob,re,unicodedata,difflib,torch,librosa
from transformers import AutoFeatureExtractor, WavLMForXVector
from ouvir import Ouvido
n=lambda t:re.sub(r"[^a-z ]","",unicodedata.normalize("NFD",t.lower()).encode("ascii","ignore").decode())
alvo,ref,pad=n(sys.argv[1]).split(),sys.argv[2],sys.argv[3]
fe=AutoFeatureExtractor.from_pretrained("microsoft/wavlm-base-plus-sv"); sv=WavLMForXVector.from_pretrained("microsoft/wavlm-base-plus-sv").cuda().eval()
@torch.no_grad()
def emb(a): x=librosa.load(a,sr=16000)[0]; return torch.nn.functional.normalize(sv(**fe(x,sampling_rate=16000,return_tensors="pt").to("cuda")).embeddings,dim=-1)[0]
e0=emb(ref); o=Ouvido(); r=[]
for a in sorted(glob.glob(pad)):
    x=o(a); t=n(x["texto"]).replace(" cap "," capi ").split(); ok=difflib.SequenceMatcher(None,alvo,t).ratio()
    r.append((round(ok,2),round(float(emb(a)@e0),3),a,x["dur"],x["texto"][:70]))
for l in sorted(r,key=lambda l:(l[0]>=0.97,l[1]),reverse=True): print(*l,sep=" | ")
