# Plataforma de Gestão de Eventos e Ingressos

Projeto Prático Final de Banco de Dados (Prof. Felipe Camargo): banco de dados de uma plataforma de venda de ingressos, parecida com o Sympla, com organizadores, locais, eventos, lotes, participantes, pedidos, pagamentos e log de alteração de preço.

## Integrantes do Grupo

- Miguel Almeida Lima Santos (RGM: 11261505618)
- Luiz Gustavo Santos de Souza (RGM: 11261105356)

## Ambiente Utilizado

- SGBD: MySQL Server 8.4 LTS (testado na 8.4.13). O CHECK só funciona a partir da 8.0.16.
- Ferramenta: MySQL Workbench 8.0.47, para rodar os scripts e para a engenharia reversa do modelo físico.
- Modelagem: draw.io (DER conceitual e modelo lógico) e MySQL Workbench (modelo físico, gerado por engenharia reversa).

## Estrutura de Pastas

```
projeto-bd-eventos/
├── README.md
├── 01_modelagem/
│   ├── 01_mer_descricao.pdf
│   ├── 02_der_conceitual.png
│   ├── 03_modelo_logico.png
│   ├── 04_modelo_fisico.png
│   └── engenharia_reversa.mwb
├── 02_scripts/
│   ├── 01_ddl_estrutura.sql
│   ├── 02_dml_carga.sql
│   ├── 03_objetos_prog.sql
│   ├── 04_dql_consultas.sql
│   └── 05_dtl_testes.sql
└── 03_evidencias/
    └── documentacao_projeto.pdf
```

## Ordem de Execução dos Scripts

1. Executar `01_ddl_estrutura.sql` para criar o schema e as tabelas.
2. Executar `02_dml_carga.sql` para popular os dados iniciais.
3. Executar `03_objetos_prog.sql` para compilar Views, Functions, Procedures e Triggers.
4. Executar `04_dql_consultas.sql` para visualizar os relatórios analíticos.
5. Executar `05_dtl_testes.sql` para testar as transações, as procedures e as triggers. Ele roda uma vez, logo depois dos outros, com o banco recém-criado, porque os pedidos de teste usam os ids 18, 19 e 20. Para rodar de novo, é só começar outra vez pelo 01. A parte 8 desse script dá erro de propósito (testes das regras), então nela é para rodar um comando de cada vez.

Observação: a procedure de venda usa a data atual (NOW()). Os lotes 16 e 23, usados na parte 3 do script 05, vendem até 05/02/2027 e 30/01/2027. Depois dessas datas a venda dá 'Lote fora do prazo de venda' e os testes seguintes não batem com os resultados da documentação.

## Objetos Criados

- **Functions:** `fn_calcular_taxa_servico` (10% até R$ 200,00 e 8% acima) e `fn_lotacao_percentual_evento` (porcentagem de lugares vendidos do evento).
- **Views:** `vw_resumo_financeiro_eventos` (ingressos vendidos, receita bruta e líquida por evento) e `vw_detalhe_ingressos_participante` (ingressos de cada participante).
- **Procedures:** `sp_registrar_item_pedido` (confere prazo e estoque antes de vender) e `sp_cancelar_pedido` (cancela e devolve os ingressos para o lote).
- **Triggers:** `trg_atualizar_estoque_apos_venda` (baixa o estoque depois de cada venda), `trg_auditoria_preco_lote` (grava o log quando o preço muda) e `trg_validar_capacidade_lote` (não deixa os lotes passarem da capacidade do local).

## Justificativa dos Índices Criados

- `idx_evento_status_data`: criado nas colunas `(status, data_inicio)` da tabela `Evento` para acelerar a busca dos próximos eventos (consulta 4), que filtra os eventos com status Agendado e data a partir de hoje.
- `idx_pagamento_data`: criado na coluna `data_confirmacao` da tabela `Pagamento` para acelerar o relatório de quanto entrou em um período (consulta 5).
- `idx_pedido_status`: criado na coluna `status` da tabela `Pedido`, porque as consultas 1 e 3, a view financeira e a function de lotação só olham os pedidos com status Pago.

## Documentação

A explicação completa do projeto (MER, DER, modelos e todos os scripts, com os resultados) está em `03_evidencias/documentacao_projeto.pdf`.
