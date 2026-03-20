#!/usr/bin/env python3
"""
Automatizador de Questões de Vestibular
========================================
Extrai questões de PDFs usando a API do Claude (Anthropic) e gera
arquivos .sql com INSERTs prontos para revisão e execução no Supabase.

Suporta dois modos:
  - Texto : para PDFs com texto digital selecionável (pdfplumber / PyMuPDF)
  - Visão : para PDFs escaneados (páginas convertidas em imagem → Claude Vision)

Uso:
    python processar_questoes.py [--modelo sonnet|haiku] [--pdf arquivo.pdf]
"""

import re
import sys
import time
import base64
import logging
import argparse
import textwrap
from datetime import datetime
from pathlib import Path
from dataclasses import dataclass, field
from typing import Optional

import anthropic

import config


# ─── Tipos auxiliares ─────────────────────────────────────────────────────────

@dataclass
class ResultadoBloco:
    sql_gerado: str = ""
    questoes_geradas: int = 0
    questoes_descartadas: int = 0
    tokens_input: int = 0
    tokens_output: int = 0
    tokens_cache_write: int = 0
    tokens_cache_read: int = 0
    custo_usd: float = 0.0
    erros: list[str] = field(default_factory=list)
    avisos_validacao: list[str] = field(default_factory=list)


@dataclass
class ResultadoPDF:
    nome: str
    paginas: int = 0
    blocos: int = 0
    questoes_geradas: int = 0
    questoes_descartadas: int = 0
    tokens_input_total: int = 0
    tokens_output_total: int = 0
    tokens_cache_write_total: int = 0
    tokens_cache_read_total: int = 0
    custo_total_usd: float = 0.0
    erros: list[str] = field(default_factory=list)
    avisos_validacao: list[str] = field(default_factory=list)
    arquivos_sql: list[str] = field(default_factory=list)


# ─── Logging ──────────────────────────────────────────────────────────────────

def configurar_logging() -> logging.Logger:
    """Configura logger que escreve no console e em arquivo."""
    config.LOG_DIR.mkdir(parents=True, exist_ok=True)
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    log_path = config.LOG_DIR / f"execucao_{timestamp}.log"

    fmt = "%(asctime)s | %(levelname)-8s | %(message)s"
    datefmt = "%Y-%m-%d %H:%M:%S"

    logging.basicConfig(
        level=logging.INFO,
        format=fmt,
        datefmt=datefmt,
        handlers=[
            logging.FileHandler(log_path, encoding="utf-8"),
            logging.StreamHandler(sys.stdout),
        ],
    )
    logger = logging.getLogger("automatizador")
    logger.info("Log iniciado: %s", log_path)
    return logger


logger = configurar_logging()


# ─── Extração de PDF ──────────────────────────────────────────────────────────

def extrair_com_pdfplumber(caminho_pdf: Path) -> list[tuple[int, str]]:
    """Extrai texto de cada página com pdfplumber."""
    import pdfplumber
    paginas = []
    with pdfplumber.open(str(caminho_pdf)) as pdf:
        for i, pagina in enumerate(pdf.pages, start=1):
            texto = pagina.extract_text(layout=True) or ""
            paginas.append((i, texto))
    return paginas


def extrair_com_pymupdf(caminho_pdf: Path) -> list[tuple[int, str]]:
    """Extrai texto de cada página com PyMuPDF (fallback)."""
    import fitz  # PyMuPDF
    paginas = []
    doc = fitz.open(str(caminho_pdf))
    for i, pagina in enumerate(doc, start=1):
        texto = pagina.get_text("text") or ""
        paginas.append((i, texto))
    doc.close()
    return paginas


