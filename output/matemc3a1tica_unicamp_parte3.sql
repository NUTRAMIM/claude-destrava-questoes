-- Gerado por automatizador-questoes em 2026-04-05 18:01:13
-- PDF: matemc3a1tica_unicamp.pdf  |  Bloco: 3/4  |  Páginas: 17–24
-- Questões geradas: 10  |  Descartadas: 0
-- Modelo: claude-sonnet-4-6  |  Modo: visão (imagem)
-- REVISE ANTES DE EXECUTAR NO SUPABASE

Vou processar cada questão passo a passo.

---

**ANÁLISE DAS QUESTÕES:**

**Página 17:** Apenas gabarito. Nenhuma questão.

**Página 18 — Matriz e sistema linear:**

- Q1: Contém sistema linear com equações — totalmente textual. ✅ Gabarito: A
- Q2: "Considere a matriz M = |1 a 1 / b 1 a / 1 b 1|" — contém representação de matriz (elemento visual/tabela estrutural). ❌ Descartada.
- Q3: "Considere a matriz A = |a 0 / b 1|" — contém representação de matriz. ❌ Descartada.
- Q4: Contém sistema linear com equações — totalmente textual. ✅ Gabarito: A
- Q5: Questão sobre elementos internos de matriz — totalmente textual. ✅ Gabarito: A
- Q6: Contém sistema linear com equações — totalmente textual. ✅ Gabarito: D

**Página 19 — Matriz e sistema linear:**

- Q7: "Considere a matriz quadrada A = |cosx 0 -senx / 0 1 0 / senx 0 cosx|" — contém representação de matriz (tabela/diagrama). ❌ Descartada.

**Página 21 — Polinômio:**

- Q1: Alternativas contêm frações (b/a + a, -b/a - a, etc.) — expressões matemáticas textuais. Verificando: as alternativas são escritas como texto com fração. O enunciado menciona p(x) = x³ + ax² + bx + (b/a)³. Totalmente textual. ✅ Gabarito: D
- Q2: Enunciado p(x) = x³ - x² + ax - a — totalmente textual. ✅ Gabarito: C
- Q3: p(x) = x³ + x² - ax - 3 — totalmente textual. ✅ Gabarito: D

**Página 23 — Progressões:**

- Q1: Triângulo retângulo com PA — totalmente textual. ✅ Gabarito: C
- Q2: PA com 13 termos — totalmente textual. ✅ Gabarito: A
- Q3: PG (a, b, c) — totalmente textual. ✅ Gabarito: C

---

**Observação sobre Q1 (Matriz/sistema linear, p.18):** O enunciado descreve um problema de bagagem e pede identificar o sistema linear correto. As alternativas (a), (b), (c), (d) apresentam sistemas lineares escritos textualmente com equações. São totalmente textuais. ✅

---

