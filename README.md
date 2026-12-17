# Áudio Quiz

Jogo de quiz **acessível para estudantes cegos e com baixa visão**, desenvolvido em
**Godot 4.7**.

Toda a fala do jogo é gerada **localmente** pelo motor **sherpa-onnx** com o modelo de voz
VITS pt-BR Faber — sem internet e sem nenhum serviço externo.

## Para quem é

O projeto tem dois tipos de usuário, com experiências diferentes:

| Usuário | Como usa | O que faz |
|---|---|---|
| **Professor** | Mouse + teclado, tela de edição | Cria e edita quizzes e atividades; anexa áudio, imagem e vídeo a cada pergunta |
| **Estudante cego / baixa visão** | **Somente teclado**, sem depender da tela | Joga os quizzes ouvindo tudo narrado |

### Controles do estudante

| Tecla | Ação |
|---|---|
| **↑ / ↓** | Troca de alternativa (cada alternativa é lida em voz alta ao receber o foco) |
| **Enter** | Confirma a resposta |
| **F** | Repete a pergunta |
| **J** | Lê a descrição em áudio da imagem da pergunta |

Cada texto (título, enunciado, alternativas, descrição de imagem) pode ter um **áudio
gravado** pelo professor. Quando não há gravação, o jogo usa a voz sintética.

---

## Índice

