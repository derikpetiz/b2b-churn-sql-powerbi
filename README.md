# Análise de Churn B2B com SQL e Power BI

> Projeto de portfólio construído com dados 100% sintéticos. Nenhum dado real de clientes ou de empresas foi utilizado.

## Visão geral

Este projeto analisa o churn de clientes B2B a partir de uma base sintética com **260 clientes** acompanhados ao longo de **18 meses**, nos segmentos **PME** e **Mid-Market**.

O objetivo é identificar onde o churn se concentra, quantificar o impacto financeiro em receita recorrente mensal (MRR) e apoiar a priorização de clientes em risco.

## Principais resultados (dados sintéticos)

| Indicador | Valor |
| --- | ---: |
| Clientes na base sintética | 260 |
| Período analisado | 18 meses |
| Taxa de churn — PME | 28,2% |
| MRR churnado | R$ 51.612 |
| MRR em risco | R$ 50.414 |

## O que foi construído

- **5 consultas SQL** de análise, cobrindo churn por segmento, evolução mensal, MRR churnado, retenção e clientes em risco;
- **Medidas DAX** no Power BI para taxa de churn, MRR, MRR churnado, MRR em risco e retenção;
- **Especificação de dashboard** no Power BI para acompanhar os indicadores por segmento e ao longo do tempo, com foco em PME e Mid-Market.

## Tecnologias

- SQL
- Power BI
- DAX

## Como interpretar

Os números acima descrevem apenas a base sintética criada para este estudo. Eles servem para demonstrar método, consultas e visualização — não representam o desempenho de nenhuma empresa real e não devem ser usados como referência de mercado.

## Limitações e próximos passos

- Por serem sintéticos, os dados não capturam toda a complexidade de uma operação real;
- Os arquivos do projeto (consultas SQL e modelo do Power BI) serão adicionados a este repositório;
- Próximas evoluções possíveis: análise de coortes mais detalhada, segmentação por tempo de casa e alertas de risco de churn.
