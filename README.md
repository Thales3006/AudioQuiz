# Áudio Quiz

Jogo de quiz acessível para estudantes com deficiência visual, desenvolvido em Godot 4.7.
A fala é gerada localmente pelo motor **sherpa-onnx** com o modelo VITS pt-BR Faber — sem
internet, sem serviço externo.

---

## Pré-requisitos

Instale o binário do sherpa-onnx, o modelo de voz e os dados do espeak-ng seguindo o guia:

```
Tools/sherpa-onnx/SETUP.md
```

Sem esses arquivos o jogo abre, mas não produz fala. O repositório não os inclui por serem
binários grandes — você precisa baixar uma vez e colocar nas pastas certas.

---

## 1. Gerar os áudios padrão da interface (obrigatório)

Os áudios de navegação ("Voltar", "Iniciar", "Parabéns!", etc.) ficam em `speeches/` como
arquivos WAV pré-gerados. **Eles já estão no repositório** — você não precisa rodar nada
para simplesmente rodar o projeto depois de clonar.

Só é necessário rodar o script abaixo se:
- Você adicionou ou alterou frases em `_SPEECH_FILES` dentro de `Scripts/ControladorAudio.gd`
- Você quer regenerar todos os áudios com `--force` (ex.: trocou o modelo de voz)

```bash
bash Tools/sherpa-onnx/generate_speeches.sh          # pula arquivos que já existem
bash Tools/sherpa-onnx/generate_speeches.sh --force  # regenera tudo
```

Após gerar, faça commit dos arquivos `.wav` resultantes em `speeches/`.

---

## 2. Rodar o projeto

Abra o projeto no **Godot 4.7** e pressione **F5**.

O jogo pré-aquece automaticamente os arquivos TTS de todas as perguntas e respostas dos
quizzes em segundo plano enquanto o usuário navega nos menus. O áudio de perguntas que
ainda não foram geradas é criado na primeira vez que o quiz é jogado e armazenado em cache
em `user://tts_cache/`.

---

## 3. Exportar

Use o script `export.sh` a partir da raiz do projeto:

```bash
bash export.sh          # gera Linux + Windows
bash export.sh linux    # só Linux
bash export.sh windows  # só Windows
```

O script exporta o PCK via Godot headless e copia automaticamente `Tools/` e `speeches/`
para dentro da pasta do executável.

Ou manualmente pelo editor:

1. **Projeto → Exportar** → selecione o preset (**Linux** ou **Windows**).
2. Clique em **Exportar projeto**.
3. Copie `Tools/` para a pasta do executável.
4. Copie `speeches/` para a pasta do executável.

> `speeches/` usa `.gdignore` e **não é incluída no PCK** — precisa estar como pasta solta
> ao lado do executável.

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

## Estrutura relevante do projeto

```
Scripts/
  ControladorAudio.gd   — motor TTS: speeches/, tts_cache, fila de prewarm
  ResourcesScripts/
    Quiz.gd             — recurso Quiz (título, perguntas, som correto/errado)
    Pergunta.gd         — recurso Pergunta (enunciado, alternativas, imagem)
    Atividade.gd        — recurso Atividade (agrupa quizzes)
Resources/
  Quizes/               — quizzes padrão (.tres)
  Atividades/           — atividades padrão (.tres)
speeches/               — WAVs pré-gerados para frases fixas da interface
Tools/sherpa-onnx/
  generate_speeches.sh  — gera/regenera speeches/
  SETUP.md              — instruções para instalar o motor de voz
```
