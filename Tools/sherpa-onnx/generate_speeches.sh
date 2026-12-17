#!/usr/bin/env bash
# Generates pre-baked WAV files for all static UI phrases.
# Output: speeches/ directory in project root. These WAVs are build artifacts: they are NOT
# versioned (see .gitignore). export.sh runs this script before exporting.
# Dynamic content (quiz questions, activity text) continues to use user://tts_cache at runtime.
#
# Usage:
#   bash Tools/sherpa-onnx/generate_speeches.sh          # skip existing files
#   bash Tools/sherpa-onnx/generate_speeches.sh --force  # regenerate all
set -euo pipefail

FORCE=0
for arg in "$@"; do
    [[ "$arg" == "--force" ]] && FORCE=1
done

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
BINARY="$SCRIPT_DIR/linux/sherpa-onnx-offline-tts"
MODEL="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/pt_BR-faber-medium.onnx"
TOKENS="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/tokens.txt"
ESPEAK="$SCRIPT_DIR/models/vits-piper-pt_BR-faber-medium/espeak-ng-data"
OUT="$PROJECT_ROOT/speeches"
mkdir -p "$OUT"

if [ ! -f "$BINARY" ]; then
    echo "ERROR: binary not found: $BINARY" >&2
    exit 1
fi

normalize() {
    local t="$1"
    t="${t/Quiz/Qüiz}"
    t="${t/quiz/qüiz}"
    # Force /vow/ for "voltar"; espeak-ng renders it as /vot/ (votar) without the phonetic hint
    t="${t/Voltar/Voutar}"
    t="${t/voltar/voutar}"
    # Single isolated words need "a, " prefix + ", pá" suffix for VITS attention warmup.
    # Must match _normalize_tts() in ControladorAudio.gd exactly (commas matter for prosody).
    # Suffix ", pá" uses bilabial /p/ (~25 ms closure) instead of alveolar /t/ (~5 ms) so
    # the suffix trimmer's 10 ms RMS window reliably detects the silence before the suffix.
    if [[ "$t" != *" "* ]]; then
        t="a, $t, pá"
    fi
    local last="${t: -1}"
    case "$last" in
        .|!|\?|,|\;|:) ;;
        *) t="${t}." ;;
    esac
    printf '%s' "$t"
}

gen() {
    local raw="$1" slug="$2"
    local out="$OUT/$slug.wav"
    if [ -f "$out" ] && [ "$FORCE" -eq 0 ]; then
        echo "SKIP    $slug"
        return
    fi
    local text
    text=$(normalize "$raw")
    printf 'GEN     %-45s ' "$slug"
    "$BINARY" \
        --vits-model="$MODEL" \
        --vits-tokens="$TOKENS" \
        --vits-data-dir="$ESPEAK" \
        --vits-noise-scale=0 \
        --vits-noise-scale-w=0 \
        --output-filename="$out" \
        "$text" 2>&1 | grep -oE '[0-9]+\.[0-9]+ s' | tail -1 || echo "done"
}

# ── Title / Welcome ────────────────────────────────────────────────────────────
gen "Bem-vindo ao Áudio Quiz! Pressione Enter para começar." "bem_vindo_titulo"
gen "Bem-vindo ao Áudio Quiz." "bem_vindo_audio_quiz"
gen "Use Enter para prosseguir." "use_enter_prosseguir"
gen "e setas cima e baixo para mudar a seleção." "setas_mudar_selecao"
gen "Seleção atual: Iniciar" "selecao_atual_iniciar"
gen "Abrindo menu principal" "abrindo_menu_principal"

# ── Main Menu buttons ──────────────────────────────────────────────────────────
gen "Iniciar" "iniciar"
gen "Selecionado: Iniciar" "selecionado_iniciar"
gen "Opções" "opcoes"
gen "Selecionado: Opções" "selecionado_opcoes"
gen "Sobre" "sobre"
gen "Selecionado: Sobre" "selecionado_sobre"
gen "Sair" "sair"
gen "Saindo" "saindo"

# ── Selection screens ──────────────────────────────────────────────────────────
gen "Selecione uma atividade para iniciar. Seleção atual:" "selecione_atividade_selecao_atual"
gen "Selecione uma atividade para iniciar. Nenhuma atividade disponível." "selecione_atividade_nenhuma"
gen "Selecione um quiz para iniciar. Seleção atual:" "selecione_quiz_selecao_atual"
gen "Selecione um quiz para iniciar. Nenhum quiz disponível." "selecione_quiz_nenhum"
gen "Seleção atual: Escolher quiz." "selecao_atual_escolher_quiz"
gen "Escolher quiz" "escolher_quiz"
gen "Selecionado: Escolher atividade" "selecionado_escolher_atividade"
gen "Escolher atividade" "escolher_atividade"

# ── Navigation ─────────────────────────────────────────────────────────────────
gen "Voltar" "voltar"
gen "Selecionado: Voltar" "selecionado_voltar"
gen "Pressione Enter para voltar." "pressione_enter_voltar"
gen "Seleção atual:" "selecao_atual"
gen "Você selecionou:" "voce_selecionou"

