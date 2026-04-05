-- Gerado por automatizador-questoes em 2026-04-05 18:02:19
-- PDF: matemc3a1tica_unicamp.pdf  |  Bloco: 4/4  |  Páginas: 25–29
-- Questões geradas: 7  |  Descartadas: 0
-- Modelo: claude-sonnet-4-6  |  Modo: visão (imagem)
-- REVISE ANTES DE EXECUTAR NO SUPABASE

Vou analisar cada questão passo a passo.

**Páginas 25-26: Razão, proporção e porcentagem**

- Q1: Contém gráfico de barras → DESCARTAR
- Q2: Totalmente textual → PROCESSAR (gabarito: D)
- Q3: Totalmente textual → PROCESSAR (gabarito: D)
- Q4: Totalmente textual → PROCESSAR (gabarito: B)
- Q5: Contém gráfico de pizza → DESCARTAR
- Q6: Totalmente textual → PROCESSAR (gabarito: A)
- Q7: Totalmente textual → PROCESSAR (gabarito: C)
- Q8: Contém tabela → DESCARTAR
- Q9: Totalmente textual → PROCESSAR (gabarito: B)

**Páginas 28-29: Trigonometria**

- Q1: Contém figura/ilustração → DESCARTAR
- Q2: Totalmente textual → PROCESSAR (gabarito: C)

---

