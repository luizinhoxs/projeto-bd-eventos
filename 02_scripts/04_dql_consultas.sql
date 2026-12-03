-- Projeto Final de Banco de Dados - Plataforma de Eventos e Ingressos
-- Integrantes: Miguel Almeida Lima Santos (RGM 11261505618) e Luiz Gustavo Santos de Souza (RGM 11261105356)
-- Script 04 - DQL: consultas

USE plataforma_eventos;


-- CONSULTA 1 - INNER JOIN com mais de 3 tabelas
-- Vendas confirmadas: quem comprou, qual evento, qual lote e como pagou
SELECT
    pe.id_pedido,
    pa.nome AS participante,
    e.titulo AS evento,
    l.nome AS lote,
    ip.quantidade,
    ip.quantidade * ip.preco_unitario AS subtotal,
    pg.metodo
FROM Pedido pe
INNER JOIN Participante pa ON pa.id_participante = pe.id_participante
INNER JOIN Item_Pedido ip ON ip.id_pedido = pe.id_pedido
INNER JOIN Lote l ON l.id_lote = ip.id_lote
INNER JOIN Evento e ON e.id_evento = l.id_evento
INNER JOIN Pagamento pg ON pg.id_pedido = pe.id_pedido
WHERE pe.status = 'Pago'
ORDER BY pe.id_pedido;


-- CONSULTA 2 - LEFT JOIN
-- Participantes que nunca fizeram nenhum pedido
SELECT pa.id_participante, pa.nome, pa.email
FROM Participante pa
LEFT JOIN Pedido pe ON pe.id_participante = pa.id_participante
WHERE pe.id_pedido IS NULL;


-- CONSULTA 3 - COUNT, SUM e AVG com GROUP BY
-- Vendas por categoria de evento (só pedidos pagos)
SELECT
    c.nome AS categoria,
    COUNT(*) AS qtd_itens,
    SUM(ip.quantidade) AS ingressos_vendidos,
    SUM(ip.quantidade * ip.preco_unitario) AS receita,
    ROUND(AVG(ip.preco_unitario), 2) AS preco_medio
FROM Categoria c
INNER JOIN Evento e ON e.id_categoria = c.id_categoria
INNER JOIN Lote l ON l.id_evento = e.id_evento
INNER JOIN Item_Pedido ip ON ip.id_lote = l.id_lote
INNER JOIN Pedido pe ON pe.id_pedido = ip.id_pedido
WHERE pe.status = 'Pago'
GROUP BY c.nome
ORDER BY receita DESC;


-- CONSULTA 4 - ORDER BY + filtro de data + function
-- Próximos eventos com a lotação, do mais cheio para o mais vazio
SELECT
    e.titulo,
    e.data_inicio,
    le.nome AS local_evento,
    fn_lotacao_percentual_evento(e.id_evento) AS lotacao
FROM Evento e
INNER JOIN Local_Evento le ON le.id_local = e.id_local
WHERE e.status = 'Agendado'
AND e.data_inicio >= NOW()
ORDER BY lotacao DESC, e.data_inicio;


-- CONSULTA 5 - quanto entrou por método de pagamento no 2º semestre de 2026
SELECT
    pg.metodo,
    COUNT(*) AS qtd_pagamentos,
    SUM(pg.valor_liquidado) AS total_recebido,
    SUM(pe.taxa_servico) AS total_taxas
FROM Pagamento pg
INNER JOIN Pedido pe ON pe.id_pedido = pg.id_pedido
WHERE pe.status = 'Pago'
AND pg.data_confirmacao BETWEEN '2026-07-01' AND '2026-12-31 23:59:59'
GROUP BY pg.metodo
ORDER BY total_recebido DESC;
