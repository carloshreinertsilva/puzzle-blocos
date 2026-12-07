# Voz do Capi (narração)

Voz-padrão dos vídeos e de outras narrações do CapiBlocks: um rapaz brasileiro,
simpático e descontraído. A referência é `art/voz/capi-voz-padrao.wav`.

## Como ela foi feita

- Modelo **VoxCPM2** (`openbmb/VoxCPM2`, Apache 2.0, uso comercial liberado),
  criando a voz pela descrição, sem copiar a voz de ninguém:
  `(Young Brazilian man, friendly and upbeat, relaxed, smiling, natural conversational tone)`,
  `cfg_value=2.0`, `inference_timesteps=15`, semente 11. A mesma semente e o
  mesmo texto dão o mesmo áudio.
- Não usar o OmniVoice (padrão do VoiceStudio): os pesos são só para uso não
  comercial. Modelos sem licença comercial servem só para teste.

## Voz de locutor (dez/2026, em teste)

O Carlos achou a primeira voz aguda e forçada e pediu um **locutor de rádio**:
grave, firme, sem forçar. Ela fica em `e2e/clipes/voz/locutor-*.wav`
(`VOZ=locutor`). Cada fala é gerada sozinha (`tool/voz/pedacos.py`), com a
descrição `Deep-voiced Brazilian male narrator, low and resonant, calm and
friendly` mais uma direção por fala (pergunta que sobe, revelação animada).
Letras soletradas vão escritas como se fala ("No á, no bê, ou no cê?"); com
"A, B, C" o modelo fala em inglês ("ei, bi").

## O que deixa a voz natural (testado às cegas em dez/2026)

- **Falar o texto inteiro de uma vez**, em tom de conversa. Frase por frase
  soa lido e robótico.
- **Gerar pela descrição**, não copiando um áudio: a cópia sai "metálica"
  (nota 4 a 5,5 de naturalidade contra 7 da original).
- **Gerar várias tomadas e escolher**: muitas erram palavras ("Boldia", "Capim").
- **Conferir a entonação pedaço por pedaço**, já cortado como no vídeo: a
  pergunta tem de subir e a revelação ("Era no B!") não pode soar como
  pergunta. A pontuação que o Whisper ouve é um bom filtro
  (`tool/voz/cortes.py`). Dá para trocar um pedaço só pelo de outra tomada
  com timbre parecido: o "Era no B! Acertou?" do bom-dia veio da tomada
  `d3t1-0` (semente 3000, descrição "curious when asking, excited when
  revealing the answer"), porque o original soava como pergunta.
- No vídeo, a voz ganha um pouco de ambiente e a música abaixa enquanto ela
  fala (`e2e/clipes/montagem.ts`).

## Como gerar uma fala nova

Os modelos ficam fora do repositório, em `D:\Claude\voz` (ambiente `amb`, com
`HF_HOME=D:/Claude/voz/hf`).

1. `python tool/voz/gerar.py saida "Texto da fala" 24`: tomadas.
2. `python tool/voz/filtrar.py "Texto da fala" "saida/*.wav"`: transcreve
   (Whisper) e mostra os fonemas; fica com as que dizem tudo certo.
3. `python tool/voz/cortes.py "saida/*.wav" cortes/`: corta nas falas do
   vídeo e mostra a pontuação ouvida em cada pedaço (ajuste as palavras de
   corte no script para outro texto).
4. `python tool/voz/parecido.py "Texto da fala" art/voz/capi-voz-padrao.wav "saida/*.wav"`:
   ordena pelo timbre mais parecido com a voz-padrão.
5. `python tool/voz/juntar.py juiz.wav arquivos…`: junta as finalistas às cegas
   (com uma gravação humana de controle) para um ouvinte julgar. O juiz usado
   foi o Gemini no Google AI Studio (sotaque, naturalidade e simpatia de 0 a 10).
6. Cortar a escolhida nas falas do vídeo e pôr em `e2e/clipes/voz/<nome>-1.wav`,
   `-2.wav`… A montagem usa `VOZ=<nome>`.

## Vídeos

`VOZ=capi MONTAR=1 npx playwright test -c playwright.clipes.local.config.ts curtos -g curto-4`
monta o bom-dia com a narração (em `e2e/`).
