# Automatizador de Questões de Vestibular

Script Python que extrai questões de PDFs de vestibular usando a API do Claude (Anthropic) e gera arquivos `.sql` com `INSERT`s prontos para revisão e execução no Supabase.

## Pré-requisitos

- Python 3.10+
- Chave da API Anthropic

## Instalação

```bash
# 1. Clone o repositório
git clone <url-do-repositorio>
cd claude-destrava-questoes

# 2. Instale as dependências
pip install -r requirements.txt

# 3. Configure sua chave da API
export ANTHROPIC_API_KEY=sua_chave_aqui
```

## Uso

```bash
# Processar todos os PDFs da pasta /pdfs
python processar_questoes.py

# Usar o modelo mais econômico (haiku)
python processar_questoes.py --modelo haiku

# Processar apenas um PDF específico
python processar_questoes.py --pdf nome_do_arquivo.pdf
```

1. Coloque os PDFs de questões na pasta `pdfs/`
2. Execute o script
3. Os arquivos `.sql` estarão em `output/`
4. **Revise os SQLs antes de executar no Supabase**
5. Consulte os logs em `logs/` para detalhes da execução

## Estrutura de arquivos

```
.
├── processar_questoes.py   # Script principal
├── prompt_sistema.txt      # Prompt enviado ao Claude como system message
├── config.py               # Configurações (modelo, caminhos, limites, preços)
├── requirements.txt        # Dependências Python
├── pdfs/                   # Coloque aqui os PDFs de entrada
├── output/                 # SQLs gerados (um arquivo por PDF/bloco)
└── logs/                   # Logs de execução com métricas e erros
```

## Configurações

Edite `config.py` para ajustar:

| Configuração | Padrão | Descrição |
|---|---|---|
| `MODELO_ATIVO` | `claude-sonnet-4-5-20250514` | Modelo principal |
| `MODELO_FALLBACK` | `claude-haiku-4-5-20251001` | Modelo econômico |
| `MAX_TOKENS` | `8000` | Máximo de tokens na resposta |
| `MAX_CHARS_POR_BLOCO` | `100000` | Limite de chars antes de dividir o PDF |
| `PAGINAS_POR_BLOCO` | `30` | Máximo de páginas por chamada à API |
| `MAX_RETRIES` | `3` | Tentativas em caso de erro |
| `RETRY_BASE_DELAY` | `2.0` | Segundos base para backoff exponencial |

## Funcionamento

1. **Extração de texto**: usa `pdfplumber` como extrator principal; cai para `PyMuPDF` em caso de falha.
2. **Chunking**: PDFs com mais de 100.000 caracteres são divididos em blocos de até 30 páginas, cada um processado separadamente.
3. **Prompt caching**: o prompt do sistema (~3.000 tokens) é cacheado — a partir da 2ª chamada o custo do prompt cai ~90%.
4. **Streaming**: respostas longas são recebidas via streaming para evitar timeout.
5. **Retry**: erros de rede e de servidor são retentados com backoff exponencial (2s, 4s, 8s).
6. **Validação**: cada INSERT gerado é validado (campos obrigatórios, `correct_answer`, `area`, `nivel`).
7. **Log**: arquivo de log com nome `execucao_YYYYMMDD_HHMMSS.log` é criado em `logs/` a cada execução.

## Formato do SQL gerado

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Enunciado da questão...',
  'Alternativa A',
  'Alternativa B',
  'Alternativa C',
  'Alternativa D',
  'B',
  'humanas',
  'medium',
  'Texto de apoio aqui',
  NULL,
  NULL,
  'enem',
  'História',
  'Brasil República',
  NULL,
  NULL,
  NULL,
  NULL,
  NULL
);
```

## Custo estimado

O script exibe o custo estimado ao final de cada execução. Referência aproximada:

| Modelo | Entrada | Saída | Cache read |
|---|---|---|---|
| Sonnet 4.5 | US$ 3,00/M tokens | US$ 15,00/M tokens | US$ 0,30/M tokens |
| Haiku 4.5 | US$ 1,00/M tokens | US$ 5,00/M tokens | US$ 0,10/M tokens |

Um PDF de 50 páginas com ~40 questões usa aproximadamente 15.000–25.000 tokens de entrada e 8.000 tokens de saída.

## Segurança

- A chave da API **nunca** deve ser colocada diretamente no código.
- Use sempre a variável de ambiente `ANTHROPIC_API_KEY`.
- Os SQLs gerados não são executados automaticamente — **revisão humana é obrigatória antes de rodar no banco**.

## Dependências

- [`anthropic`](https://pypi.org/project/anthropic/) — SDK oficial da Anthropic
- [`pdfplumber`](https://pypi.org/project/pdfplumber/) — extração de texto de PDFs
- [`PyMuPDF`](https://pypi.org/project/PyMuPDF/) — extração alternativa (fallback)
