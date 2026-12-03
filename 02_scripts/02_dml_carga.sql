-- Projeto Final de Banco de Dados - Plataforma de Eventos e Ingressos
-- Integrantes: Miguel Almeida Lima Santos (RGM 11261505618) e Luiz Gustavo Santos de Souza (RGM 11261105356)
-- Script 02 - DML: carga de dados de teste

-- OBS: esse script roda antes do 03, então as triggers ainda não existem.
-- Por isso a qtd_disponivel dos lotes e o valor_total/taxa_servico dos pedidos
-- já entram calculados certinho:
--   qtd_disponivel = qtd_total - ingressos dos pedidos Pendentes e Pagos
--   taxa_servico = 10% até R$ 200,00 e 8% acima

USE plataforma_eventos;

INSERT INTO Categoria (nome) VALUES
('Show'),
('Workshop'),
('Palestra'),
('Esporte'),
('Teatro'),
('Festival'),
('Exposição');

INSERT INTO Organizador (nome, tipo_pessoa, documento, email, telefone, data_cadastro) VALUES
('Alto Tietê Produções Culturais Ltda', 'PJ', '12.345.678/0001-95', 'contato@altotieteproducoes.com.br', '(11) 4799-2000', '2025-11-10'),
('Clube de Tecnologia Mogi', 'PJ', '98.765.432/0001-98', 'eventos@clubetecmogi.org.br', '(11) 4726-8100', '2026-01-15'),
('Rafaela Moura', 'PF', '314.159.265-90', 'rafaela.moura.dados@gmail.com', '(11) 98123-4567', '2026-03-02'),
('Liga Esportiva do Alto Tietê', 'PJ', '45.612.378/0001-84', 'secretaria@ligaaltotiete.com.br', '(11) 4748-3300', '2026-02-20'),
('Paulo Henrique Lacerda', 'PF', '271.828.182-05', 'paulohlacerda.standup@gmail.com', '(11) 97456-1122', '2026-06-11'),
('Vila Paulista Artes Cênicas Ltda', 'PJ', '32.165.498/0001-39', 'producao@vilapaulistaartes.com.br', '(11) 3255-7788', '2026-04-08'),
('Expo Games Brasil Ltda', 'PJ', '74.185.296/0001-07', 'comercial@expogamesbrasil.com.br', '(11) 2295-4040', '2026-05-19');

INSERT INTO Local_Evento (nome, logradouro, numero, complemento, bairro, cidade, uf, cep, capacidade_maxima) VALUES
('Auditório Campus Mogi', 'Av. Universitária', '1500', 'Bloco 1', 'Centro Cívico', 'Mogi das Cruzes', 'SP', '08780-000', 300),
('Arena Alto Tietê', 'Av. Francisco Rodrigues Filho', '3000', NULL, 'Vila Mogilar', 'Mogi das Cruzes', 'SP', '08773-380', 5000),
('Teatro Vila Paulista', 'Rua Augusta', '1200', NULL, 'Consolação', 'São Paulo', 'SP', '01304-001', 800),
('Centro de Convenções Paulista', 'Av. Paulista', '2000', 'Térreo', 'Bela Vista', 'São Paulo', 'SP', '01310-200', 1200),
('Espaço Expo Leste', 'Av. Aricanduva', '5500', 'Pavilhão B', 'Vila Matilde', 'São Paulo', 'SP', '03527-000', 1500),
('Parque Municipal Alto Tietê', 'Av. Japão', '800', NULL, 'Vila Oliveira', 'Mogi das Cruzes', 'SP', '08780-120', 2000),
('Ginásio Poliesportivo Alto Tietê', 'Rua Benjamin Constant', '450', NULL, 'Centro', 'Suzano', 'SP', '08674-010', 2500);

