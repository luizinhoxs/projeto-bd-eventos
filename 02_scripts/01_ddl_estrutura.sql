-- Projeto Final de Banco de Dados - Plataforma de Eventos e Ingressos
-- Integrantes: Miguel Almeida Lima Santos (RGM 11261505618) e Luiz Gustavo Santos de Souza (RGM 11261105356)
-- Script 01 - DDL: criação do banco, das tabelas e dos índices

DROP DATABASE IF EXISTS plataforma_eventos;
CREATE DATABASE plataforma_eventos;
USE plataforma_eventos;

-- tipos de evento (Show, Workshop, Palestra...)
CREATE TABLE Categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) UNIQUE NOT NULL
);

-- quem cria os eventos: pessoa física (CPF) ou jurídica (CNPJ)
CREATE TABLE Organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    tipo_pessoa CHAR(2) NOT NULL CHECK (tipo_pessoa IN ('PF', 'PJ')),
    documento VARCHAR(18) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    data_cadastro DATE NOT NULL
);

-- onde o evento acontece
CREATE TABLE Local_Evento (
    id_local INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    logradouro VARCHAR(150) NOT NULL,
    numero VARCHAR(10) NOT NULL,
    complemento VARCHAR(50),
    bairro VARCHAR(80) NOT NULL,
    cidade VARCHAR(80) NOT NULL,
    uf CHAR(2) NOT NULL,
    cep VARCHAR(9) NOT NULL,
    capacidade_maxima INT NOT NULL CHECK (capacidade_maxima > 0)
);

CREATE TABLE Evento (
    id_evento INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    descricao TEXT,
    data_inicio DATETIME NOT NULL,
    data_fim DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Agendado'
        CHECK (status IN ('Agendado', 'Em Andamento', 'Encerrado', 'Cancelado')),
    id_organizador INT NOT NULL,
    id_local INT NOT NULL,
    id_categoria INT NOT NULL,
    FOREIGN KEY (id_organizador) REFERENCES Organizador(id_organizador),
    FOREIGN KEY (id_local) REFERENCES Local_Evento(id_local),
    FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria),
    CHECK (data_fim > data_inicio)
);

-- cada evento tem vários lotes (Pista, VIP, Meia...)
CREATE TABLE Lote (
    id_lote INT AUTO_INCREMENT PRIMARY KEY,
    id_evento INT NOT NULL,
    nome VARCHAR(60) NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL CHECK (preco_unitario >= 0),
    qtd_total INT NOT NULL CHECK (qtd_total > 0),
    qtd_disponivel INT NOT NULL CHECK (qtd_disponivel >= 0),
    data_inicio_venda DATETIME NOT NULL,
    data_fim_venda DATETIME NOT NULL,
    FOREIGN KEY (id_evento) REFERENCES Evento(id_evento),
    CHECK (data_fim_venda > data_inicio_venda)
);

CREATE TABLE Participante (
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    data_cadastro DATE NOT NULL
);

-- valor_total = soma dos itens / taxa_servico = taxa da plataforma
CREATE TABLE Pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_participante INT NOT NULL,
    data_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Pendente'
        CHECK (status IN ('Pendente', 'Pago', 'Cancelado', 'Estornado')),
    valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    taxa_servico DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (id_participante) REFERENCES Participante(id_participante)
);

-- tabela do N:N entre Pedido e Lote
-- a chave é o pedido + o lote, então o mesmo lote não repete no mesmo pedido
-- preco_unitario guarda o preço do dia da compra
CREATE TABLE Item_Pedido (
    id_pedido INT NOT NULL,
    id_lote INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (id_pedido, id_lote),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido),
    FOREIGN KEY (id_lote) REFERENCES Lote(id_lote)
);

-- 1 pedido pago tem 1 pagamento (por isso o UNIQUE no id_pedido)
CREATE TABLE Pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT UNIQUE NOT NULL,
    metodo VARCHAR(20) NOT NULL CHECK (metodo IN ('PIX', 'Cartão de Crédito', 'Boleto')),
    data_confirmacao DATETIME NOT NULL,
    valor_liquidado DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido)
);

-- preenchida sozinha pela trigger trg_auditoria_preco_lote
CREATE TABLE Log_Alteracao_Preco (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_lote INT NOT NULL,
    preco_antigo DECIMAL(10, 2) NOT NULL,
    preco_novo DECIMAL(10, 2) NOT NULL,
    usuario VARCHAR(100) NOT NULL,
    data_alteracao DATETIME NOT NULL,
    FOREIGN KEY (id_lote) REFERENCES Lote(id_lote)
);

-- ÍNDICES
-- consulta 4: busca eventos agendados a partir de hoje (status + data)
CREATE INDEX idx_evento_status_data ON Evento (status, data_inicio);

-- consulta 5: faturamento filtrando pela data do pagamento
CREATE INDEX idx_pagamento_data ON Pagamento (data_confirmacao);

-- consultas 1 e 3, a view financeira e a function de lotação filtram pedido 'Pago'
CREATE INDEX idx_pedido_status ON Pedido (status);
