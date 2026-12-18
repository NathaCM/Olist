# 📦 Olist E-commerce: Vendas, Logística e Satisfação do Cliente

> Análise ponta a ponta do dataset público de e-commerce brasileiro da Olist: da ingestão dos dados brutos em **SQLite**, passando por consultas analíticas em **SQL**, e **dashboard interativo em Power BI** que conecta desempenho de vendas, atrasos de entrega e satisfação do cliente.

---

## 🎯 Contexto e objetivo

A Olist é um marketplace brasileiro que conecta pequenos lojistas a grandes canais de venda. O dataset público cobre **~100 mil pedidos entre 2016 e 2018**, com informações de clientes, vendedores, produtos, pagamentos, avaliações e geolocalização.

**Objetivo:** transformar dados transacionais brutos em informação acionável, respondendo como o negócio **cresce**, onde a **logística falha** e como isso impacta a **satisfação do cliente**.

---

## ❓ Perguntas de negócio

| # | Pergunta | Onde é respondida |
|---|----------|-------------------|
| 1 | Qual foi a evolução mensal de pedidos entregues e de faturamento? | `analise.sql`, `vendas.sql` → página *Visão Geral Vendas* |
| 2 | Qual o crescimento (variação %) de faturamento mês a mês? | `vendas.sql` |
| 3 | Qual a proporção de pedidos entregues com atraso e quais estados concentram o problema? | `Logistica_estados.csv` → página *Logística e Satisfação* |
| 4 | Como se distribuem as notas de avaliação dos clientes? | `avaliacoes_clientes.csv` |
| 5 | O atraso na entrega está associado a notas mais baixas? | `atraso_por_nota.csv` |

---

### 🔎 Insights

- **Crescimento acelerado em 2017 e estabilização em 2018.** O faturamento mensal saiu de ~R$ 127 mil (jan/2017) para patamares acima de R$ 1 mi a partir de jan/2018, com estabilidade relativa ao longo do ano.
- **Sazonalidade clara em novembro/2017**, com salto expressivo de pedidos e queda em dezembro.
- **A logística é um problema regional.** Os maiores percentuais de atraso estão em **AL (23,9%)**, **MA (19,7%)**, **PI (16,0%)**, **CE (15,3%)** e **SE (15,2%)**, contra **SP (5,9%)** e **MG (5,6%)**. Embora **SP** concentre o maior volume absoluto de atrasos, o risco *proporcional* está no Nordeste.
- **Atraso e satisfação andam juntos.** Entre os pedidos atrasados, quem deu **nota 1** esperou em média **12,7 dias** além do prazo; quem deu **nota 5**, **5,0 dias**. O atraso médio cai de forma monotônica conforme a nota sobe (12,67 → 10,08 → 7,90 → 6,42 → 5,00).
- **Atenção:** a análise indica associação, **não causalidade**; outros fatores (qualidade do produto, vendedor) não foram controlados.

---

## 🗂 Dados

**Fonte:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)


## 📁 Estrutura do repositório

```
.
├── data/                          # CSVs brutos da Olist (entrada do importador)
│   ├── olist_*_dataset.csv
│   └── product_category_name_translation.csv
├── database/
│   └── olist.db                   # Banco SQLite gerado
├── sql/
│   ├── analise.sql                # Pedidos entregues por mês (com calendário completo)
│   └── vendas.sql                # Faturamento e variação % mês a mês
|   └──satisfacao.sql
|   └──logistica.sql
├── outputs/                       # Tabelas analíticas consumidas pelo Power BI
│   ├── vendas_mensais.csv
│   ├── Logistica_estados.csv
│   ├── avaliacoes_clientes.csv
│   ├── atraso_por_nota.csv
│   └── media_atrasos.csv
├── dashboard/
│   └── Dashboard_Vendas_e_Satisfação.pbix
├── importar_dados.py              # Ingestão CSV → SQLite
└── README.md

```


## 🧠 Metodologia e decisões técnicas


### Pedidos entregues por mês (`analise.sql`)

- **CTE recursiva** gera um calendário contínuo do primeiro ao último mês do dataset.
- `LEFT JOIN` com os pedidos entregues garante que **meses sem vendas apareçam com valor 0**, em vez de sumirem da série temporal (o que distorceria gráficos de linha e médias).

