-- Projeto Final de Banco de Dados - Plataforma de Eventos e Ingressos
-- Integrantes: Miguel Almeida Lima Santos (RGM 11261505618) e Luiz Gustavo Santos de Souza (RGM 11261105356)
-- Script 05 - DTL (transações) e testes
-- Rodar depois dos scripts 01 a 04, com o banco recém-criado
-- (os pedidos novos usam os ids 18, 19 e 20).
-- A PARTE 8 dá erro de propósito, então lá é para rodar um comando de cada vez.

USE plataforma_eventos;

-- o Workbench vem com o "safe update" ligado e ele pode barrar
-- o UPDATE com JOIN da sp_cancelar_pedido
SET SQL_SAFE_UPDATES = 0;


-- PARTE 1 - VIEWS
SELECT * FROM vw_resumo_financeiro_eventos;

-- ingressos do participante 1 (Lucas, que tem 2 pedidos)
SELECT * FROM vw_detalhe_ingressos_participante
WHERE id_participante = 1;


-- PARTE 2 - FUNCTIONS
-- 150 -> 15.00 (10%) | 500 -> 40.00 (8%)
SELECT fn_calcular_taxa_servico(150.00) AS taxa_150,
       fn_calcular_taxa_servico(500.00) AS taxa_500;

SELECT titulo, fn_lotacao_percentual_evento(id_evento) AS lotacao
FROM Evento;


-- PARTE 3 - VENDA PELA PROCEDURE (a trigger baixa o estoque)
-- pedido novo (18) para o Vinícius (participante 15)
INSERT INTO Pedido (id_pedido, id_participante) VALUES (18, 15);

-- antes: lote 16 = 199 e lote 23 = 3000
SELECT id_lote, nome, qtd_disponivel FROM Lote WHERE id_lote IN (16, 23);

CALL sp_registrar_item_pedido(18, 16, 2);
CALL sp_registrar_item_pedido(18, 23, 1);

-- depois: lote 16 = 197 e lote 23 = 2999
SELECT id_lote, nome, qtd_disponivel FROM Lote WHERE id_lote IN (16, 23);

-- total = 2 x 120 + 1 x 140 = 380.00 e taxa de 8% = 30.40
SELECT * FROM Pedido WHERE id_pedido = 18;


-- PARTE 4 - TRANSAÇÃO COM COMMIT (confirmando o pagamento do pedido)
START TRANSACTION;

INSERT INTO Pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado)
VALUES (18, 'PIX', NOW(), 380.00);

UPDATE Pedido
SET status = 'Pago'
WHERE id_pedido = 18;

COMMIT;

SELECT * FROM Pagamento WHERE id_pedido = 18;

-- a lotação do Workshop MySQL 8 (evento 8) foi de 0.33 para 1.00
SELECT fn_lotacao_percentual_evento(8) AS lotacao_workshop;


-- PARTE 5 - TRANSAÇÃO COM ROLLBACK
-- antes: lote 23 = 2999
START TRANSACTION;

INSERT INTO Pedido (id_pedido, id_participante) VALUES (19, 16);

INSERT INTO Item_Pedido (id_pedido, id_lote, quantidade, preco_unitario)
VALUES (19, 23, 3, 140.00);

-- dentro da transação a trigger já baixou: 2996
SELECT id_lote, qtd_disponivel FROM Lote WHERE id_lote = 23;

ROLLBACK;

-- depois do ROLLBACK voltou para 2999 e o pedido 19 não existe mais
SELECT id_lote, qtd_disponivel FROM Lote WHERE id_lote = 23;
SELECT * FROM Pedido WHERE id_pedido = 19;


-- PARTE 6 - CANCELAMENTO PELA PROCEDURE
-- pedido 11 (Pendente) tem 4 ingressos do lote 21. Antes: 1996
SELECT id_lote, qtd_disponivel FROM Lote WHERE id_lote = 21;

CALL sp_cancelar_pedido(11);

-- depois: lote 21 = 2000 e o pedido 11 fica Cancelado
SELECT id_lote, qtd_disponivel FROM Lote WHERE id_lote = 21;
SELECT id_pedido, status FROM Pedido WHERE id_pedido = 11;


-- PARTE 7 - TRIGGER DE AUDITORIA DE PREÇO
-- o lote 16 passa de 120.00 para 135.00
UPDATE Lote
SET preco_unitario = 135.00
WHERE id_lote = 16;

SELECT * FROM Log_Alteracao_Preco;

-- o item que o Vinícius comprou na parte 3 continua com 120.00
SELECT * FROM Item_Pedido WHERE id_pedido = 18;


-- PARTE 8 - TESTES DE ERRO (rodar um de cada vez)
-- primeiro cria um pedido vazio (20) para os testes
INSERT INTO Pedido (id_pedido, id_participante) VALUES (20, 16);

-- 8.1 lote fora do prazo (lote 11: a venda acabou em 31/10/2026)
-- erro: Lote fora do prazo de venda.
CALL sp_registrar_item_pedido(20, 11, 1);

-- 8.2 mais ingressos do que tem no lote (o lote 17 tem 100)
-- erro: Quantidade indisponível no lote.
CALL sp_registrar_item_pedido(20, 17, 150);

-- 8.3 cancelar de novo um pedido que já está cancelado
-- erro: Esse pedido já foi cancelado.
CALL sp_cancelar_pedido(13);

-- 8.4 lote que passa da capacidade do local (o evento 8 já tem 300 de 300)
-- erro: A soma dos lotes passa da capacidade do local.
INSERT INTO Lote (id_evento, nome, preco_unitario, qtd_total, qtd_disponivel, data_inicio_venda, data_fim_venda)
VALUES (8, 'Lote Extra', 100.00, 10, 10, '2026-12-01 00:00:00', '2027-02-05 23:59:59');

-- 8.5 preço negativo (CHECK)
-- erro: Check constraint ... is violated.
UPDATE Lote
SET preco_unitario = -10.00
WHERE id_lote = 16;

-- 8.6 apagar evento que tem lotes (chave estrangeira)
-- erro 1451: Cannot delete or update a parent row
DELETE FROM Evento
WHERE id_evento = 1;
