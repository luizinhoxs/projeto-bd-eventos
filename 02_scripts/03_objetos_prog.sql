-- Projeto Final de Banco de Dados - Plataforma de Eventos e Ingressos
-- Integrantes: Miguel Almeida Lima Santos (RGM 11261505618) e Luiz Gustavo Santos de Souza (RGM 11261105356)
-- Script 03 - Functions, Views, Procedures e Triggers

USE plataforma_eventos;


-- ============================ FUNCTIONS ============================

-- taxa da plataforma: 10% até R$ 200,00 e 8% acima disso
DELIMITER //
CREATE FUNCTION fn_calcular_taxa_servico(p_valor_base DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_valor_base <= 200.00 THEN
        RETURN ROUND(p_valor_base * 0.10, 2);
    ELSE
        RETURN ROUND(p_valor_base * 0.08, 2);
    END IF;
END//
DELIMITER ;

-- porcentagem de lugares ocupados do evento (só conta pedido Pago)
DELIMITER //
CREATE FUNCTION fn_lotacao_percentual_evento(p_id_evento INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_capacidade INT;
    DECLARE v_vendidos INT;

    SELECT le.capacidade_maxima INTO v_capacidade
    FROM Evento e
    JOIN Local_Evento le ON le.id_local = e.id_local
    WHERE e.id_evento = p_id_evento;

    SELECT COALESCE(SUM(ip.quantidade), 0) INTO v_vendidos
    FROM Item_Pedido ip
    JOIN Lote l ON l.id_lote = ip.id_lote
    JOIN Pedido p ON p.id_pedido = ip.id_pedido
    WHERE l.id_evento = p_id_evento
    AND p.status = 'Pago';

    RETURN ROUND(v_vendidos * 100 / v_capacidade, 2);
END//
DELIMITER ;


-- ============================== VIEWS ==============================

-- resumo financeiro por evento (só pedidos pagos)
-- receita líquida = receita bruta - taxa da plataforma
-- como um pedido pode ter ingresso de mais de um evento, a taxa do pedido
-- é dividida conforme o valor de cada item (subtotal / valor_total do pedido)
CREATE VIEW vw_resumo_financeiro_eventos AS
SELECT
    e.id_evento,
    e.titulo AS evento,
    o.nome AS organizador,
    SUM(ip.quantidade) AS total_ingressos_vendidos,
    SUM(ip.quantidade * ip.preco_unitario) AS receita_bruta,
    ROUND(SUM(ip.quantidade * ip.preco_unitario)
        - SUM(ip.quantidade * ip.preco_unitario * pe.taxa_servico / pe.valor_total), 2) AS receita_liquida
FROM Evento e
JOIN Organizador o ON o.id_organizador = e.id_organizador
JOIN Lote l ON l.id_evento = e.id_evento
JOIN Item_Pedido ip ON ip.id_lote = l.id_lote
JOIN Pedido pe ON pe.id_pedido = ip.id_pedido
WHERE pe.status = 'Pago'
GROUP BY e.id_evento, e.titulo, o.nome;

-- ingressos de cada participante (tipo a tela "Meus ingressos")
CREATE VIEW vw_detalhe_ingressos_participante AS
SELECT
    pa.id_participante,
    pa.nome AS participante,
    pa.cpf,
    pe.id_pedido,
    pe.status AS status_pedido,
    e.titulo AS evento,
    e.data_inicio,
    le.nome AS local_evento,
    l.nome AS lote,
    ip.quantidade,
    ip.preco_unitario,
    ip.quantidade * ip.preco_unitario AS subtotal
FROM Participante pa
JOIN Pedido pe ON pe.id_participante = pa.id_participante
JOIN Item_Pedido ip ON ip.id_pedido = pe.id_pedido
JOIN Lote l ON l.id_lote = ip.id_lote
JOIN Evento e ON e.id_evento = l.id_evento
JOIN Local_Evento le ON le.id_local = e.id_local;


-- =========================== PROCEDURES ============================

-- registra um item no pedido
-- confere: quantidade, pedido Pendente, lote existe, evento ativo, prazo de venda e estoque
-- a baixa do estoque quem faz é a trigger trg_atualizar_estoque_apos_venda
DELIMITER //
CREATE PROCEDURE sp_registrar_item_pedido(
    IN p_id_pedido INT,
    IN p_id_lote INT,
    IN p_quantidade INT
)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_status_evento VARCHAR(20);
    DECLARE v_disponivel INT;
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_inicio_venda DATETIME;
    DECLARE v_fim_venda DATETIME;
    DECLARE v_repetido INT;
    DECLARE v_total DECIMAL(10,2);

    START TRANSACTION;

    SELECT status INTO v_status
    FROM Pedido
    WHERE id_pedido = p_id_pedido
    FOR UPDATE;

    SELECT l.qtd_disponivel, l.preco_unitario, l.data_inicio_venda, l.data_fim_venda, e.status
    INTO v_disponivel, v_preco, v_inicio_venda, v_fim_venda, v_status_evento
    FROM Lote l
    JOIN Evento e ON e.id_evento = l.id_evento
    WHERE l.id_lote = p_id_lote
    FOR UPDATE;

    SELECT COUNT(*) INTO v_repetido
    FROM Item_Pedido
    WHERE id_pedido = p_id_pedido AND id_lote = p_id_lote;

    IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade precisa ser maior que zero.';
    ELSEIF v_status IS NULL OR v_status <> 'Pendente' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido não encontrado ou não está Pendente.';
    ELSEIF v_disponivel IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lote não encontrado.';
    ELSEIF v_status_evento IN ('Cancelado', 'Encerrado') THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Evento cancelado ou encerrado.';
    ELSEIF NOW() < v_inicio_venda OR NOW() > v_fim_venda THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lote fora do prazo de venda.';
    ELSEIF v_disponivel < p_quantidade THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantidade indisponível no lote.';
    ELSEIF v_repetido > 0 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Esse lote já está no pedido.';
    ELSE
        INSERT INTO Item_Pedido (id_pedido, id_lote, quantidade, preco_unitario)
        VALUES (p_id_pedido, p_id_lote, p_quantidade, v_preco);

        -- recalcula o total do pedido e a taxa
        SELECT SUM(quantidade * preco_unitario) INTO v_total
        FROM Item_Pedido
        WHERE id_pedido = p_id_pedido;

        UPDATE Pedido
        SET valor_total = v_total,
            taxa_servico = fn_calcular_taxa_servico(v_total)
        WHERE id_pedido = p_id_pedido;

        COMMIT;
    END IF;
END//
DELIMITER ;

-- cancela o pedido e devolve os ingressos para os lotes
DELIMITER //
CREATE PROCEDURE sp_cancelar_pedido(IN p_id_pedido INT)
BEGIN
    DECLARE v_status VARCHAR(20);

    START TRANSACTION;

    SELECT status INTO v_status
    FROM Pedido
    WHERE id_pedido = p_id_pedido
    FOR UPDATE;

    IF v_status IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pedido não encontrado.';
    ELSEIF v_status IN ('Cancelado', 'Estornado') THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Esse pedido já foi cancelado.';
    ELSE
        -- devolve a quantidade de cada item para o lote dele
        UPDATE Lote l
        JOIN Item_Pedido ip ON ip.id_lote = l.id_lote
        SET l.qtd_disponivel = l.qtd_disponivel + ip.quantidade
        WHERE ip.id_pedido = p_id_pedido;

        UPDATE Pedido
        SET status = 'Cancelado'
        WHERE id_pedido = p_id_pedido;

        COMMIT;
    END IF;
END//
DELIMITER ;


-- ============================= TRIGGERS ============================

-- depois de vender um item, tira a quantidade do lote
DELIMITER //
CREATE TRIGGER trg_atualizar_estoque_apos_venda
AFTER INSERT ON Item_Pedido
FOR EACH ROW
BEGIN
    UPDATE Lote
    SET qtd_disponivel = qtd_disponivel - NEW.quantidade
    WHERE id_lote = NEW.id_lote;
END//
DELIMITER ;

-- quando o preço de um lote muda, grava o antes e o depois no log
DELIMITER //
CREATE TRIGGER trg_auditoria_preco_lote
AFTER UPDATE ON Lote
FOR EACH ROW
BEGIN
    IF OLD.preco_unitario <> NEW.preco_unitario THEN
        INSERT INTO Log_Alteracao_Preco (id_lote, preco_antigo, preco_novo, usuario, data_alteracao)
        VALUES (NEW.id_lote, OLD.preco_unitario, NEW.preco_unitario, USER(), NOW());
    END IF;
END//
DELIMITER ;

-- não deixa criar lote que passe da capacidade do local do evento
DELIMITER //
CREATE TRIGGER trg_validar_capacidade_lote
BEFORE INSERT ON Lote
FOR EACH ROW
BEGIN
    DECLARE v_capacidade INT;
    DECLARE v_soma_lotes INT;

    SELECT le.capacidade_maxima INTO v_capacidade
    FROM Evento e
    JOIN Local_Evento le ON le.id_local = e.id_local
    WHERE e.id_evento = NEW.id_evento;

    SELECT COALESCE(SUM(qtd_total), 0) INTO v_soma_lotes
    FROM Lote
    WHERE id_evento = NEW.id_evento;

    IF v_soma_lotes + NEW.qtd_total > v_capacidade THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A soma dos lotes passa da capacidade do local.';
    END IF;
END//
DELIMITER ;