def extrair_texto_pdf(caminho_pdf: Path) -> list[tuple[int, str]]:
    """
    Extrai texto do PDF. Tenta pdfplumber primeiro; cai para PyMuPDF em falha.
    Retorna lista de (número_página, texto).
    """
    try:
        paginas = extrair_com_pdfplumber(caminho_pdf)
        logger.debug("pdfplumber: %d páginas extraídas de '%s'", len(paginas), caminho_pdf.name)
        return paginas
    except Exception as e_plumber:
        logger.warning(
            "pdfplumber falhou em '%s' (%s). Tentando PyMuPDF...",
            caminho_pdf.name, e_plumber,
        )
        try:
            paginas = extrair_com_pymupdf(caminho_pdf)
            logger.debug("PyMuPDF: %d páginas extraídas de '%s'", len(paginas), caminho_pdf.name)
            return paginas
        except Exception as e_mupdf:
            raise RuntimeError(
                f"Não foi possível extrair texto de '{caminho_pdf.name}': "
                f"pdfplumber={e_plumber}; PyMuPDF={e_mupdf}"
            ) from e_mupdf


# ─── Divisão em blocos (modo texto) ──────────────────────────────────────────

def dividir_em_blocos(paginas: list[tuple[int, str]]) -> list[list[tuple[int, str]]]:
    """
    Divide as páginas em blocos quando o total de caracteres excede
    MAX_CHARS_POR_BLOCO ou quando há mais de PAGINAS_POR_BLOCO páginas.
    """
    total_chars = sum(len(t) for _, t in paginas)

    if total_chars <= config.MAX_CHARS_POR_BLOCO and len(paginas) <= config.PAGINAS_POR_BLOCO:
        return [paginas]

    blocos: list[list[tuple[int, str]]] = []
    bloco_atual: list[tuple[int, str]] = []
    chars_atual = 0

    for num, texto in paginas:
        chars_pagina = len(texto)
        precisa_novo_bloco = (
            chars_atual + chars_pagina > config.MAX_CHARS_POR_BLOCO
            or len(bloco_atual) >= config.PAGINAS_POR_BLOCO
        )
        if precisa_novo_bloco and bloco_atual:
            blocos.append(bloco_atual)
            bloco_atual = []
            chars_atual = 0
        bloco_atual.append((num, texto))
        chars_atual += chars_pagina

    if bloco_atual:
        blocos.append(bloco_atual)

    return blocos


# ─── Modo visão: conversão e divisão em blocos ────────────────────────────────

def converter_paginas_para_imagens(caminho_pdf: Path) -> list[tuple[int, bytes]]:
    """
    Converte cada página do PDF em PNG usando PyMuPDF.
    Retorna lista de (número_página, bytes_png).
    """
    import fitz
    doc = fitz.open(str(caminho_pdf))
    mat = fitz.Matrix(config.DPI_VISAO / 72, config.DPI_VISAO / 72)
    imagens: list[tuple[int, bytes]] = []
    for i, pagina in enumerate(doc, start=1):
        pix = pagina.get_pixmap(matrix=mat, colorspace=fitz.csRGB)
        imagens.append((i, pix.tobytes("png")))
    doc.close()
    return imagens


def dividir_imagens_em_blocos(
    imagens: list[tuple[int, bytes]],
) -> list[list[tuple[int, bytes]]]:
    """Divide a lista de imagens em blocos de PAGINAS_POR_BLOCO_VISAO páginas."""
    tamanho = config.PAGINAS_POR_BLOCO_VISAO
    return [imagens[i:i + tamanho] for i in range(0, len(imagens), tamanho)]


# ─── API do Claude ────────────────────────────────────────────────────────────

def carregar_prompt_sistema() -> str:
    """Lê o prompt do sistema do arquivo prompt_sistema.txt."""
    if not config.PROMPT_FILE.exists():
        raise FileNotFoundError(
            f"Arquivo de prompt não encontrado: {config.PROMPT_FILE}\n"
            "Certifique-se de que 'prompt_sistema.txt' está na mesma pasta que este script."
        )
    return config.PROMPT_FILE.read_text(encoding="utf-8")


