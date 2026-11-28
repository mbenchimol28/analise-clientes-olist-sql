# Carteira de clientes de e-commerce (Olist)

Análise de 99 mil pedidos reais de um marketplace brasileiro para responder: **quais clientes estão deixando de comprar, e onde a empresa deveria focar a retenção?**

PostgreSQL no Docker, 9 consultas SQL comentadas e um notebook em Python com os gráficos.

![Nota média por prazo de entrega](reports/figuras/4-entrega-vs-nota.png)

## Por que essa pergunta

Trabalhei anos com carteira de clientes em vendas B2B: acompanhar quem parou de comprar e agir antes de perder a conta. Aqui faço o mesmo com dados públicos, em escala de e-commerce.

## Dados

- **Fonte:** [Brazilian E-Commerce Public Dataset by Olist](https://github.com/olist/work-at-olist-data) (também no [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)). Licença CC BY-NC-SA 4.0.
- **Período:** set/2016 a out/2018. As análises mensais usam jan/2017 a ago/2018, os meses com volume completo.
- **Tamanho:** 99.441 pedidos, 112.650 itens, 96.096 clientes únicos, 3.095 vendedores, 99.224 avaliações.
- Os dados são anonimizados pela própria Olist. Nada pessoal é publicado aqui.

## Principais achados

1. **97% dos clientes compraram uma única vez.** De 93.358 clientes com pedido entregue, só 2.800 voltaram. Em nenhuma coorte de 2017 a recompra em 12 meses passou de 3,3%. O negócio vive de cliente novo.
2. **Atraso na entrega derruba a nota.** Pedidos entregues antes do prazo têm nota média 4,31. Com 4 a 10 dias de atraso, a nota cai para 1,97, e 71% das avaliações são 1 ou 2 estrelas. Acima de 10 dias, 79%.
3. **E a primeira entrega atrasada reduz a volta do cliente.** Quem teve a primeira compra atrasada voltou a comprar em 3,2% dos casos, contra 4,1% de quem recebeu no prazo: 22% menos recompra.
4. **O atraso está concentrado no Norte e no Nordeste.** Em Alagoas, 23,9% dos pedidos chegam atrasados e a entrega leva 24,5 dias em média. Em São Paulo são 5,9% e 8,7 dias. Esses estados têm o maior ticket médio (R$ 237 em AL, R$ 267 na PB, contra R$ 142 em SP).
5. **Há R$ 4,2 milhões em clientes de alto valor que sumiram.** O segmento RFM "Alto valor sumido" tem 14,7% dos clientes e 27,5% do faturamento, com última compra há 443 dias em média.

## O que eu recomendaria

- **Prazo antes de desconto:** prometer prazos mais realistas fora do Sudeste custa pouco e protege a nota. O dano começa já no 1º dia de atraso (nota 3,29).
- **Avisar antes de atrasar:** a ação mais barata de retenção é contato proativo quando o pedido estoura o prazo, principalmente na primeira compra.
- **Campanha de reativação para "Alto valor sumido"** e "Precisam de atenção", que somam 45% do faturamento histórico.
- **Revisar vendedores de móveis de escritório:** 22,7% das avaliações dessa categoria são 1 ou 2 estrelas, a pior entre as categorias com 500+ pedidos.

## O que tem aqui

| Pasta | Conteúdo |
|---|---|
| `docker-compose.yml` | PostgreSQL 16 que cria o banco e carrega os CSVs sozinho na primeira subida |
| `db/` | `01_schema.sql` (9 tabelas, chaves primárias e estrangeiras) e `02_load.sql` (COPY e índices) |
| `sql/` | 9 consultas comentadas: faturamento, estados, recompra, RFM, coorte, entrega × nota, categorias, atraso por estado, atraso × recompra |
| `notebooks/analise.ipynb` | Lê o Postgres, roda as consultas e gera os gráficos |
| `reports/figuras/` | Gráficos usados neste README |
| `src/baixar_dados.py` | Baixa os CSVs públicos |

**Técnicas de SQL usadas:** CTEs, `JOIN` entre 5 tabelas, funções de janela (`ntile`, `lag`, `row_number`, `sum() OVER ()`), `FILTER`, `CASE`, view (`rfm_clientes`) e `UNION ALL`.

### Modelo de dados

```
customers ─┐
           └─< orders ─┬─< order_items >── products ── category_translation
                       │         └──────── sellers
                       ├─< order_payments
                       └─< order_reviews
geolocation (CEP → latitude/longitude, sem chave)
```

Um detalhe que muda o resultado: `customer_id` é diferente a cada pedido. A pessoa é o `customer_unique_id`. Contar recompra pelo `customer_id` daria 0%.

## Gráficos

| | |
|---|---|
| ![Faturamento](reports/figuras/1-faturamento-mensal.png) | ![RFM](reports/figuras/2-segmentos-rfm.png) |
| ![Coorte](reports/figuras/3-coorte.png) | ![Atraso por estado](reports/figuras/5-atraso-por-estado.png) |

## Como rodar

Precisa de Docker e Python 3.11+.

```bash
python src/baixar_dados.py          # ~125 MB em data/raw/
docker compose up -d                # cria e carrega o banco (1 a 2 minutos na primeira vez)
docker exec -i olist-db psql -U olist -d olist < sql/04_rfm.sql   # rodar uma consulta

python -m venv .venv
.venv\Scripts\activate              # Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt
jupyter notebook notebooks/analise.ipynb
```

O banco escuta só em `localhost:5433` (usuário, senha e banco: `olist`).

## Próximos passos

- Painel em Power BI ligado ao Postgres (visão geral, segmentos RFM, entregas e satisfação).
- Modelo para prever a nota a partir do prazo prometido, do frete e da distância entre vendedor e cliente.
- Cruzar a geolocalização dos CEPs para medir a distância vendedor → cliente.

## Ferramentas

PostgreSQL 16 · Docker · SQL · Python (pandas, SQLAlchemy, matplotlib) · Jupyter