### Crescimento mês a mês (`vendas.sql`)

- Filtro `order_status = 'delivered'` para considerar apenas receita efetivamente realizada.
- `COUNT(DISTINCT order_id)` evita dupla contagem de pedidos com múltiplos itens.
- Faturamento = `price + freight_value`.
- `LAG() OVER (ORDER BY ...)` traz o valor do mês anterior; a variação percentual usa `NULLIF(..., 0)` para **evitar divisão por zero**.

### Definição de atraso

Pedido **atrasado** é aquele cuja data de entrega ao cliente (`order_delivered_customer_date`) é posterior à data estimada (`order_estimated_delivery_date`). O atraso é medido em dias.

---

## 📈 Dashboard Power BI

O arquivo `Dashboard_Vendas_e_Satisfação.pbix` possui duas páginas:

### 1️⃣ Visão Geral Vendas
- Gráfico de linha do **faturamento mensal** (hierarquia Ano → Mês).
- Gráfico de colunas de **pedidos entregues por mês**.
- Cartões com KPIs consolidados.
- **Segmentação (slicer)** por ano e mês.

### 2️⃣ Logística e Satisfação
- Cartões com o **volume e o atraso médio** de entregas.
- Gráfico de colunas do **% de atraso por estado**.
- Gráfico de colunas da **distribuição de notas** de avaliação.
- Gráfico de colunas do **atraso médio (dias) por nota**.

> 📸 *Sugestão: adicione capturas de tela em `docs/img/` e referencie-as aqui:*
> `![Visão Geral Vendas](docs/img/pagina_vendas.png)`
> `![Logística e Satisfação](docs/img/pagina_logistica.png)`

---

## ⚠️ Limitações e pontos de atenção

- **Cobertura temporal incompleta nas pontas:** a série tem apenas 1 pedido em set/2016, 265 em out/2016, 1 em dez/2016 e **zero em nov/2016**; os meses finais (**set e out/2018**) também aparecem zerados. Isso reflete a **cobertura do dataset**, não ausência de demanda, e deve ser considerado ao interpretar tendências (a variação % dos primeiros meses é pouco representativa).
- **Variação percentual instável em bases pequenas:** meses iniciais têm volume muito baixo, gerando variações extremas.
- **Associação ≠ causalidade:** a relação entre atraso e nota baixa não isola outros fatores (qualidade, descrição do produto, vendedor).
- **Viés de resposta:** nem todo pedido possui avaliação, e clientes insatisfeitos tendem a avaliar mais.
- **Tipagem:** o importador grava tudo como `TEXT`. Em SQLite isso funciona para as consultas atuais, mas recomenda-se `CAST` explícito para cálculos numéricos e de data em novas análises.
- **Arredondamento:** `vendas.sql` arredonda itens e frete antes de somar; pequenas diferenças em relação aos totais do CSV analítico são esperadas.
- **Reprodutibilidade das tabelas de logística e satisfação:** os CSVs `Logistica_estados`, `avaliacoes_clientes`, `atraso_por_nota` e `media_atrasos` são resultados de consultas que devem ser versionadas em `sql/` para fechar o ciclo de reprodutibilidade.

---



## 🛠 Stack e competências demonstradas

| Área | Ferramentas / Técnicas |
|------|------------------------|
| SQL avançado | CTEs, CTEs recursivas, `LEFT/INNER JOIN`, `LAG()`, `NULLIF`, `strftime`, agregações |
| BI e visualização | Power BI, modelagem, KPIs, segmentação, storytelling |
| Análise de negócio | Crescimento MoM, logística, satisfação do cliente (CSAT) |
| Boas práticas | Tratamento de nulos e divisão por zero, documentação, reprodutibilidade |

---

## 👤 Autor

**Nathã Carneiro Morais**
Analista de Dados

[![LinkedIn]([https://img.shields.io/badge/LinkedIn-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/seu-usuario](https://www.linkedin.com/in/nath%C3%A3carneiromorais/))
[![GitHub](https://img.shields.io/badge/GitHub-181717?logo=github&logoColor=white)]([https://github.com/seu-usuario](https://github.com/NathaCM))

---

## 📄 Licença e créditos

Dados públicos disponibilizados pela **Olist** no Kaggle sob licença **CC BY-NC-SA 4.0**. Este projeto tem finalidade educacional e de portfólio.
