"""
Configurações do Automatizador de Questões de Vestibular.
Edite este arquivo para ajustar o comportamento do script.
"""

import os
from pathlib import Path

# ─── Diretórios ────────────────────────────────────────────────────────────────
import sys as _sys

# Na Vercel (serverless), apenas /tmp é gravável. Localmente usa a pasta do projeto.
_IS_VERCEL = os.environ.get("VERCEL") == "1"

if _IS_VERCEL:
    BASE_DIR    = Path(__file__).parent
    _TMP        = Path("/tmp")
    PDF_DIR     = _TMP / "pdfs"
    OUTPUT_DIR  = _TMP / "output"
    LOG_DIR     = _TMP / "logs"
else:
    BASE_DIR    = Path(__file__).parent
    PDF_DIR     = BASE_DIR / "pdfs"
    OUTPUT_DIR  = BASE_DIR / "output"
    LOG_DIR     = BASE_DIR / "logs"

PROMPT_FILE = BASE_DIR / "prompt_sistema.txt"

# Garantir que os diretórios existem
PDF_DIR.mkdir(parents=True, exist_ok=True)
OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
LOG_DIR.mkdir(parents=True, exist_ok=True)

# ─── Modelo da API ─────────────────────────────────────────────────────────────
# Modelo principal (maior qualidade)
MODELO_PRINCIPAL = "claude-sonnet-4-6"

# Modelo alternativo (menor custo para lotes grandes)
MODELO_FALLBACK  = "claude-haiku-4-5-20251001"

# Modelo ativo — altere para MODELO_FALLBACK se quiser economizar
MODELO_ATIVO = MODELO_PRINCIPAL

# ─── Parâmetros da API ─────────────────────────────────────────────────────────
MAX_TOKENS       = 8000   # SQLs podem ser longos
API_TIMEOUT      = 300    # segundos por chamada (5 min para respostas grandes)
MAX_RETRIES      = 3      # máximo de tentativas em caso de erro
RETRY_BASE_DELAY = 2.0    # segundos de espera base para backoff exponencial

# ─── Processamento de PDF (modo texto) ────────────────────────────────────────
# Limite de caracteres por bloco (PDFs muito grandes são divididos)
MAX_CHARS_POR_BLOCO = 100_000

# Número de páginas por bloco (usado em conjunto com MAX_CHARS_POR_BLOCO)
PAGINAS_POR_BLOCO = 30

# ─── Processamento de PDF (modo visão — PDFs escaneados) ──────────────────────
# Número mínimo de caracteres por página para considerar o PDF como texto digital.
# Abaixo disso, o script usa modo visão (imagens enviadas ao Claude).
MIN_CHARS_POR_PAGINA = 50

# Resolução das imagens geradas (DPI). 150 é suficiente para leitura de texto.
# Aumente para 200 se o OCR do Claude errar em textos pequenos.
DPI_VISAO = 150

# Páginas por bloco no modo visão. Mantenha entre 5 e 10 para evitar
# atingir o limite de tamanho de requisição da API.
PAGINAS_POR_BLOCO_VISAO = 8

# ─── Preços para estimativa de custo (USD por 1 milhão de tokens) ──────────────
PRECOS = {
    "claude-sonnet-4-6": {
        "input":          3.00,
        "output":        15.00,
        "cache_write":    3.75,   # 25% a mais que input normal
        "cache_read":     0.30,   # 90% de desconto vs input normal
    },
    "claude-haiku-4-5-20251001": {
        "input":          1.00,
        "output":         5.00,
        "cache_write":    1.25,
        "cache_read":     0.10,
    },
}

# ─── Validação de SQL ──────────────────────────────────────────────────────────
CORRECT_ANSWER_VALIDOS = {"A", "B", "C", "D", "E"}
AREA_VALIDOS           = {"humanas", "exatas", "natureza", "linguagens"}
NIVEL_VALIDOS          = {"easy", "medium", "hard"}

# ─── Chave da API ──────────────────────────────────────────────────────────────
# NUNCA coloque a chave diretamente aqui.
# Configure via variável de ambiente: export ANTHROPIC_API_KEY=sua_chave
ANTHROPIC_API_KEY = os.environ.get("ANTHROPIC_API_KEY", "")
