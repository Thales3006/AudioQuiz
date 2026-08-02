#!/usr/bin/env bash
# Pre-generate WAV cache for all static TTS phrases.
# Run once from the project root before first launch.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BINARY="$SCRIPT_DIR/linux/sherpa-onnx-offline-tts"
MODEL="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/pt_BR-faber-medium.onnx"
TOKENS="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/tokens.txt"
ESPEAK="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/espeak-ng-data"

# Godot stores user:// data here for the project named "TCC-Jogo"
CACHE="$HOME/.local/share/godot/app_userdata/TCC-Jogo/tts_cache"
mkdir -p "$CACHE"

normalize() {
    local t="$1"
    # Force /kw/ for loanword "quiz"
    t="${t/Quiz/Qüiz}"
    t="${t/quiz/qüiz}"
    # Single words only: "a " prefix gives VITS attention warmup before the first phoneme
    if [[ "$t" != *" "* ]]; then
        t="a ${t}"
    fi
    # Terminal punctuation
    local last="${t: -1}"
    case "$last" in
        .|!|\?|,|\;|:) ;;
        *) t="${t}." ;;
    esac
    printf '%s' "$t"
}

generate() {
    local raw="$1"
    local text
    text=$(normalize "$raw")
    local hash
    hash=$(printf '%s' "$text" | md5sum | awk '{print $1}')
    local out="$CACHE/$hash.wav"
    if [ -f "$out" ]; then
        echo "CACHED  $raw"
        return
    fi
    echo -n "GENERATE $raw ... "
    "$BINARY" \
        --vits-model="$MODEL" \
        --vits-tokens="$TOKENS" \
        --vits-data-dir="$ESPEAK" \
        --vits-noise-scale=0 \
        --vits-noise-scale-w=0 \
        --output-filename="$out" \
        "$text" 2>&1 | grep "Elapsed" | awk '{print $3 " s"}'
}

generate "Bem-vindo ao Áudio Quiz! Pressione Enter para começar."
generate "Bem-vindo ao Áudio Quiz. Aperte Enter para prosseguir, setas para mudar a seleção. Seleção atual: Iniciar."
generate "Seleção atual: Iniciar"
generate "Abrindo menu principal"
generate "Iniciar"
generate "Selecionado: Iniciar"
generate "Opções"
generate "Selecionado: Opções"
generate "Sobre"
generate "Selecionado: Sobre"
generate "Sair"
generate "Saindo"
generate "Selecione uma atividade para iniciar. Seleção atual:"
generate "Selecione uma atividade para iniciar. Nenhuma atividade disponível."
generate "Selecione um quiz para iniciar. Seleção atual:"
generate "Selecione um quiz para iniciar. Nenhum quiz disponível."
generate "Iniciando quiz. Setas cima e baixo para trocar de alternativa. Enter para responder."
generate "Parabéns! Você acertou!"
generate "Incorreto. A alternativa correta é:"
generate "Seleção atual:"
generate "Este quiz não possui perguntas."
generate "Áudio ligado."
generate "Áudio desligado."
generate "Áudio ligado. Pressione para desligar."
generate "Áudio desligado. Pressione para ligar."
generate "Selecionado: Retornar"
generate "Retornar"
generate "Pressione Enter para voltar."
generate "Seleção atual: Escolher quiz."
generate "Escolher quiz"
generate "Selecionado: Escolher atividade"
generate "Escolher atividade"
generate "Abrindo seleção de arquivo"
generate "Escolher áudio do título"
generate "Campo: título do quiz"
generate "Volume da voz. Seta esquerda e direita para alterar."
generate "Volume dos efeitos. Seta esquerda e direita para alterar."
generate "0"
generate "1"
generate "2"
generate "3"
generate "4"
generate "5"

echo ""
echo "Done. $(ls "$CACHE" | wc -l) files in $CACHE"
