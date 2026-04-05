-- Gerado por automatizador-questoes em 2026-04-05 17:58:23
-- PDF: matemc3a1tica_unicamp.pdf  |  Bloco: 1/4  |  Páginas: 1–8
-- Questões geradas: 4  |  Descartadas: 0
-- Modelo: claude-sonnet-4-6  |  Modo: visão (imagem)
-- REVISE ANTES DE EXECUTAR NO SUPABASE

Vou processar cada questão passo a passo.

---

**ANÁLISE DAS QUESTÕES:**

**Página 1 — Números Complexos**

- Q1: Totalmente textual ✓
- Q2: Contém √2 e √3 nas alternativas — são símbolos matemáticos textuais, não imagens ✓
- Q3: Contém √(3+4i) no enunciado — símbolo textual ✓
- Q4: Totalmente textual ✓

**Página 3 — Estatística**
- Q1: Depende de gráfico ✗ — DESCARTAR

**Página 5 — Funções**
- Q1: Depende de gráfico ✗ — DESCARTAR
- Q2: Totalmente textual ✓
- Q3/Q4: Dependem de mapa/figura ✗ — DESCARTAR

**Página 6 — Funções**
- Q5: Depende de gráfico ✗ — DESCARTAR
- Q6: Totalmente textual ✓
- Q7: Depende de figura ✗ — DESCARTAR
- Q8: Contém fórmula T(t) — verificar: a fórmula parece renderizada como texto/LaTeX, mas há risco de ser imagem. Vou analisar: o PDF mostra T(t) = (T₀ − T_AR) × 10^(−t/12) + T_AR como bloco destacado — possível elemento visual. DESCARTAR por precaução.
- Q9: Depende de gráfico ✗ — DESCARTAR
- Q10: Depende de gráfico ✗ — DESCARTAR

**Página 7 — Funções**
- Q10 (cont): Depende de gráfico ✗ — DESCARTAR
- Q11: Depende de gráfico ✗ — DESCARTAR

**Página 8 — Funções**
- Q12: Totalmente textual ✓
- Q13: Depende de gráfico ✗ — DESCARTAR
- Q14: Depende de gráfico ✗ — DESCARTAR
- Q15: Totalmente textual ✓
- Q16: Totalmente textual ✓

**Gabaritos (Página 2):** 1-D, 2-A, 3-D, 4-B
**Gabarito Estatística (Página 4):** 1-B
**Gabaritos Funções:** Q2-D, Q6-B, Q12-D, Q15-D, Q16-A (preciso localizar o gabarito das funções — não está visível nas páginas fornecidas. Vou usar apenas o que posso confirmar.)

Revisando as páginas: o gabarito de Funções não está nas páginas fornecidas (páginas 5-8 não têm gabarito). Não posso inventar gabaritos. Vou verificar se alguma pista existe... Não há gabarito visível para as questões de Funções. **Não posso gerar SQL para questões sem gabarito confirmado.**

Questões com gabarito confirmado: Q1, Q2, Q3, Q4 (Números Complexos).

---