INSERT INTO Evento (titulo, descricao, data_inicio, data_fim, status, id_organizador, id_local, id_categoria) VALUES
('Workshop de SQL do Zero ao Avançado', 'Workshop prático de SQL com MySQL: modelagem, JOINs, views e procedures.', '2026-08-15 09:00:00', '2026-08-15 17:00:00', 'Encerrado', 2, 1, 2),   -- 1
('Festival Alto Tietê de Música', 'Dois dias de shows com bandas independentes da região do Alto Tietê.', '2026-09-12 14:00:00', '2026-09-13 23:00:00', 'Encerrado', 1, 2, 6),   -- 2
('Corrida Noturna Mogi 10K', 'Corrida de rua noturna de 10 km com kit atleta e medalha de participação.', '2026-10-18 19:00:00', '2026-10-18 22:00:00', 'Encerrado', 4, 6, 4),   -- 3
('Palestra: Carreira em Tecnologia e IA', 'Bate-papo sobre mercado de trabalho, estágio e uso de IA no dia a dia do desenvolvedor.', '2026-11-05 19:00:00', '2026-11-05 21:30:00', 'Encerrado', 2, 1, 3),   -- 4
('Exposição Interativa de Games Retrô', 'Exposição com consoles clássicos liberados para jogar, campeonatos e loja de colecionáveis.', '2026-11-20 10:00:00', '2026-12-20 20:00:00', 'Em Andamento', 7, 5, 7),   -- 5
('Show Rock Nacional - Turnê Estrada', 'Show de encerramento de turnê com abertura de bandas locais.', '2026-12-12 21:00:00', '2026-12-13 01:00:00', 'Agendado', 1, 2, 1),   -- 6
('Stand-up: Noite da Risada', 'Noite de stand-up comedy com três humoristas convidados.', '2026-12-19 20:00:00', '2026-12-19 22:00:00', 'Agendado', 5, 3, 5),   -- 7
('Workshop de Banco de Dados com MySQL 8', 'Imersão de um dia em MySQL 8: índices, transações, procedures e triggers.', '2027-02-06 08:30:00', '2027-02-06 17:30:00', 'Agendado', 3, 1, 2),   -- 8
('Summit de Engenharia de Software 2027', 'Dois dias de palestras sobre arquitetura, DevOps, dados e carreira.', '2027-03-20 08:00:00', '2027-03-21 18:00:00', 'Agendado', 2, 4, 3),   -- 9
('Final do Campeonato Regional de Futsal', 'Final do campeonato regional entre as duas melhores equipes da temporada.', '2027-01-23 15:00:00', '2027-01-23 19:00:00', 'Agendado', 4, 7, 4),   -- 10
('Festival de Verão Alto Tietê', 'Festival de verão com DJs e bandas, área de alimentação e open bar no setor VIP.', '2027-01-30 16:00:00', '2027-01-31 02:00:00', 'Agendado', 1, 2, 6),   -- 11
('Peça: Memórias de Um Bairro', 'Espetáculo teatral sobre a história de um bairro paulistano. Cancelado pela produção.', '2026-12-05 20:00:00', '2026-12-05 22:00:00', 'Cancelado', 6, 3, 5),   -- 12
('Hackathon Alto Tietê 2027', 'Maratona de programação de 30 horas com desafios propostos por empresas da região.', '2027-04-10 09:00:00', '2027-04-11 18:00:00', 'Agendado', 2, 1, 2);   -- 13

-- a soma dos lotes de cada evento não passa da capacidade do local
INSERT INTO Lote (id_evento, nome, preco_unitario, qtd_total, qtd_disponivel, data_inicio_venda, data_fim_venda) VALUES
(1, 'Inscrição Geral', 80.00, 150, 149, '2026-06-01 00:00:00', '2026-08-14 23:59:59'),   -- 1
(1, 'Meia-Entrada Estudante', 40.00, 100, 98, '2026-06-01 00:00:00', '2026-08-14 23:59:59'),   -- 2
(2, '1º Lote Pista', 120.00, 2000, 1998, '2026-05-01 00:00:00', '2026-06-30 23:59:59'),   -- 3
(2, '2º Lote Pista', 150.00, 1500, 1497, '2026-07-01 00:00:00', '2026-09-12 12:00:00'),   -- 4
(2, 'VIP', 350.00, 500, 499, '2026-05-01 00:00:00', '2026-09-12 12:00:00'),   -- 5
(3, 'Inscrição Atleta', 95.00, 1500, 1499, '2026-07-01 00:00:00', '2026-10-10 23:59:59'),   -- 6
(4, 'Entrada Gratuita', 0.00, 200, 199, '2026-10-01 00:00:00', '2026-11-05 18:00:00'),   -- 7
(4, 'Kit Networking', 30.00, 50, 49, '2026-10-01 00:00:00', '2026-11-05 18:00:00'),   -- 8
(5, 'Inteira', 60.00, 800, 798, '2026-10-01 00:00:00', '2026-12-20 18:00:00'),   -- 9
(5, 'Meia-Entrada', 30.00, 400, 397, '2026-10-01 00:00:00', '2026-12-20 18:00:00'),   -- 10
(6, '1º Lote Pista', 180.00, 2500, 2498, '2026-09-01 00:00:00', '2026-10-31 23:59:59'),   -- 11
(6, 'Pista Premium', 280.00, 1500, 1500, '2026-09-01 00:00:00', '2026-12-12 18:00:00'),   -- 12
(6, 'Camarote VIP', 480.00, 600, 599, '2026-09-01 00:00:00', '2026-12-12 18:00:00'),   -- 13
(7, 'Plateia', 90.00, 500, 498, '2026-10-15 00:00:00', '2026-12-19 18:00:00'),   -- 14
(7, 'Meia-Entrada', 45.00, 250, 248, '2026-10-15 00:00:00', '2026-12-19 18:00:00'),   -- 15
(8, 'Inscrição', 120.00, 200, 199, '2026-11-01 00:00:00', '2027-02-05 23:59:59'),   -- 16
(8, 'Estudante', 60.00, 100, 100, '2026-11-01 00:00:00', '2027-02-05 23:59:59'),   -- 17
(9, '1º Lote', 250.00, 400, 399, '2026-10-01 00:00:00', '2026-12-31 23:59:59'),   -- 18
(9, '2º Lote', 320.00, 500, 500, '2027-01-01 00:00:00', '2027-03-19 23:59:59'),   -- 19
(9, 'Estudante', 150.00, 200, 199, '2026-10-01 00:00:00', '2027-03-19 23:59:59'),   -- 20
(10, 'Arquibancada', 25.00, 2000, 1996, '2026-11-10 00:00:00', '2027-01-23 14:00:00'),   -- 21
(10, 'Meia-Entrada', 12.50, 400, 398, '2026-11-10 00:00:00', '2027-01-23 14:00:00'),   -- 22
(11, 'Pista', 140.00, 3000, 3000, '2026-11-01 00:00:00', '2027-01-30 15:00:00'),   -- 23
(11, 'Open Bar VIP', 390.00, 800, 798, '2026-11-01 00:00:00', '2027-01-30 15:00:00'),   -- 24
(12, 'Plateia', 70.00, 600, 600, '2026-09-15 00:00:00', '2026-12-05 18:00:00'),   -- 25
(13, 'Inscrição por Equipe', 50.00, 200, 200, '2026-11-20 00:00:00', '2027-04-09 23:59:59'),   -- 26
(13, 'Cortesia Mentores', 0.00, 20, 20, '2026-11-20 00:00:00', '2027-04-09 23:59:59');   -- 27