# ── Quiz gameplay ──────────────────────────────────────────────────────────────
gen "Iniciando quiz. Setas cima e baixo para trocar de alternativa." "iniciando_quiz_setas"
gen "Iniciando quiz." "iniciando_quiz"
gen "Setas cima e baixo para trocar de alternativa." "setas_trocar_alternativa"
gen "Enter para responder." "enter_responder"
gen "Tecla F para repetir a pergunta." "f_repetir_pergunta"
gen "Caso a pergunta tenha uma imagem, J para ouvir a sua descrição." "j_descricao_imagem"
gen "Parabéns! Você acertou!" "parabens_acertou"
gen "Incorreto. A alternativa correta é:" "incorreto_alternativa_correta"
gen "Descrição da imagem:" "descricao_da_imagem"
gen "Este quiz não possui perguntas." "quiz_sem_perguntas"

# ── Audio controls ─────────────────────────────────────────────────────────────
gen "Áudio ligado." "audio_ligado"
gen "Áudio desligado." "audio_desligado"
gen "Áudio ligado. Pressione para desligar." "audio_ligado_desligar"
gen "Áudio desligado. Pressione para ligar." "audio_desligado_ligar"

# ── Volume controls ────────────────────────────────────────────────────────────
gen "Volume da voz. Seta esquerda e direita para alterar." "volume_voz"
gen "Volume dos efeitos. Seta esquerda e direita para alterar." "volume_efeitos"
gen "0" "num_0"
gen "1" "num_1"
gen "2" "num_2"
gen "3" "num_3"
gen "4" "num_4"
gen "5" "num_5"

# ── Score screen ───────────────────────────────────────────────────────────────
gen "Seleção atual: Voltar" "selecao_atual_voltar"

# ── Sobre (About) screen ───────────────────────────────────────────────────────
gen $'jogo apresentado como parte do trabalho de conclusão de curso "AUDIOQUIZ: UM JOGO SÉRIO PARA PESSOAS COM DEFICIÊNCIA VISUAL", feito pelo aluno bruno dos santos koga e Refinado por Thales Janisch Santos, sob a orientação da Profa. Dra. Simone Nasser Matos.\n\nProgramação: Bruno dos santos Koga e Thales Janisch Santos.\n\ndesign das interfaces gráficas: Bruno dos santos koga, Rafael de Andrade e Thales Janisch Santos.\n\nsoftware e ferramentas utilizadas: Photoshop, godot 4.0.' "sobre_conteudo"

# ── Quiz editor ────────────────────────────────────────────────────────────────
gen "Abrindo seleção de arquivo" "abrindo_selecao_arquivo"
gen "Escolher áudio do título" "escolher_audio_titulo"
gen "Campo: título do quiz" "campo_titulo_quiz"

# ── Question image description prefix ────────────────────────────────────────────
gen "Ilustração da pergunta:" "ilustracao_pergunta"
gen "Atenção para as instruções:" "atencao_instrucoes"

# ── Alternative prefixes (full question read-through) ────────────────────────────
gen "Alternativa 1" "alternativa_1"
gen "Alternativa 2" "alternativa_2"
gen "Alternativa 3" "alternativa_3"
gen "Alternativa 4" "alternativa_4"

# ── Per-scene layout descriptions ───────────────────────────────────────────────
gen "Tela do menu principal. O fundo tem um gradiente roxo. O título principal fica à esquerda e, à direita, quatro botões amarelos empilhados na vertical: Iniciar, Opções, Sobre e Sair." "desc_menu_principal"
gen "Tela de escolha. Ao centro há dois botões amarelos: Escolher quiz e Escolher atividade. Na parte inferior há o botão Voltar." "desc_escolha_quiz_atividade"
gen "Tela de seleção de quiz. Os quizzes aparecem em uma grade de três colunas; cada item mostra a imagem de capa e o título. Use as setas para navegar e Enter para começar. Na parte inferior há o botão Voltar." "desc_selecao_quiz"
gen "Tela de seleção de atividade. As atividades aparecem em uma grade de três colunas; cada item mostra a imagem de capa e o título. Use as setas para navegar e Enter para começar. Na parte inferior há o botão Voltar." "desc_selecao_atividade"
gen "Tela de pergunta. No topo aparece o enunciado e uma imagem de ilustração. Abaixo ficam as alternativas empilhadas na vertical." "desc_pergunta"
gen "Tela de resultado. Ao centro aparece a sua pontuação. Na parte inferior há o botão Voltar, que retorna ao menu principal." "desc_resultado"
gen "Tela de opções. Há dois controles: Volume da voz e Velocidade da voz, cada um mostrado como uma barra de cinco níveis. Use as setas esquerda e direita para ajustar. Na parte inferior há o botão Voltar." "desc_opcoes"
gen "Tela Sobre." "desc_sobre"

echo ""
WAV_COUNT=$(find "$OUT" -maxdepth 1 -name '*.wav' | wc -l)
echo "Done. $WAV_COUNT speech files in $OUT"