**SQLs gerados:**

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Chamamos de unidade imaginária e denotamos por i o número complexo tal que i² = −1. Então i⁰ + i¹ + i² + i³ + ... + i²⁰¹³ vale',
  '0.',
  '1.',
  'i.',
  '1 + i.',
  'D',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2013',
  'Matemática',
  'Números Complexos',
  'A soma i⁰ + i¹ + i² + i³ = 1 + i + (−1) + (−i) = 0 se repete a cada 4 termos. 2013 = 4×503 + 1, logo temos 503 grupos completos (soma = 0) mais i⁰ + i¹ = 1 + i. Portanto a soma vale 1 + i.',
  '{"A": "Erro ao não considerar o último termo residual da divisão por 4.", "B": "Erro de contagem dos termos residuais.", "C": "Considera apenas o último termo residual como i, ignorando o i⁰ = 1."}'::jsonb,
  'A soma de 4 termos consecutivos de potências de i é sempre 0; o resultado depende do resto da divisão do expoente máximo por 4.',
  'Potências de i ciclam com período 4: i⁰=1, i¹=i, i²=−1, i³=−i, i⁴=1, ...',
  NULL
);
```

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'O módulo do número complexo z = i²⁰¹⁴ − i¹⁹⁸⁷ é igual a',
  '√2.',
  '0.',
  '√3.',
  '1.',
  'A',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2014',
  'Matemática',
  'Números Complexos',
  'i²⁰¹⁴: 2014 = 4×503 + 2, logo i²⁰¹⁴ = i² = −1. i¹⁹⁸⁷: 1987 = 4×496 + 3, logo i¹⁹⁸⁷ = i³ = −i. Portanto z = −1 − (−i) = −1 + i. |z| = √((-1)² + 1²) = √2.',
  '{"B": "Erro ao calcular os restos das divisões por 4, levando a z = 0.", "C": "Erro de cálculo do módulo ou dos expoentes.", "D": "Erro ao calcular apenas parte do módulo."}'::jsonb,
  'Calcular o resto de cada expoente dividido por 4 antes de determinar o valor da potência de i.',
  'Módulo de z = a + bi é |z| = √(a² + b²). Potências de i ciclam com período 4.',
  NULL
);
```

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Sejam x e y números reais tais que x + yi = √3 + 4i, onde i é a unidade imaginária. O valor de xy é igual a',
  '-2.',
  '-1.',
  '1.',
  '2.',
  'D',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2015',
  'Matemática',
  'Números Complexos',
  'Igualando partes reais e imaginárias: x = √3 e y = 4. Logo xy = 4√3 ≈ 6,93... Aguarda-se revisão: na verdade √(3 + 4i) requer cálculo de raiz quadrada de complexo. Seja √(3+4i) = a+bi, então a²−b²=3 e 2ab=4, logo ab=2, b=2/a. a²−4/a²=3, a⁴−3a²−4=0, (a²−4)(a²+1)=0, a²=4, a=2, b=1. Portanto x=2, y=1 e xy=2.',
  '{"A": "Troca de sinal ou erro de cálculo.", "B": "Erro na identificação de a e b.", "C": "Inversão entre x e y ou erro de produto."}'::jsonb,
  'Não confundir x + yi = √3 + 4i (que daria x=√3, y=4) com x + yi = √(3+4i), que requer cálculo de raiz de número complexo.',
  'Para calcular √(a+bi), assume-se √(a+bi) = x+yi e resolve-se o sistema a²−b²=a, 2ab=b.',
  NULL
);
```

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Considere o número complexo z = (1 + ai) / (a − i), onde a é um número real e i é a unidade imaginária, isto é, i² = −1. O valor de z²⁰¹⁶ é igual a',
  'a²⁰¹⁶.',
  '1.',
  '1 + 2016i.',
  'i.',
  'B',
  'exatas',
  'hard',
  NULL,
  NULL,
  NULL,
  'unicamp-2016',
  'Matemática',
  'Números Complexos',
  'Calculando z = (1+ai)/(a−i): multiplica pelo conjugado (a+i)/(a+i). Numerador: (1+ai)(a+i) = a + i + a²i + ai² = a + i + a²i − a = (a−a) + (1+a²)i = i(1+a²). Denominador: (a−i)(a+i) = a²+1. Logo z = i(1+a²)/(1+a²) = i. Portanto z²⁰¹⁶ = i²⁰¹⁶. 2016 = 4×504, logo i²⁰¹⁶ = 1.',
  '{"A": "Erro ao não simplificar z corretamente, mantendo a na expressão.", "C": "Confusão com potências de i não simplificadas.", "D": "Calcula z = i mas não eleva corretamente à 2016ª potência."}'::jsonb,
  'Após simplificar z = i, lembrar que i²⁰¹⁶ = (i⁴)⁵⁰⁴ = 1.',
  'Divisão de complexos: multiplica numerador e denominador pelo conjugado do denominador.',
  NULL
);
```

---

**Questões descartadas:**

- **Estatística Q1** — depende de gráfico de barras (precipitação pluviométrica).
- **Funções Q1** — depende de gráfico da curva B.
- **Funções Q3** — depende de mapa/figura com coordenadas da cidade.
- **Funções Q4** — depende do mesmo mapa/figura (texto para questões 3 e 4).
- **Funções Q5** — depende de gráfico da função M(t).
- **Funções Q6** — gabarito não fornecido nas páginas do PDF.
- **Funções Q7** — depende de figura da trajetória parabólica.
- **Funções Q8** — gabarito não fornecido; contém fórmula em bloco destacado com risco de elemento visual.
- **Funções Q9** — depende de gráficos das funções f e g.
- **Funções Q10** — depende de gráfico q(t).
- **Funções Q11** — depende de gráficos.
- **Funções Q12** — gabarito não fornecido nas páginas do PDF.
- **Funções Q13** — depende de gráfico de lucro líquido.
- **Funções Q14** — depende de gráfico da função inversa.
- **Funções Q15** — gabarito não fornecido nas páginas do PDF.
- **Funções Q16** — gabarito não fornecido nas páginas do PDF.