-- o 17 é uma conta de teste que vai ser apagada lá embaixo
INSERT INTO Participante (nome, cpf, email, telefone, data_cadastro) VALUES
('Lucas Andrade', '104.332.181-00', 'lucas.andrade@email.com', '(11) 97912-1520', '2026-03-14'),
('Juliana Pereira', '013.389.083-08', 'juliana.pereira@email.com', '(11) 99928-7873', '2026-03-20'),
('Rafael Oliveira', '379.402.654-31', 'rafael.oliveira@email.com', '(11) 93547-4527', '2026-04-02'),
('Camila Ferreira', '511.615.594-34', 'camila.ferreira@email.com', '(11) 91711-8527', '2026-04-18'),
('Gabriel Martins', '816.184.959-50', 'gabriel.martins@email.com', '(11) 94150-2139', '2026-05-05'),
('Larissa Rocha', '034.131.647-40', 'larissa.rocha@email.com', '(11) 96977-3664', '2026-05-27'),
('Thiago Carvalho', '553.419.283-69', 'thiago.carvalho@email.com', '(11) 93677-8573', '2026-06-09'),
('Beatriz Gomes', '648.350.305-91', 'beatriz.gomes@email.com', '(11) 97572-5386', '2026-06-21'),
('Felipe Nascimento', '139.537.672-75', 'felipe.nascimento@email.com', '(11) 95339-3287', '2026-07-03'),
('Amanda Ribeiro', '388.496.965-07', 'amanda.ribeiro@email.com', '(11) 94593-3266', '2026-07-19'),
('Pedro Henrique Costa', '871.012.269-90', 'pedro.costa@email.com', '(11) 92040-7304', '2026-08-08'),
('Isabela Mendes', '697.848.018-50', 'isabela.mendes@email.com', '(11) 95371-6573', '2026-08-30'),
('Matheus Barbosa', '146.270.482-46', 'matheus.barbosa@email.com', '(11) 99317-2743', '2026-09-14'),
('Letícia Araújo', '489.325.288-70', 'leticia.araujo@email.com', '(11) 91009-6310', '2026-10-01'),
('Vinícius Teixeira', '701.543.039-84', 'vinicius.teixeira@email.com', '(11) 92290-2403', '2026-10-22'),
('Carolina Duarte', '718.227.824-30', 'carolina.duarte@email.com', '(11) 99645-7932', '2026-11-04'),
('Conta de Teste Plataforma', '383.465.787-50', 'teste.qa@plataformaeventos.com.br', '(11) 92982-5061', '2026-11-12');