def calcular_custo(
    modelo: str,
    tokens_input: int,
    tokens_output: int,
    tokens_cache_write: int,
    tokens_cache_read: int,
) -> float:
    """Calcula o custo estimado em USD com base nos tokens consumidos."""
    precos = config.PRECOS.get(modelo, config.PRECOS[config.MODELO_PRINCIPAL])
    custo = (
        tokens_input       * precos["input"]        / 1_000_000
        + tokens_output    * precos["output"]       / 1_000_000
        + tokens_cache_write * precos["cache_write"] / 1_000_000
        + tokens_cache_read  * precos["cache_read"]  / 1_000_000
    )
    return custo


def chamar_api_claude(
    client_anthropic: anthropic.Anthropic,
    texto_pdf: str,
    prompt_sistema: str,
    modelo: str,
) -> ResultadoBloco:
    """
    Envia o texto extraído do PDF para a API do Claude com prompt caching
    e retorna o resultado com SQL gerado, contagem de tokens e custo.
    Faz retry com backoff exponencial em caso de erros transitórios.
    """
    resultado = ResultadoBloco()
    mensagem_usuario = (
        "Abaixo está o texto extraído de um PDF de questões de vestibular. "
        "Processe-o conforme as instruções e gere os SQLs correspondentes.\n\n"
        "TEXTO DO PDF:\n"
        "=============\n"
        f"{texto_pdf}"
    )

    for tentativa in range(1, config.MAX_RETRIES + 1):
        try:
            with client_anthropic.messages.stream(
                model=modelo,
                max_tokens=config.MAX_TOKENS,
                system=[
                    {
                        "type": "text",
                        "text": prompt_sistema,
                        "cache_control": {"type": "ephemeral"},
                    }
                ],
                messages=[{"role": "user", "content": mensagem_usuario}],
            ) as stream:
                resposta = stream.get_final_message()

            uso = resposta.usage
            resultado.tokens_input       = uso.input_tokens
            resultado.tokens_output      = uso.output_tokens
            resultado.tokens_cache_write = getattr(uso, "cache_creation_input_tokens", 0) or 0
            resultado.tokens_cache_read  = getattr(uso, "cache_read_input_tokens",     0) or 0
            resultado.custo_usd = calcular_custo(
                modelo,
                resultado.tokens_input,
                resultado.tokens_output,
                resultado.tokens_cache_write,
                resultado.tokens_cache_read,
            )

            for bloco in resposta.content:
                if bloco.type == "text":
                    resultado.sql_gerado = bloco.text
                    break

            return resultado

        except anthropic.RateLimitError as e:
            retry_after = int(getattr(e.response, "headers", {}).get("retry-after", config.RETRY_BASE_DELAY * (2 ** tentativa)))
            logger.warning("Rate limit (tentativa %d/%d). Aguardando %ds...", tentativa, config.MAX_RETRIES, retry_after)
            if tentativa < config.MAX_RETRIES:
                time.sleep(retry_after)
            else:
                resultado.erros.append(f"Rate limit persistente após {config.MAX_RETRIES} tentativas: {e}")
                return resultado

        except anthropic.APIStatusError as e:
            if e.status_code >= 500:
                delay = config.RETRY_BASE_DELAY * (2 ** (tentativa - 1))
                logger.warning(
                    "Erro de servidor %d (tentativa %d/%d). Aguardando %.1fs...",
                    e.status_code, tentativa, config.MAX_RETRIES, delay,
                )
                if tentativa < config.MAX_RETRIES:
                    time.sleep(delay)
                else:
                    resultado.erros.append(f"Erro de servidor persistente ({e.status_code}): {e.message}")
                    return resultado
            else:
                resultado.erros.append(f"Erro da API ({e.status_code}): {e.message}")
                return resultado

        except anthropic.APIConnectionError as e:
            delay = config.RETRY_BASE_DELAY * (2 ** (tentativa - 1))
            logger.warning(
                "Erro de conexão (tentativa %d/%d). Aguardando %.1fs...",
                tentativa, config.MAX_RETRIES, delay,
            )
            if tentativa < config.MAX_RETRIES:
                time.sleep(delay)
            else:
                resultado.erros.append(f"Erro de conexão persistente: {e}")
                return resultado

        except Exception as e:
            resultado.erros.append(f"Erro inesperado na API: {e}")
            return resultado

    return resultado


