"""Gera tomadas de narração na voz-padrão do Capi (VoxCPM2, Apache 2.0).

  python tool/voz/gerar.py saida/ "Texto da fala" [tomadas]

Faz as tomadas pela descrição da voz (o jeito que soou mais natural) e grava
na pasta. Depois: filtrar.py tira as que erram palavras e parecido.py ordena
pelo timbre mais próximo de art/voz/capi-voz-padrao.wav. Veja docs/voz-do-capi.md.
"""
import sys, os, torch, numpy as np, soundfile as sf
from voxcpm import VoxCPM

DESCRICAO = "(Young Brazilian man, friendly and upbeat, relaxed, smiling, natural conversational tone)"
pasta, texto = sys.argv[1], sys.argv[2]
n = int(sys.argv[3]) if len(sys.argv) > 3 else 24
os.makedirs(pasta, exist_ok=True)
m = VoxCPM.from_pretrained("openbmb/VoxCPM2", load_denoiser=False, optimize=False)
for s in range(n):
    torch.manual_seed(2000 + s)
    w = np.asarray(m.generate(text=DESCRICAO + texto, cfg_value=2.0, inference_timesteps=15))
    sf.write(f"{pasta}/tomada-{s:02d}.wav", w, m.tts_model.sample_rate)
    print(s, round(len(w) / m.tts_model.sample_rate, 1), flush=True)
