# Carteira de clientes de e-commerce (Olist)

Análise de 99 mil pedidos reais de um marketplace brasileiro. A pergunta: quais clientes estão deixando de comprar, e onde a empresa deveria concentrar a retenção?

O projeto usa PostgreSQL no Docker, nove consultas SQL comentadas e um notebook em Python com os gráficos.

[Painel para celular, com análise e previsão](https://mbenchimol28.github.io/analise-clientes-olist-sql/)

![Nota média por prazo de entrega](reports/figuras/4-entrega-vs-nota.png)

## Contexto

Trabalhei com carteira de clientes em vendas B2B, acompanhando quem parava de comprar para agir antes de perder a conta. Este projeto repete essa lógica com dados públicos, em escala de e-commerce.

## Dados

- **Fonte:** [Brazilian E-Commerce Public Dataset by Olist](https://github.com/olist/work-at-olist-data), também disponível no [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Licença CC BY-NC-SA 4.0.
- **Período:** set/2016 a out/2018. As análises mensais usam jan/2017 a ago/2018, que são os meses com volume completo.
- **Tamanho:** 99.441 pedidos, 112.650 itens, 96.096 clientes únicos, 3.095 vendedores e 99.224 avaliações.
- A própria Olist anonimizou os dados. Nenhuma informação pessoal está publicada aqui.

## Principais achados

1. 97% dos clientes compraram uma única vez. De 93.358 clientes com pedido entregue, só 2.800 voltaram. Em nenhuma coorte de 2017 a recompra em 12 meses passou de 3,3%.
2. Atrasos derrubam a nota. Pedidos entregues no prazo ou antes têm nota média de 4,31. Com 4 a 10 dias de atraso, a nota cai para 1,97, e 71% das avaliações são de 1 ou 2 estrelas. Acima de 10 dias de atraso, esse índice sobe para 79%.
3. A primeira entrega atrasada também reduz a volta do cliente. Quem teve a primeira compra atrasada voltou a comprar em 3,2% dos casos, contra 4,1% de quem recebeu no prazo, uma queda de 22% na recompra.
4. O atraso se concentra no Norte e no Nordeste. Em Alagoas, 23,9% dos pedidos chegam atrasados, e a entrega leva 24,5 dias em média. Em São Paulo, são 5,9% e 8,7 dias. Esses estados também têm o maior ticket médio (R$ 237 em AL e R$ 267 na PB, contra R$ 142 em SP).
5. Há R$ 4,2 milhões em clientes de alto valor que sumiram. O segmento RFM "Alto valor sumido" reúne 14,8% dos clientes e 27,5% do faturamento, com última compra há 443 dias em média.

## Recomendações

- Prometer prazos mais realistas fora do Sudeste custa pouco e protege a nota. A nota já cai com poucos dias de atraso: entre 1 e 3 dias de atraso, a média é 3,29.
- Avisar o cliente antes do atraso é a ação de retenção mais barata. O contato proativo funciona melhor quando o pedido estoura o prazo, sobretudo na primeira compra.
- Uma campanha de reativação para "Alto valor sumido" e "Precisam de atenção" faz sentido, porque esses dois segmentos somam 45% do faturamento histórico.
- Vendedores de móveis de escritório merecem revisão: 22,7% das avaliações da categoria são de 1 ou 2 estrelas, a pior taxa entre as categorias com 500 ou mais pedidos.

## Estrutura do repositório

| Pasta | Conteúdo |
|---|---|
| `docker-compose.yml` | PostgreSQL 16 que cria o banco e carrega os CSVs na primeira subida |
| `db/` | `01_schema.sql` (9 tabelas, com chaves primárias e estrangeiras) e `02_load.sql` (COPY e índices) |
| `sql/` | 9 consultas comentadas: faturamento, estados, recompra, RFM, coorte, entrega × nota, categorias, atraso por estado e atraso × recompra |
| `notebooks/analise.ipynb` | Lê o Postgres, roda as consultas e gera os gráficos |
| `reports/figuras/` | Gráficos usados neste README |
| `src/baixar_dados.py` | Baixa os CSVs públicos |

Técnicas de SQL usadas: CTEs, `JOIN` entre 5 tabelas, funções de janela (`ntile`, `lag`, `row_number`, `sum() OVER ()`), `FILTER`, `CASE`, uma view (`rfm_clientes`) e `UNION ALL`.

### Modelo de dados

```
customers ─┐
           └─< orders ─┬─< order_items >── products ── category_translation
                       │         └──────── sellers
                       ├─< order_payments
                       └─< order_reviews
geolocation (CEP → latitude/longitude, sem chave)
```

Atenção ao identificador: `customer_id` muda a cada pedido. A pessoa é identificada por `customer_unique_id`. Se a recompra for contada pelo `customer_id`, o resultado sai zerado.

## Gráficos

| | |
|---|---|
| ![Faturamento](reports/figuras/1-faturamento-mensal.png) | ![RFM](reports/figuras/2-segmentos-rfm.png) |
| ![Coorte](reports/figuras/3-coorte.png) | ![Atraso por estado](reports/figuras/5-atraso-por-estado.png) |

## Como rodar

É preciso ter Docker e Python 3.11 ou superior.

Defina `OLIST_DB_PASSWORD` com uma senha forte no mesmo terminal em que vai rodar o Compose e iniciar o Jupyter. No PowerShell 7, use `$env:OLIST_DB_PASSWORD = Read-Host -MaskInput 'Senha do PostgreSQL'`. Em Bash, use `read -rs OLIST_DB_PASSWORD && export OLIST_DB_PASSWORD`.

```bash
python src/baixar_dados.py          # baixa cerca de 125 MB para data/raw/
docker volume create olist_pg_data # só para a primeira instalação
docker compose up -d                # cria e carrega o banco (1 a 2 minutos na primeira vez)
docker exec -i olist-db psql -U olist -d olist < sql/04_rfm.sql   # executa uma consulta

python -m venv .venv
.venv\Scripts\activate              # Linux/Mac: source .venv/bin/activate
pip install -r requirements.txt
jupyter notebook notebooks/analise.ipynb
```

O banco escuta apenas em `localhost:5433`. O usuário e o nome do banco são `olist`. `docker compose stop` preserva os dados. Os CSVs de inicialização são carregados somente quando o volume está vazio.

Se já existir um contêiner `olist-db`, faça um backup antes de migrar. Identifique o volume montado em `/var/lib/postgresql/data` e restaure o backup no volume novo ou configure `OLIST_DATA_VOLUME` com o nome exato do volume existente antes de recriar o contêiner. Em um banco já inicializado, altere a senha do usuário no PostgreSQL e atualize `OLIST_DB_PASSWORD` com o mesmo valor. A variável de ambiente define a senha apenas na inicialização de um volume vazio.

## Próximos passos

- Painel em Power BI ligado ao Postgres, com visão geral, segmentos RFM, entregas e satisfação.
- Modelo para prever a nota a partir do prazo prometido, do frete e da distância entre vendedor e cliente.
- Cruzar a geolocalização dos CEPs para medir a distância entre vendedor e cliente.

## Ferramentas

PostgreSQL 16, Docker, SQL, Python (pandas, SQLAlchemy, matplotlib) e Jupyter.

## Licença

O código está sob a [licença MIT](LICENSE). Os dados são da Olist e seguem a licença CC BY-NC-SA 4.0, que proíbe uso comercial e exige compartilhar sob a mesma licença.