# ─── API do Claude — modo visão ───────────────────────────────────────────────

def chamar_api_claude_visao(
    client_anthropic: anthropic.Anthropic,
    imagens: list[tuple[int, bytes]],
    prompt_sistema: str,
    modelo: str,
) -> ResultadoBloco:
    """
    Envia páginas como imagens PNG para a API do Claude (vision).
    Usado quando o PDF é escaneado e não contém texto digital.
    """
    resultado = ResultadoBloco()

    # Monta o conteúdo: cada página vira um bloco de texto + imagem
    content: list[dict] = []
    for num, png_bytes in imagens:
        content.append({"type": "text", "text": f"[PÁGINA {num}]"})
        content.append({
            "type": "image",
            "source": {
                "type": "base64",
                "media_type": "image/png",
                "data": base64.standard_b64encode(png_bytes).decode("utf-8"),
            },
        })
    content.append({
        "type": "text",
        "text": (
            "Acima estão as páginas do PDF de questões de vestibular. "
            "Processe-as conforme as instruções e gere os SQLs correspondentes."
        ),
    })

    for tentativa in range(1, config.MAX_RETRIES + 1):
        try:
            with client_anthropic.messages.stream(
                model=modelo,
                max_tokens=config.MAX_TOKENS,
                system=[
                    {
                        "type": "text",
                        "text": prompt_sistema,
                        "cache_control": {"type": "ephemeral"},
                    }
                ],
                messages=[{"role": "user", "content": content}],
            ) as stream:
                resposta = stream.get_final_message()

            uso = resposta.usage
            resultado.tokens_input       = uso.input_tokens
            resultado.tokens_output      = uso.output_tokens
            resultado.tokens_cache_write = getattr(uso, "cache_creation_input_tokens", 0) or 0
            resultado.tokens_cache_read  = getattr(uso, "cache_read_input_tokens",     0) or 0
            resultado.custo_usd = calcular_custo(
                modelo,
                resultado.tokens_input,
                resultado.tokens_output,
                resultado.tokens_cache_write,
                resultado.tokens_cache_read,
            )

            for bloco in resposta.content:
                if bloco.type == "text":
                    resultado.sql_gerado = bloco.text
                    break

            return resultado

        except anthropic.RateLimitError as e:
            retry_after = int(getattr(e.response, "headers", {}).get("retry-after", config.RETRY_BASE_DELAY * (2 ** tentativa)))
            logger.warning("Rate limit (tentativa %d/%d). Aguardando %ds...", tentativa, config.MAX_RETRIES, retry_after)
            if tentativa < config.MAX_RETRIES:
                time.sleep(retry_after)
            else:
                resultado.erros.append(f"Rate limit persistente após {config.MAX_RETRIES} tentativas: {e}")
                return resultado

        except anthropic.APIStatusError as e:
            if e.status_code >= 500:
                delay = config.RETRY_BASE_DELAY * (2 ** (tentativa - 1))
                logger.warning(
                    "Erro de servidor %d (tentativa %d/%d). Aguardando %.1fs...",
                    e.status_code, tentativa, config.MAX_RETRIES, delay,
                )
                if tentativa < config.MAX_RETRIES:
                    time.sleep(delay)
                else:
                    resultado.erros.append(f"Erro de servidor persistente ({e.status_code}): {e.message}")
                    return resultado
            else:
                resultado.erros.append(f"Erro da API ({e.status_code}): {e.message}")
                return resultado

        except anthropic.APIConnectionError as e:
            delay = config.RETRY_BASE_DELAY * (2 ** (tentativa - 1))
            logger.warning(
                "Erro de conexão (tentativa %d/%d). Aguardando %.1fs...",
                tentativa, config.MAX_RETRIES, delay,
            )
            if tentativa < config.MAX_RETRIES:
                time.sleep(delay)
            else:
                resultado.erros.append(f"Erro de conexão persistente: {e}")
                return resultado

        except Exception as e:
            resultado.erros.append(f"Erro inesperado na API (visão): {e}")
            return resultado

    return resultado