```sql
-- Questão 1 — Matriz e sistema linear (2012)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'As companhias aéreas costumam estabelecer um limite de peso para a bagagem de cada passageiro, cobrando uma taxa por quilograma de excesso de peso. Quando dois passageiros compartilham a bagagem, seus limites são considerados em conjunto. Em um determinado voo, tanto um casal como um senhor que viajava sozinho transportaram 60 kg de bagagem e foram obrigados a pagar pelo excesso de peso. O valor que o senhor pagou correspondeu a 3,5 vezes o valor pago pelo casal. Para determinar o peso excedente das bagagens do casal (x) e do senhor que viajava sozinho (y), bem como o limite de peso que um passageiro pode transportar sem pagar qualquer taxa (z), pode-se resolver o seguinte sistema linear. Qual das alternativas apresenta o sistema correto?',
  'x + 2z = 60 / y + z = 60 / 3,5x - y = 0',
  'x + z = 60 / y + 2z = 60 / 3,5x - y = 0',
  'x + 2z = 60 / y + z = 60 / 3,5x + y = 0',
  'x + z = 60 / y + 2z = 60 / 3,5x + y = 0',
  'A',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2012',
  'Matemática',
  'Sistema linear',
  'O casal são dois passageiros, então seu limite conjunto é 2z, e o senhor é um passageiro com limite z. Como ambos transportaram 60 kg: x + 2z = 60 e y + z = 60. O valor pago é proporcional ao excesso, e o senhor pagou 3,5 vezes o valor do casal: y = 3,5x, ou seja, 3,5x - y = 0. Isso corresponde à alternativa (a).',
  '{"B": "Inverte os limites do casal e do senhor na equação do peso.", "C": "Erra o sinal na equação da proporção dos valores pagos.", "D": "Combina os dois erros das alternativas B e C."}'::jsonb,
  'Confundir o limite de peso do casal (2z) com o do senhor (z) é o erro mais comum.',
  NULL,
  NULL
);

-- Questão 4 — Sistema linear em três variáveis (2015)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Considere o sistema linear nas variáveis x, y e z: x + 2y + 3z = 20 e 7x + 8y - mz = 26, onde m é um número real. Sejam a < b < c números inteiros consecutivos tais que (x, y, z) = (a, b, c) é uma solução desse sistema. O valor de m é igual a',
  '3.',
  '2.',
  '1.',
  '0.',
  'A',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2015',
  'Matemática',
  'Sistema linear',
  'Como a, b, c são inteiros consecutivos, b = a+1 e c = a+2. Substituindo em x + 2y + 3z = 20: a + 2(a+1) + 3(a+2) = 20 → a + 2a + 2 + 3a + 6 = 20 → 6a + 8 = 20 → 6a = 12 → a = 2. Logo a=2, b=3, c=4. Substituindo em 7x + 8y - mz = 26: 7(2) + 8(3) - m(4) = 26 → 14 + 24 - 4m = 26 → 38 - 4m = 26 → 4m = 12 → m = 3.',
  '{"B": "Erro de cálculo ao substituir os valores consecutivos.", "C": "Erro de cálculo ao resolver a equação para m.", "D": "Supõe m = 0, ignorando o cálculo correto."}'::jsonb,
  'Esquecer que inteiros consecutivos seguem a padrão b = a+1 e c = a+2.',
  NULL,
  NULL
);

-- Questão 5 — Elementos internos de matriz (2016)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Em uma matriz, chamam-se elementos internos aqueles que não pertencem à primeira nem à última linha ou coluna. O número de elementos internos em uma matriz com 5 linhas e 6 colunas é igual a',
  '12.',
  '15.',
  '16.',
  '20.',
  'A',
  'exatas',
  'easy',
  NULL,
  NULL,
  NULL,
  'unicamp-2016',
  'Matemática',
  'Matrizes',
  'Uma matriz 5x6 tem elementos internos nas linhas 2, 3, 4 (3 linhas internas) e colunas 2, 3, 4, 5 (4 colunas internas). O número de elementos internos é 3 × 4 = 12.',
  '{"B": "Erro ao considerar 3 linhas × 5 colunas internas.", "C": "Erro ao considerar 4 linhas × 4 colunas internas.", "D": "Erro ao considerar 4 linhas × 5 colunas internas."}'::jsonb,
  'Contar a primeira e a última linha/coluna como internas, resultando em produto errado.',
  NULL,
  NULL
);

-- Questão 6 — Sistema linear (2016)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Considere o sistema linear nas variáveis reais x, y, z e w: x - y = 1, y + z = 2, w - z = 3. Logo, a soma x + y + z + w é igual a',
  '-2.',
  '0.',
  '6.',
  '8.',
  'D',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2016',
  'Matemática',
  'Sistema linear',
  'Somando as três equações: (x - y) + (y + z) + (w - z) = 1 + 2 + 3 → x + w = 6. Para encontrar x + y + z + w, note que somando as equações adequadamente: x - y = 1 → x = y + 1; w - z = 3 → w = z + 3. Então x + y + z + w = (y+1) + y + z + (z+3) = 2y + 2z + 4. Da equação y + z = 2: x + y + z + w = 2(y+z) + 4 = 2(2) + 4 = 8.',
  '{"A": "Erro de sinal ao somar as equações.", "B": "Erro ao calcular a soma final.", "C": "Soma apenas parte das variáveis corretamente."}'::jsonb,
  'Tentar resolver o sistema para valores individuais em vez de manipular algebricamente as equações.',
  NULL,
  NULL
);

-- Questão 1 — Polinômio (2013)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Sejam r, s e t as raízes do polinômio p(x) = x³ + ax² + bx + (b/a)³, em que a e b são constantes reais não nulas. Se s² = rt, então a soma r + t é igual a',
  'b/a + a',
  '-b/a - a',
  'a - b/a',
  'b/a - a',
  'D',
  'exatas',
  'hard',
  NULL,
  NULL,
  NULL,
  'unicamp-2013',
  'Matemática',
  'Polinômios',
  'Pelas relações de Girard para p(x) = x³ + ax² + bx + (b/a)³: r+s+t = -a; rs+rt+st = b; rst = -(b/a)³. Como s² = rt, e rst = -(b/a)³, temos s·(rt) = s·s² = s³ = -(b/a)³, logo s = -b/a. Então r+t = -a - s = -a - (-b/a) = -a + b/a = b/a - a.',
  '{"A": "Erro de sinal ao calcular r+t = -a - s.", "B": "Confunde o sinal de s ou de a.", "C": "Inverte a ordem da subtração."}'::jsonb,
  'Errar o sinal na substituição de s nas relações de Girard.',
  NULL,
  NULL
);

-- Questão 2 — Polinômio (2015)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'O polinômio p(x) = x³ - x² + ax - a, onde a é um número real. Se x = 1 é a única raiz real de p(x), então podemos afirmar que',
  'a < 0.',
  'a < 1.',
  'a > 0.',
  'a > 1.',
  'C',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2015',
  'Matemática',
  'Polinômios',
  'Fatorando p(x): p(x) = x²(x-1) + a(x-1) = (x-1)(x²+a). Para x=1 ser a única raiz real, o fator x²+a não pode ter raízes reais, ou seja, x²+a > 0 para todo x real, o que exige a > 0. Se a ≤ 0, x² = -a teria solução real.',
  '{"A": "Se a < 0, x² + a = 0 teria raízes reais, contradizendo a unicidade.", "B": "a < 1 é condição insuficiente; a pode ser negativo.", "D": "a > 1 é mais restritivo que o necessário; a > 0 já é suficiente."}'::jsonb,
  'Não fatorar p(x) corretamente e não analisar as condições para unicidade da raiz real.',
  NULL,
  NULL
);

-- Questão 3 — Polinômio (2016)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Considere o polinômio cúbico p(x) = x³ + x² - ax - 3, onde a é um número real. Sabendo que r e -r são raízes reais de p(x), podemos afirmar que p(1) é igual a',
  '3.',
  '1.',
  '-2.',
  '-4.',
  'D',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2016',
  'Matemática',
  'Polinômios',
  'Como r e -r são raízes, pelas relações de Girard para p(x) = x³ + x² - ax - 3: soma das raízes = r + (-r) + t = -1 → t = -1. Produto das raízes = r·(-r)·t = 3 → -r²·(-1) = 3 → r² = 3. Soma dos produtos dois a dois: r(-r) + rt + (-r)t = a → -r² + t(r-r) = a → -3 + 0 = a → espera, r(-r) + (r+(-r))t = -r² + 0 = -3 = -a → a = 3. Portanto p(1) = 1 + 1 - 3(1) - 3 = 2 - 3 - 3 = -4.',
  '{"A": "Erro no cálculo de a ou na substituição x=1.", "B": "Erro parcial no cálculo das relações de Girard.", "C": "Erro de sinal ao calcular p(1)."}'::jsonb,
  'Errar as relações de Girard ou cometer erro aritmético ao calcular p(1).',
  NULL,
  NULL
);

-- Questão 1 — Progressões (2014)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'O perímetro de um triângulo retângulo é igual a 6,0 m e as medidas dos lados estão em progressão aritmética (PA). A área desse triângulo é igual a',
  '3,0 m².',
  '2,0 m².',
  '1,5 m².',
  '3,5 m².',
  'C',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  'unicamp-2014',
  'Matemática',
  'Progressões aritméticas',
  'Os lados em PA podem ser escritos como (a-d), a, (a+d). O perímetro é 3a = 6 → a = 2. Para triângulo retângulo, a hipotenusa é o maior lado (a+d) e vale o teorema de Pitágoras: (a-d)² + a² = (a+d)² → a² - 2ad + d² + a² = a² + 2ad + d² → a² - 4ad = 0 → a(a-4d) = 0. Como a≠0: a = 4d → d = a/4 = 0,5. Lados: 1,5; 2; 2,5 m. Área = (1,5 × 2)/2 = 1,5 m².',
  '{"A": "Erro no cálculo da área, possivelmente usando base e altura incorretos.", "B": "Erro ao determinar os lados do triângulo.", "D": "Valor sem correspondência com o cálculo correto."}'::jsonb,
  'Não aplicar o Teorema de Pitágoras para determinar a razão d da PA.',
  NULL,
  NULL
);

-- Questão 2 — Progressões (2015)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Se (a₁, a₂, ... , a₁₃) é uma progressão aritmética (PA) cuja soma dos termos é 78, então a₇ é igual a',
  '6.',
  '7.',
  '8.',
  '9.',
  'A',
  'exatas',
  'easy',
  NULL,
  NULL,
  NULL,
  'unicamp-2015',
  'Matemática',
  'Progressões aritméticas',
  'A soma de uma PA com n termos é S = n·a_médio. Para n=13 termos, o termo central é a₇ (termo do meio). Portanto S = 13·a₇ = 78 → a₇ = 78/13 = 6.',
  '{"B": "Erro de divisão: 78/13 ≠ 7.", "C": "Erro de divisão: 78/13 ≠ 8.", "D": "Erro de divisão: 78/13 ≠ 9."}'::jsonb,
  'Confundir a fórmula da soma ou errar a divisão 78/13.',
  NULL,
  NULL
);

-- Questão 3 — Progressões (2016)
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  'Seja (a, b, c) uma progressão geométrica de números reais com a ≠ 0. Definindo s = a + b + c, o menor valor possível para s/a é igual a',
  '1/2.',
  '2/3.',
  '3/4.',
  '4/5.',
  'C',
  'exatas',
  'hard',
  NULL,
  NULL,
  NULL,
  'unicamp-2016',
  'Matemática',
  'Progressões geométricas',
  'Como (a, b, c) é PG com razão q, temos b = aq e c = aq². Então s/a = (a + aq + aq²)/a = 1 + q + q². A função f(q) = q² + q + 1 tem mínimo em q = -1/2: f(-1/2) = 1/4 - 1/2 + 1 = 3/4. Portanto o menor valor de s/a é 3/4.',
  '{"A": "Valor menor que o mínimo real da função quadrática.", "B": "Erro ao calcular o vértice da parábola.", "D": "Valor maior que o mínimo real da função quadrática."}'::jsonb,
  'Não perceber que s/a é uma função quadrática em q e não minimizá-la corretamente.',
  NULL,
  NULL
);
```

---

**Questões descartadas:**

- Q2 (Matriz e sistema linear, 2014): descartada por conter representação matricial (tabela 3×3) no enunciado.
- Q3 (Matriz e sistema linear, 2015): descartada por conter representação matricial (tabela 2×2) no enunciado.
- Q7 (Matriz e sistema linear, 2016): descartada por conter representação matricial (tabela 3×3) no enunciado.