- [Ferramentas necessárias](#ferramentas-necessárias)
- [Pré-requisitos: instalar o motor de voz](#pré-requisitos-instalar-o-motor-de-voz)
- [Áudios padrão da interface](#áudios-padrão-da-interface)
- [Rodar o projeto](#rodar-o-projeto)
- [Exportar](#exportar)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Problemas comuns](#problemas-comuns)

---

## Ferramentas necessárias

- **Godot 4.7** (versão estável) — <https://godotengine.org/download>.
- **Modelos de exportação do Godot 4.7** (*export templates*), só se for exportar: no editor,
  **Editor → Gerenciar modelos de exportação → Baixar e instalar**. Sem eles a exportação falha.
- **Bash, `tar` e `wget`** para os scripts `.sh`. No Linux já vêm instalados. No Windows, use
  o **WSL** ou o **Git Bash** (ou exporte pelo editor e baixe os arquivos à mão).
- Para o script `export.sh`, o executável do Godot precisa estar no `PATH` com o nome `godot`.
  Se o seu tem outro nome ou caminho, informe-o assim: `GODOT=/caminho/do/godot bash export.sh`.

---

## Pré-requisitos: instalar o motor de voz

Sem estes arquivos o jogo abre, mas **não produz fala**. Eles não estão no repositório por
serem binários grandes (estão no `.gitignore`): é preciso baixar **uma vez** e colocar nas
pastas certas. Tudo vem de <https://github.com/k2-fsa/sherpa-onnx> e **não precisa de Python**.

Crie as pastas, se ainda não existirem, a partir da raiz do projeto:

```bash
mkdir -p Tools/sherpa-onnx/linux Tools/sherpa-onnx/windows Tools/sherpa-onnx/models
```

### Binário do sherpa-onnx

**Linux** — baixe `sherpa-onnx-v1.13.4-linux-x64-static.tar.bz2` em
<https://github.com/k2-fsa/sherpa-onnx/releases/tag/v1.13.4>, extraia e copie a ferramenta de TTS:

```bash
tar xf sherpa-onnx-v1.13.4-linux-x64-static.tar.bz2
cp sherpa-onnx-v1.13.4-linux-x64-static/bin/sherpa-onnx-offline-tts Tools/sherpa-onnx/linux/
chmod +x Tools/sherpa-onnx/linux/sherpa-onnx-offline-tts
```

**Windows** — na mesma página de releases, baixe
`sherpa-onnx-v1.13.4-win-x64-static-MT-Release.tar.bz2`, extraia e copie:

```
bin/sherpa-onnx-offline-tts.exe  →  Tools/sherpa-onnx/windows/sherpa-onnx-offline-tts.exe
```

### Modelo de voz pt-BR

Baixe `vits-piper-pt_BR-faber-medium.tar.bz2` em
<https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models> e extraia:

```bash
tar xf vits-piper-pt_BR-faber-medium.tar.bz2 -C Tools/sherpa-onnx/models/
```

Esse pacote **já inclui** a pasta `espeak-ng-data` (o dicionário de pronúncia), que é a que o
jogo e os scripts usam. Não é preciso baixar o espeak-ng separadamente.

### Como deve ficar

```
Tools/sherpa-onnx/
├── linux/
│   └── sherpa-onnx-offline-tts
├── windows/
│   └── sherpa-onnx-offline-tts.exe
└── models/
    └── vits-piper-pt_BR-faber-medium/
        ├── espeak-ng-data/
        ├── pt_BR-faber-medium.onnx
        ├── pt_BR-faber-medium.onnx.json
        └── tokens.txt
```

Você só precisa da pasta do seu sistema (`linux/` **ou** `windows/`) para jogar. Para exportar
para os dois sistemas, precisa das duas.

### Testar pelo terminal

Se isto tocar a frase, a instalação está correta:

```bash
Tools/sherpa-onnx/linux/sherpa-onnx-offline-tts \
  --vits-model=Tools/sherpa-onnx/models/vits-piper-pt_BR-faber-medium/pt_BR-faber-medium.onnx \
  --vits-tokens=Tools/sherpa-onnx/models/vits-piper-pt_BR-faber-medium/tokens.txt \
  --vits-data-dir=Tools/sherpa-onnx/models/vits-piper-pt_BR-faber-medium/espeak-ng-data \
  --output-filename=/tmp/test.wav \
  "Olá, este é um teste de voz." && aplay /tmp/test.wav
```

### Usar outra voz (opcional)

Outras vozes pt-BR disponíveis na mesma página de modelos:
`vits-piper-pt_BR-jeff-medium`, `vits-piper-pt_BR-miro-high`, `vits-piper-pt_BR-dii-high`,
`vits-piper-pt_BR-cadu-medium` e `vits-piper-pt_BR-edresson-low`.

Para trocar de voz, ajuste `_model_path` e `_tokens_path` em `_resolve_paths()`, dentro de
`Scripts/ControladorAudio.gd`. Depois, regenere os áudios fixos com `--force` (próxima seção).

---

## Áudios padrão da interface

Os áudios de navegação ("Voltar", "Iniciar", "Parabéns!", descrição de cada tela etc.) ficam
em `speeches/` como arquivos WAV **pré-gerados**. Eles são **artefatos de build**, como um
binário compilado: **não são versionados** (`speeches/*.wav` está no `.gitignore`) e **você
precisa gerá-los** depois de clonar o projeto — e de novo sempre que as frases mudarem.

> ⚠️ Não remova `speeches/*.wav` do `.gitignore` nem faça commit desses arquivos. A fonte da
> verdade são as frases em `Tools/sherpa-onnx/generate_speeches.sh` e `_SPEECH_FILES`, em
> `Scripts/ControladorAudio.gd`; os `.wav` são consequência delas.

**Pré-requisito:** o motor de voz da seção [Pré-requisitos](#pré-requisitos-instalar-o-motor-de-voz)
instalado. O script usa o binário do **Linux** (em Windows, use o WSL).

```bash
bash Tools/sherpa-onnx/generate_speeches.sh          # gera só os que ainda não existem
bash Tools/sherpa-onnx/generate_speeches.sh --force  # regenera tudo
```

Rode isso:

- **uma vez depois de clonar**, antes do primeiro F5;
- quando você adicionar ou alterar frases (no script e em `_SPEECH_FILES`) — gere de novo;
- com `--force`, quando trocar o modelo de voz.

O `export.sh` já roda esse script antes de exportar, então a build sempre sai com os áudios.
Se você exportar **pelo editor**, rode o script antes.

Sem esses arquivos o jogo ainda funciona, mas as frases fixas ficam mudas até serem geradas
em segundo plano na primeira abertura — o que é ruim para quem depende só do áudio.

---

## Rodar o projeto

Com o motor de voz instalado (veja [Pré-requisitos](#pré-requisitos-instalar-o-motor-de-voz)) e os áudios gerados (veja [Áudios padrão da interface](#áudios-padrão-da-interface)), abra o projeto no
**Godot 4.7** e pressione **F5**.

O jogo **pré-aquece** a fala de todas as perguntas e respostas dos quizzes em segundo
plano enquanto a pessoa navega pelos menus. O áudio de textos ainda não gerados é criado na
primeira vez que são necessários e guardado em cache em `user://tts_cache/`
(no Linux: `~/.local/share/godot/app_userdata/TCC-Jogo/tts_cache/`).

Para apagar esse cache (por exemplo, depois de mudar de voz):

```bash
bash Tools/sherpa-onnx/clear_cache.sh
```

---

## Exportar

Use o script `export.sh` a partir da raiz do projeto (requer o `godot` no `PATH`, ou defina a
variável `GODOT` com o caminho do executável):

```bash
bash export.sh          # gera Linux + Windows
bash export.sh linux    # só Linux
bash export.sh windows  # só Windows
```

O script gera os áudios fixos que faltarem (veja [Áudios padrão da interface](#áudios-padrão-da-interface)), exporta o PCK via Godot headless e copia
automaticamente `Tools/` e `speeches/` para a pasta do executável. A saída vai para `../build/` (ao lado da pasta do projeto).

Ou manualmente pelo editor:

1. Rode `bash Tools/sherpa-onnx/generate_speeches.sh` (veja [Áudios padrão da interface](#áudios-padrão-da-interface)).
2. **Projeto → Exportar** → selecione o preset (**Linux** ou **Windows**).
3. Clique em **Exportar projeto**.
4. Copie `Tools/` para a pasta do executável.
5. Copie `speeches/` para a pasta do executável.

> `speeches/` usa `.gdignore` e **não é incluída no PCK** — precisa estar como pasta solta ao
> lado do executável. O jogo encontra `Tools/` automaticamente a partir do executável.

### Estrutura esperada após exportar

**Linux:**
```
Audio_Quiz-linux_x64.x86_64
Audio_Quiz-linux_x64.pck
Tools/sherpa-onnx/linux/
Tools/sherpa-onnx/models/
speeches/
```

**Windows:**
```
Audio_Quiz-windows_x64.exe
Audio_Quiz-windows_x64.pck
Tools/sherpa-onnx/windows/
Tools/sherpa-onnx/models/
speeches/
```

---

## Estrutura do projeto

```
Scenes/                 — telas do jogo e do editor (.tscn); a principal é Contoladores.tscn
Scripts/
  ControladorAudio.gd   — motor de voz: speeches/, tts_cache, fila de pré-aquecimento
  ControladorQuiz.gd    — guarda o quiz selecionado antes de jogar
  ControladorCriacaoQuiz.gd — salva quizzes novos/editados em disco
  QuizQuestao.gd        — tela de pergunta (navegação por teclado)
  ResourcesScripts/
    Quiz.gd             — recurso Quiz (título, perguntas, som de acerto/erro)
    Pergunta.gd         — recurso Pergunta (enunciado, alternativas, imagem e sua descrição)
    Atividade.gd        — recurso Atividade (agrupa quizzes)
Resources/
  Quizes/               — quizzes que acompanham o jogo (.tres)
  Atividades/           — atividades que acompanham o jogo (.tres)
speeches/               — WAVs das frases fixas da interface (gerados, não versionados)
Tools/sherpa-onnx/
  generate_speeches.sh  — gera/regenera speeches/
  clear_cache.sh        — apaga o cache de fala dinâmica
export.sh               — exporta Linux e Windows
```

**Onde ficam os quizzes**

- `res://Resources/` — conteúdo que vem com o jogo.
- `user://Resources/Quizes/` e `user://Resources/Atividades/` — conteúdo criado pelo professor
  em tempo de execução.

**Como a fala funciona**

1. Frases fixas da interface saem direto de `speeches/<nome>.wav` (instantâneo).
2. Textos dinâmicos (conteúdo dos quizzes) são buscados em `user://tts_cache/` pelo MD5 do
   texto; se não existirem, o `sherpa-onnx-offline-tts` é chamado para gerá-los.
3. Se a pergunta tiver áudio gravado pelo professor, ele tem prioridade sobre a voz sintética.

---

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| O jogo abre mas fica mudo | Falta o binário ou o modelo — refaça a seção [Pré-requisitos](#pré-requisitos-instalar-o-motor-de-voz) e rode o teste de "Testar pelo terminal" |
| Frases fixas da interface não tocam | Os WAVs de `speeches/` não foram gerados — rode `generate_speeches.sh` (veja [Áudios padrão da interface](#áudios-padrão-da-interface)). No jogo exportado, a pasta fica **solta** ao lado do executável |
| Voz continua a antiga depois de trocar o modelo | Cache antigo — rode `clear_cache.sh` e `generate_speeches.sh --force` |
| `Permission denied` ao gerar fala no Linux | Falta `chmod +x` no `sherpa-onnx-offline-tts` |