# ─── Contagem de questões na resposta ─────────────────────────────────────────

def contar_questoes_na_resposta(texto: str) -> tuple[int, int]:
    """
    Conta questões geradas (INSERTs) e descartadas (linhas de descarte)
    na resposta do Claude.
    Retorna (geradas, descartadas).
    """
    geradas     = len(re.findall(r"INSERT\s+INTO\s+public\.questions", texto, re.IGNORECASE))
    descartadas = len(re.findall(
        r"(?:DESCARTADA?|descarta(?:da)?|ignorada?|pulada?)\s*[-–:]",
        texto, re.IGNORECASE
    ))
    return geradas, descartadas


# ─── Validação básica do SQL ───────────────────────────────────────────────────

# Campos obrigatórios que devem aparecer em cada INSERT
_CAMPOS_OBRIGATORIOS = [
    "question", "alternative_a", "alternative_b",
    "alternative_c", "alternative_d", "correct_answer",
    "area", "nivel",
]

# Padrão para capturar o valor de correct_answer dentro de VALUES (...)
_RE_CORRECT_ANSWER = re.compile(
    r"INSERT\s+INTO\s+public\.questions\s*\(([^)]+)\)\s*VALUES\s*\((.+?)\)\s*;",
    re.IGNORECASE | re.DOTALL,
)


def _extrair_valor_campo(colunas: list[str], valores_raw: str, campo: str) -> Optional[str]:
    """
    Tenta extrair o valor de um campo específico do VALUES de um INSERT.
    Limitação: funciona apenas para valores simples (não lida com E'...' com vírgulas internas).
    """
    try:
        idx = next(i for i, c in enumerate(colunas) if c.strip().lower() == campo.lower())
    except StopIteration:
        return None

    # Divide por vírgulas fora de aspas simples (simplificado)
    partes: list[str] = []
    atual = ""
    dentro_aspas = False
    i = 0
    while i < len(valores_raw):
        c = valores_raw[i]
        if c == "'" and (i == 0 or valores_raw[i - 1] != "\\"):
            dentro_aspas = not dentro_aspas
            atual += c
        elif c == "," and not dentro_aspas:
            partes.append(atual.strip())
            atual = ""
        else:
            atual += c
        i += 1
    if atual.strip():
        partes.append(atual.strip())

    if idx >= len(partes):
        return None
    valor = partes[idx].strip().strip("'")
    return valor