```sql
INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2011) Um determinado cidadão recebe um salário bruto de R$ 2.500,00 por mês, e gasta cerca de R$ 1.800,00 por mês com escola, supermercado, plano de saúde, etc. Uma pesquisa recente mostrou que uma pessoa com esse perfil tem seu salário bruto tributado em 13,3% e paga 31,5% de tributos sobre o valor dos produtos e serviços que consome. Nesse caso, o percentual total do salário mensal gasto com tributos é de cerca de',
  '40 %.',
  '41 %.',
  '45 %.',
  '36 %.',
  'D',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Porcentagem',
  'Tributo sobre salário: 13,3% de R$2.500 = R$332,50. Tributo sobre consumo: 31,5% de R$1.800 = R$567,00. Total de tributos: R$332,50 + R$567,00 = R$899,50. Percentual do salário: R$899,50 / R$2.500 = 35,98% ≈ 36%.',
  '{"A": "40% seria incorreto pois a soma dos percentuais não equivale a 40% do salário.", "B": "41% não corresponde ao cálculo correto.", "C": "45% superestima o valor dos tributos."}'::jsonb,
  'Erro comum é somar os percentuais (13,3% + 31,5%) diretamente, sem calcular sobre as bases corretas.',
  'Para calcular o percentual total de tributos sobre o salário, aplica-se cada alíquota sobre sua respectiva base (salário e consumo) e divide o total de tributos pelo salário bruto.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2013) Para repor o teor de sódio no corpo humano, o indivíduo deve ingerir aproximadamente 500 mg de sódio por dia. Considere que determinado refrigerante de 350 ml contém 35 mg de sódio. Ingerindo-se 1.500 ml desse refrigerante em um dia, qual é a porcentagem de sódio consumida em relação às necessidades diárias?',
  '45%.',
  '60%.',
  '15%.',
  '30%.',
  'D',
  'exatas',
  'easy',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Porcentagem',
  'Em 350 ml há 35 mg de sódio. Em 1.500 ml há (35 × 1500) / 350 = 150 mg de sódio. Porcentagem em relação à necessidade diária: (150 / 500) × 100 = 30%.',
  '{"A": "45% não corresponde ao cálculo correto da proporção.", "B": "60% superestima a quantidade de sódio ingerida.", "C": "15% subestima a quantidade, possível erro de dividir por 1000 em vez de 500."}'::jsonb,
  'Confundir a quantidade de sódio por ml e não calcular proporcionalmente para 1.500 ml.',
  'Regra de três simples para encontrar a quantidade de sódio em 1.500 ml e depois calcular o percentual em relação à necessidade diária de 500 mg.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2013) Um automóvel foi anunciado com um financiamento "taxa zero" por R$ 24.000,00 (vinte e quatro mil reais), que poderiam ser pagos em doze parcelas iguais e sem entrada. Para efetivar a compra parcelada, no entanto, o consumidor precisaria pagar R$ 720,00 (setecentos e vinte reais) para cobrir despesas de cadastro. Dessa forma, em relação ao valor anunciado, o comprador pagará um acréscimo',
  'inferior a 2,5%.',
  'entre 2,5% e 3,5%.',
  'entre 3,5% e 4,5%.',
  'superior a 4,5%.',
  'B',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Porcentagem',
  'Acréscimo percentual = (720 / 24000) × 100 = 3%. Como 3% está entre 2,5% e 3,5%, a resposta é a alternativa B.',
  '{"A": "inferior a 2,5% subestima o acréscimo.", "C": "entre 3,5% e 4,5% superestima o acréscimo.", "D": "superior a 4,5% está muito acima do valor real de 3%."}'::jsonb,
  'Calcular o percentual em relação à parcela mensal em vez do valor total anunciado.',
  'Percentual de acréscimo = (valor extra / valor total anunciado) × 100.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2014) Um investidor dispõe de R$ 200,00 por mês para adquirir o maior número possível de ações de certa empresa. No primeiro mês, o preço de cada ação era R$ 9,00. No segundo mês houve uma desvalorização e esse preço caiu para R$ 7,00. No terceiro mês, com o preço unitário das ações a R$ 8,00, o investidor resolveu vender o total de ações que possuía. Sabendo que só é permitida a negociação de um número inteiro de ações, podemos concluir que com a compra e venda de ações o investidor teve',
  'lucro de R$ 6,00.',
  'nem lucro nem prejuízo.',
  'prejuízo de R$ 6,00.',
  'lucro de R$ 6,50.',
  'A',
  'exatas',
  'hard',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Razão e proporção',
  'Mês 1: R$200/R$9 = 22 ações (gasto R$198). Mês 2: R$200/R$7 = 28 ações (gasto R$196). Total: 50 ações, gasto total = R$394. Venda: 50 × R$8 = R$400. Lucro = R$400 - R$394 = R$6,00.',
  '{"B": "Não há empate pois o total investido (R$394) difere do valor de venda (R$400).", "C": "Prejuízo de R$6 seria se o valor de venda fosse menor que o investido.", "D": "R$6,50 não corresponde ao cálculo correto."}'::jsonb,
  'Esquecer que só são compradas ações inteiras, perdendo parte do dinheiro disponível em cada mês.',
  'Divisão inteira para determinar o número de ações compradas em cada mês; cálculo do lucro/prejuízo comparando gasto total com receita de venda.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2014) A razão entre a idade de Pedro e a de seu pai é igual a 2/9. Se a soma das duas idades é igual a 55 anos, então Pedro tem',
  '12 anos.',
  '13 anos.',
  '10 anos.',
  '15 anos.',
  'C',
  'exatas',
  'easy',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Razão e proporção',
  'Seja P a idade de Pedro e F a do pai. P/F = 2/9 e P + F = 55. Logo P = 2k e F = 9k, então 11k = 55, k = 5. Pedro tem 2×5 = 10 anos.',
  '{"A": "12 anos não satisfaz a condição da razão 2/9 com soma 55.", "B": "13 anos também não satisfaz as condições.", "D": "15 anos não satisfaz a razão 2/9."}'::jsonb,
  'Confundir a razão e tentar resolver sem usar a proporcionalidade correta.',
  'Se a razão entre duas grandezas é a/b, elas podem ser escritas como ak e bk. A soma fornece o valor de k.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2015) Uma compra no valor de 1.000 reais será paga com uma entrada de 600 reais e uma mensalidade de 420 reais. A taxa de juros aplicada na mensalidade é igual a',
  '2 %.',
  '5 %.',
  '8 %.',
  '10 %.',
  'B',
  'exatas',
  'medium',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Porcentagem',
  'Saldo após entrada: R$1.000 - R$600 = R$400. A mensalidade é R$420, portanto os juros são R$420 - R$400 = R$20. Taxa de juros = (20/400) × 100 = 5%.',
  '{"A": "2% resultaria em juros de R$8, não R$20.", "C": "8% resultaria em juros de R$32.", "D": "10% resultaria em juros de R$40."}'::jsonb,
  'Calcular a taxa sobre o valor total (R$1.000) em vez do saldo devedor (R$400).',
  'A taxa de juros é calculada sobre o saldo devedor (valor da compra menos a entrada), comparando com o valor da mensalidade.',
  NULL
);

INSERT INTO public.questions (
  question, alternative_a, alternative_b, alternative_c, alternative_d,
  correct_answer, area, nivel, texto_base, dados_complementares,
  alternative_e, vestibular, subject, topic, explanation,
  wrong_options_explanation, common_trap, theory_summary, theory_link
) VALUES (
  '(2014) Seja x real tal que cosx = tanx. O valor de senx é',
  '(√3 − 1)/2',
  '(1 − √3)/2',
  '(√5 − 1)/2',
  '(1 − √5)/2',
  'C',
  'exatas',
  'hard',
  NULL,
  NULL,
  NULL,
  NULL,
  'Matemática',
  'Trigonometria',
  'cosx = tanx = senx/cosx. Logo cos²x = senx. Como cos²x = 1 - sen²x, temos 1 - sen²x = senx, ou seja sen²x + senx - 1 = 0. Resolvendo: senx = (-1 + √5)/2 = (√5 - 1)/2 (tomando a raiz positiva válida no domínio).',
  '{"A": "(√3-1)/2 não satisfaz a equação sen²x + senx - 1 = 0.", "B": "(1-√3)/2 é negativo e não corresponde a uma solução válida para cosx = tanx no contexto.", "D": "(1-√5)/2 é negativo e não é solução válida."}'::jsonb,
  'Esquecer de usar a identidade cos²x = 1 - sen²x para transformar a equação em uma equação do 2º grau em senx.',
  'cosx = tanx implica cos²x = senx. Usando a identidade fundamental sen²x + cos²x = 1, substitui-se cos²x = senx e resolve-se a equação quadrática resultante.',
  NULL
);
```

---

**Questões descartadas:**

- **Q1 (Razão/proporção):** descartada por conter gráfico de barras no enunciado.
- **Q5 (Razão/proporção):** descartada por conter gráfico de pizza (figura de oferta de energia).
- **Q8 (Razão/proporção):** descartada por conter tabela com valores nutricionais.
- **Q1 (Trigonometria):** descartada por conter figura/ilustração da decolagem do avião.