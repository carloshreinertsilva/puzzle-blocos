"""Cada fala do vídeo gerada sozinha, com direção própria; várias descrições de voz grave."""
import os, torch, numpy as np, soundfile as sf
from voxcpm import VoxCPM
m=VoxCPM.from_pretrained("openbmb/VoxCPM2",load_denoiser=False,optimize=False); sr=m.tts_model.sample_rate
V={
 "g1":"Brazilian male radio announcer with a deep bass voice, low-pitched, calm and confident, warm smile",
 "g2":"Middle-aged Brazilian man, low deep voice, classic FM radio announcer, smooth, unhurried, friendly",
 "g3":"Brazilian man, baritone, low pitch, relaxed radio presenter talking to his listeners",
 "g4":"Deep-voiced Brazilian male narrator, low and resonant, calm and friendly",
}
P={
 1:("Bom dia! Onde essa peça limpa mais?", ", genuinely curious, the question clearly rises at the end"),
 2:("No A, no B, ou no C?", ", playful, asking the audience, rising question"),
 3:("Era no B! Acertou?", ", excited and enthusiastic, big smile, energetic reveal"),
 4:("Bom sábado com o Capi!", ", warm and cheerful sign-off"),
}
for v,vd in V.items():
  for k,(t,ex) in P.items():
    for s in range(6):
        if os.path.exists(f"f2/{v}s{s}-{k}.wav"): continue
        torch.manual_seed(5000+s)
        w=np.asarray(m.generate(text=f"({vd}{ex})"+t,cfg_value=2.0,inference_timesteps=15))
        sf.write(f"f2/{v}s{s}-{k}.wav",w,sr); print(v,k,s,round(len(w)/sr,1),flush=True)