def validar_sql(sql_texto: str) -> list[str]:
    """
    Valida os INSERTs gerados pela API.
    Retorna lista de avisos/erros de validação (vazia = tudo OK).
    """
    avisos: list[str] = []
    inserts = list(_RE_CORRECT_ANSWER.finditer(sql_texto))

    if not inserts:
        # Nenhum INSERT encontrado — pode ser normal (sem questões válidas)
        return avisos

    for n, match in enumerate(inserts, start=1):
        colunas_str, valores_str = match.group(1), match.group(2)
        colunas = [c.strip() for c in colunas_str.split(",")]

        # Verifica campos obrigatórios
        for campo in _CAMPOS_OBRIGATORIOS:
            if campo not in [c.lower() for c in colunas]:
                avisos.append(f"INSERT #{n}: campo obrigatório '{campo}' ausente nas colunas.")

        # Verifica correct_answer
        val_ca = _extrair_valor_campo(colunas, valores_str, "correct_answer")
        if val_ca is not None and val_ca.upper() not in config.CORRECT_ANSWER_VALIDOS:
            avisos.append(f"INSERT #{n}: correct_answer inválido '{val_ca}' (esperado A-E).")

        # Verifica area
        val_area = _extrair_valor_campo(colunas, valores_str, "area")
        if val_area is not None and val_area.lower() not in config.AREA_VALIDOS:
            avisos.append(f"INSERT #{n}: area inválida '{val_area}' (esperado: {config.AREA_VALIDOS}).")

        # Verifica nivel
        val_nivel = _extrair_valor_campo(colunas, valores_str, "nivel")
        if val_nivel is not None and val_nivel.lower() not in config.NIVEL_VALIDOS:
            avisos.append(f"INSERT #{n}: nivel inválido '{val_nivel}' (esperado: {config.NIVEL_VALIDOS}).")

        # Verifica aspas simples escapadas (procura por ' não precedido por ' ou E)
        # Aviso simples: se o valor de 'question' contém ' isolado dentro da string SQL
        fragmento = match.group(0)
        aspas_problematicas = re.findall(r"(?<!')'(?!')", fragmento)
        # Filtra as aspas delimitadoras legítimas (início/fim de valores)
        if len(aspas_problematicas) % 2 != 0:
            avisos.append(
                f"INSERT #{n}: possível problema com escape de aspas simples. Verifique o SQL."
            )

    return avisos


# ─── Processamento de um PDF ──────────────────────────────────────────────────