INSERT INTO Pedido (id_participante, data_pedido, status, valor_total, taxa_servico) VALUES
(1, '2026-07-10 10:15:00', 'Pago', 80.00, 8.00),   -- 1
(2, '2026-07-22 19:40:00', 'Pago', 80.00, 8.00),   -- 2
(3, '2026-06-15 21:05:00', 'Pago', 590.00, 47.20),   -- 3
(4, '2026-08-03 14:20:00', 'Pago', 450.00, 36.00),   -- 4
(5, '2026-09-02 08:30:00', 'Pago', 95.00, 9.50),   -- 5
(6, '2026-10-20 12:00:00', 'Pago', 30.00, 3.00),   -- 6
(7, '2026-11-02 16:45:00', 'Pago', 150.00, 15.00),   -- 7
(8, '2026-10-16 20:10:00', 'Pago', 540.00, 43.20),   -- 8
(9, '2026-11-18 09:25:00', 'Pago', 480.00, 38.40),   -- 9
(10, '2026-11-08 11:00:00', 'Pago', 250.00, 20.00),   -- 10
(11, '2026-11-22 18:30:00', 'Pendente', 100.00, 10.00),   -- 11
(12, '2026-10-05 13:00:00', 'Estornado', 140.00, 14.00),   -- 12
(13, '2026-11-15 22:10:00', 'Cancelado', 280.00, 22.40),   -- 13
(14, '2026-11-20 10:05:00', 'Pago', 270.00, 21.60),   -- 14
(1, '2026-11-21 21:00:00', 'Pago', 780.00, 62.40),   -- 15
(2, '2026-11-23 08:50:00', 'Pendente', 90.00, 9.00),   -- 16
(3, '2026-11-19 15:30:00', 'Pago', 85.00, 8.50);   -- 17

INSERT INTO Item_Pedido (id_pedido, id_lote, quantidade, preco_unitario) VALUES
(1, 1, 1, 80.00),
(2, 2, 2, 40.00),
(3, 3, 2, 120.00),
(3, 5, 1, 350.00),
(4, 4, 3, 150.00),
(5, 6, 1, 95.00),
(6, 7, 1, 0.00),
(6, 8, 1, 30.00),
(7, 9, 2, 60.00),
(7, 10, 1, 30.00),
(8, 11, 2, 180.00),
(8, 14, 2, 90.00),
(9, 13, 1, 480.00),
(10, 18, 1, 250.00),
(11, 21, 4, 25.00),
(12, 25, 2, 70.00),
(13, 23, 2, 140.00),
(14, 16, 1, 120.00),
(14, 20, 1, 150.00),
(15, 24, 2, 390.00),
(16, 15, 2, 45.00),
(17, 10, 2, 30.00),
(17, 22, 2, 12.50);

-- só tem pagamento quem pagou (o pedido 12 foi pago e depois estornado)
INSERT INTO Pagamento (id_pedido, metodo, data_confirmacao, valor_liquidado) VALUES
(1, 'PIX', '2026-07-10 10:17:00', 80.00),
(2, 'Cartão de Crédito', '2026-07-22 19:41:00', 80.00),
(3, 'Cartão de Crédito', '2026-06-15 21:06:00', 590.00),
(4, 'PIX', '2026-08-03 14:22:00', 450.00),
(5, 'Boleto', '2026-09-04 11:00:00', 95.00),
(6, 'PIX', '2026-10-20 12:01:00', 30.00),
(7, 'PIX', '2026-11-02 16:46:00', 150.00),
(8, 'Cartão de Crédito', '2026-10-16 20:12:00', 540.00),
(9, 'PIX', '2026-11-18 09:26:00', 480.00),
(10, 'Boleto', '2026-11-10 09:00:00', 250.00),
(12, 'Cartão de Crédito', '2026-10-05 13:02:00', 140.00),
(14, 'PIX', '2026-11-20 10:06:00', 270.00),
(15, 'Cartão de Crédito', '2026-11-21 21:02:00', 780.00),
(17, 'PIX', '2026-11-19 15:31:00', 85.00);


-- UPDATES E DELETES

-- UPDATE 1: participante trocou de e-mail (o e-mail novo não é de ninguém, então o UNIQUE deixa)
UPDATE Participante
SET email = 'vinicius.teixeira.dev@email.com'
WHERE id_participante = 15;

-- UPDATE 2: as inscrições do Hackathon foram prorrogadas até a manhã do evento
UPDATE Lote
SET data_fim_venda = '2027-04-10 08:00:00'
WHERE id_lote = 26;

-- DELETE 1: apaga a conta de teste. Funciona porque ela não tem pedido
DELETE FROM Participante
WHERE id_participante = 17;

-- DELETE 2: apaga o lote "Cortesia Mentores". Funciona porque nenhum item usa ele
DELETE FROM Lote
WHERE id_lote = 27;

-- Esses dois o banco não deixa por causa das chaves estrangeiras
-- (estão comentados para o script não parar no erro):
-- DELETE FROM Evento WHERE id_evento = 2;
--     erro 1451: o evento 2 tem lotes ligados a ele
-- UPDATE Pedido SET id_participante = 999 WHERE id_pedido = 1;
--     erro 1452: não existe participante 999