def processar_pdf(
    caminho_pdf: Path,
    client_anthropic: anthropic.Anthropic,
    prompt_sistema: str,
    modelo: str,
) -> ResultadoPDF:
    """Processa um único PDF: extrai texto, chama API, salva SQLs, valida."""
    resultado = ResultadoPDF(nome=caminho_pdf.name)
    logger.info("=" * 60)
    logger.info("Processando: %s", caminho_pdf.name)

    # 1. Extrai texto
    try:
        paginas = extrair_texto_pdf(caminho_pdf)
    except RuntimeError as e:
        resultado.erros.append(str(e))
        logger.error("Falha na extração: %s", e)
        return resultado

    resultado.paginas = len(paginas)
    total_chars = sum(len(t) for _, t in paginas)
    logger.info("  Páginas extraídas : %d", resultado.paginas)
    logger.info("  Total de caracteres: %d", total_chars)

    # 2. Detecta modo: texto ou visão
    media_chars = total_chars / max(len(paginas), 1)
    usar_visao = media_chars < config.MIN_CHARS_POR_PAGINA

    if usar_visao:
        logger.info(
            "  PDF escaneado detectado (média %.0f chars/página < %d). "
            "Usando modo visão (imagens).",
            media_chars, config.MIN_CHARS_POR_PAGINA,
        )
        try:
            imagens = converter_paginas_para_imagens(caminho_pdf)
        except Exception as e:
            resultado.erros.append(f"Falha ao converter PDF em imagens: {e}")
            logger.error("  Falha ao converter PDF em imagens: %s", e)
            return resultado

        blocos_visao = dividir_imagens_em_blocos(imagens)
        resultado.blocos = len(blocos_visao)
        if resultado.blocos > 1:
            logger.info("  PDF dividido em %d blocos de imagem.", resultado.blocos)
    else:
        # 3a. Divide em blocos de texto se necessário
        blocos = dividir_em_blocos(paginas)
        resultado.blocos = len(blocos)
        if resultado.blocos > 1:
            logger.info("  PDF dividido em %d blocos para processamento.", resultado.blocos)

    config.OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # 3. Processa cada bloco
    iterador_blocos = blocos_visao if usar_visao else blocos
    for idx_bloco, bloco in enumerate(iterador_blocos, start=1):
        pagina_ini = bloco[0][0]
        pagina_fim = bloco[-1][0]
        sufixo = f"_parte{idx_bloco}" if resultado.blocos > 1 else ""
        nome_sql = f"{caminho_pdf.stem}{sufixo}.sql"
        caminho_sql = config.OUTPUT_DIR / nome_sql

        logger.info("  Bloco %d/%d (pgs %d–%d)...", idx_bloco, resultado.blocos, pagina_ini, pagina_fim)

        if usar_visao:
            res_bloco = chamar_api_claude_visao(client_anthropic, bloco, prompt_sistema, modelo)
        else:
            texto_bloco = "\n\n".join(
                f"[PÁGINA {num}]\n{texto}" for num, texto in bloco
            )
            res_bloco = chamar_api_claude(client_anthropic, texto_bloco, prompt_sistema, modelo)

        # Acumula métricas
        resultado.tokens_input_total       += res_bloco.tokens_input
        resultado.tokens_output_total      += res_bloco.tokens_output
        resultado.tokens_cache_write_total += res_bloco.tokens_cache_write
        resultado.tokens_cache_read_total  += res_bloco.tokens_cache_read
        resultado.custo_total_usd          += res_bloco.custo_usd
        resultado.erros.extend(res_bloco.erros)

        if res_bloco.erros:
            logger.error("  Erros no bloco %d: %s", idx_bloco, "; ".join(res_bloco.erros))
            continue

        if not res_bloco.sql_gerado.strip():
            logger.warning("  Bloco %d: resposta vazia da API.", idx_bloco)
            continue

        # Conta questões
        geradas, descartadas = contar_questoes_na_resposta(res_bloco.sql_gerado)
        resultado.questoes_geradas     += geradas
        resultado.questoes_descartadas += descartadas

        logger.info(
            "  Bloco %d: %d questão(ões) gerada(s), %d descartada(s)",
            idx_bloco, geradas, descartadas,
        )
        logger.info(
            "  Tokens — input: %d, output: %d, cache_write: %d, cache_read: %d | Custo: US$ %.6f",
            res_bloco.tokens_input,
            res_bloco.tokens_output,
            res_bloco.tokens_cache_write,
            res_bloco.tokens_cache_read,
            res_bloco.custo_usd,
        )

        # Valida SQL
        avisos_val = validar_sql(res_bloco.sql_gerado)
        if avisos_val:
            resultado.avisos_validacao.extend(avisos_val)
            logger.warning("  Avisos de validação no bloco %d:", idx_bloco)
            for av in avisos_val:
                logger.warning("    • %s", av)

        # Salva SQL
        modo_str = "visão (imagem)" if usar_visao else "texto"
        cabecalho = (
            f"-- Gerado por automatizador-questoes em {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n"
            f"-- PDF: {caminho_pdf.name}  |  Bloco: {idx_bloco}/{resultado.blocos}"
            f"  |  Páginas: {pagina_ini}–{pagina_fim}\n"
            f"-- Questões geradas: {geradas}  |  Descartadas: {descartadas}\n"
            f"-- Modelo: {modelo}  |  Modo: {modo_str}\n"
            f"-- REVISE ANTES DE EXECUTAR NO SUPABASE\n\n"
        )
        caminho_sql.write_text(cabecalho + res_bloco.sql_gerado, encoding="utf-8")
        resultado.arquivos_sql.append(str(caminho_sql))
        logger.info("  SQL salvo em: %s", caminho_sql)

    return resultado


# ─── Resumo final ─────────────────────────────────────────────────────────────

def imprimir_resumo(resultados: list[ResultadoPDF]) -> None:
    """Imprime e registra o resumo consolidado da execução."""
    total_pdfs       = len(resultados)
    total_paginas    = sum(r.paginas for r in resultados)
    total_geradas    = sum(r.questoes_geradas for r in resultados)
    total_descart    = sum(r.questoes_descartadas for r in resultados)
    total_erros      = sum(len(r.erros) for r in resultados)
    total_avisos     = sum(len(r.avisos_validacao) for r in resultados)
    custo_total      = sum(r.custo_total_usd for r in resultados)
    tokens_in_total  = sum(r.tokens_input_total for r in resultados)
    tokens_out_total = sum(r.tokens_output_total for r in resultados)
    tokens_cw_total  = sum(r.tokens_cache_write_total for r in resultados)
    tokens_cr_total  = sum(r.tokens_cache_read_total for r in resultados)

    separador = "=" * 60
    resumo = textwrap.dedent(f"""
        {separador}
        RESUMO DA EXECUÇÃO
        {separador}
        PDFs processados  : {total_pdfs}
        Páginas extraídas : {total_paginas}
        Questões geradas  : {total_geradas}
        Questões descart. : {total_descart}
        Erros             : {total_erros}
        Avisos de SQL     : {total_avisos}
        {separador}
        TOKENS CONSUMIDOS
          Input           : {tokens_in_total:,}
          Output          : {tokens_out_total:,}
          Cache write     : {tokens_cw_total:,}
          Cache read      : {tokens_cr_total:,}
        CUSTO ESTIMADO    : US$ {custo_total:.6f}
        {separador}
    """).strip()

    logger.info("\n%s", resumo)

    if total_erros:
        logger.warning("Erros encontrados:")
        for r in resultados:
            for e in r.erros:
                logger.warning("  [%s] %s", r.nome, e)

    if total_avisos:
        logger.warning("Avisos de validação de SQL:")
        for r in resultados:
            for av in r.avisos_validacao:
                logger.warning("  [%s] %s", r.nome, av)


# ─── Ponto de entrada ──────────────────────────────────────────────────────────

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Automatizador de questões de vestibular — extrai PDFs e gera SQL."
    )
    parser.add_argument(
        "--modelo",
        choices=["sonnet", "haiku"],
        default=None,
        help="Modelo a usar: 'sonnet' (padrão) ou 'haiku' (mais econômico).",
    )
    parser.add_argument(
        "--pdf",
        type=Path,
        default=None,
        help="Processar apenas este PDF (caminho relativo à pasta pdfs/ ou absoluto).",
    )
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    # Determina modelo
    if args.modelo == "haiku":
        modelo = config.MODELO_FALLBACK
    elif args.modelo == "sonnet":
        modelo = config.MODELO_PRINCIPAL
    else:
        modelo = config.MODELO_ATIVO

    logger.info("Modelo selecionado: %s", modelo)

    # Valida chave da API
    if not config.ANTHROPIC_API_KEY:
        logger.error(
            "Chave da API não encontrada.\n"
            "Configure a variável de ambiente:\n"
            "  export ANTHROPIC_API_KEY=sua_chave_aqui"
        )
        sys.exit(1)

    # Carrega prompt do sistema
    try:
        prompt_sistema = carregar_prompt_sistema()
    except FileNotFoundError as e:
        logger.error(str(e))
        sys.exit(1)

    logger.info("Prompt do sistema carregado (%d caracteres).", len(prompt_sistema))

    # Inicializa cliente Anthropic
    client_anthropic = anthropic.Anthropic(api_key=config.ANTHROPIC_API_KEY)

    # Determina quais PDFs processar
    config.PDF_DIR.mkdir(parents=True, exist_ok=True)

    if args.pdf:
        caminho = args.pdf if args.pdf.is_absolute() else config.PDF_DIR / args.pdf
        if not caminho.exists():
            logger.error("PDF não encontrado: %s", caminho)
            sys.exit(1)
        pdfs = [caminho]
    else:
        pdfs = sorted(config.PDF_DIR.glob("*.pdf"))

    if not pdfs:
        logger.warning(
            "Nenhum PDF encontrado em '%s'.\n"
            "Coloque os PDFs nessa pasta e execute novamente.",
            config.PDF_DIR,
        )
        sys.exit(0)

    logger.info("PDFs a processar: %d", len(pdfs))

    # Processa
    resultados: list[ResultadoPDF] = []
    for caminho_pdf in pdfs:
        resultado = processar_pdf(caminho_pdf, client_anthropic, prompt_sistema, modelo)
        resultados.append(resultado)

    # Resumo
    imprimir_resumo(resultados)


if __name__ == "__main__":
    main()
