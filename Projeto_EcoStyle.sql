CREATE DATABASE EcoStyle;

USE EcoStyle;

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    data_cadastro DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE fornecedores (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj VARCHAR(18) NOT NULL UNIQUE,
    material_fornecido VARCHAR(120) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(120)
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL,
    id_fornecedor INT NOT NULL,

    CONSTRAINT fk_produto_fornecedor
    FOREIGN KEY (id_fornecedor)
    REFERENCES fornecedores(id_fornecedor)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    data_pedido DATE NOT NULL DEFAULT (CURRENT_DATE),
    status_pedido VARCHAR(30) NOT NULL,
    total DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_pedido_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_pedido
    FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

    CONSTRAINT fk_item_produto
    FOREIGN KEY (id_produto)
    REFERENCES produtos(id_produto)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE entregas (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    data_envio DATE,
    data_entrega DATE,
    transportadora VARCHAR(100) NOT NULL,
    status_entrega VARCHAR(30) NOT NULL,
    carbono_neutro BOOLEAN DEFAULT TRUE,

    CONSTRAINT fk_entrega_pedido
    FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE devolucoes (
    id_devolucao INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    data_solicitacao DATE NOT NULL,
    motivo VARCHAR(200) NOT NULL,
    status_devolucao VARCHAR(30) NOT NULL,

    CONSTRAINT fk_devolucao_pedido
    FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

ALTER TABLE clientes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE fornecedores
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE produtos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE pedidos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE itens_pedido
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE entregas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE devolucoes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- CLIENTES

INSERT INTO clientes (nome,email,cpf,telefone,data_cadastro)
VALUES
('Ana Souza','ana@email.com','123.456.789-00','(11)99999-1111','2026-07-01'),
('Carlos Lima','carlos@email.com','987.654.321-00','(11)98888-2222','2026-07-02');

-- FORNECEDORES

INSERT INTO fornecedores
(razao_social,cnpj,material_fornecido,telefone,email)
VALUES
('EcoTec Tecidos','12.345.678/0001-90','Algodão Orgânico','(11)97777-3333','contato@ecotec.com'),
('Recicla Fashion','98.765.432/0001-10','Poliéster Reciclado','(11)96666-4444','vendas@recicla.com');

-- PRODUTOS

INSERT INTO produtos
(nome,descricao,preco,estoque,id_fornecedor)
VALUES
('Camiseta Ecológica','100% algodão orgânico',89.90,50,1),
('Calça Sustentável','Produzida com tecido reciclado',159.90,30,2);

-- PEDIDOS

INSERT INTO pedidos
(id_cliente,data_pedido,status_pedido,total)
VALUES
(1,'2026-07-03','Pago',249.80),
(2,'2026-07-04','Em Transporte',89.90);

-- ITENS DO PEDIDO

INSERT INTO itens_pedido
(id_pedido,id_produto,quantidade,preco_unitario,subtotal)
VALUES
(1,1,1,89.90,89.90),
(1,2,1,159.90,159.90),
(2,1,1,89.90,89.90);

-- ENTREGAS

INSERT INTO entregas
(id_pedido,data_envio,data_entrega,transportadora,status_entrega,carbono_neutro)
VALUES
(1,'2026-07-04','2026-07-06','Correios','Entregue',TRUE),
(2,'2026-07-05',NULL,'Jadlog','Em Transporte',TRUE);

-- DEVOLUÇÕES

INSERT INTO devolucoes
(id_pedido,data_solicitacao,motivo,status_devolucao)
VALUES
(1,'2026-07-07','Tamanho incorreto','Em análise');

-- Procedure_Verificar Cliente
DELIMITER $$

CREATE PROCEDURE sp_cliente_existe(IN p_email VARCHAR(120))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM clientes
    WHERE email = p_email;

    IF total > 0 THEN
        SELECT 'Cliente já cadastrado.' AS Mensagem;
    ELSE
        SELECT 'Cliente disponível para cadastro.' AS Mensagem;
    END IF;

END $$

DELIMITER ;

-- Procedure_Verificar Fornecedor
DELIMITER $$

CREATE PROCEDURE sp_fornecedor_material(IN p_material VARCHAR(120))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM fornecedores
    WHERE material_fornecido = p_material;

    IF total > 0 THEN
        SELECT 'Fornecedor encontrado.' AS Resultado;
    ELSE
        SELECT 'Nenhum fornecedor encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Estoque
DELIMITER $$

CREATE PROCEDURE sp_produto_estoque(IN p_id INT)
BEGIN

    DECLARE qtd INT;

    SELECT estoque
    INTO qtd
    FROM produtos
    WHERE id_produto = p_id;

    IF qtd > 0 THEN
        SELECT 'Produto disponível em estoque.' AS Resultado;
    ELSE
        SELECT 'Produto indisponível.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Dados do Pedido
DELIMITER $$

CREATE PROCEDURE sp_pedido_cliente(IN p_pedido INT)
BEGIN

    SELECT
        p.id_pedido,
        c.nome,
        p.status_pedido,
        p.total
    FROM pedidos p
    INNER JOIN clientes c
        ON c.id_cliente = p.id_cliente
    WHERE p.id_pedido = p_pedido;

END $$

DELIMITER ;

-- Procedure Itens do Pedido
DELIMITER $$

CREATE PROCEDURE sp_itens_pedido(IN p_pedido INT)
BEGIN

    SELECT
        pr.nome,
        i.quantidade,
        i.preco_unitario,
        i.subtotal
    FROM itens_pedido i
    INNER JOIN produtos pr
        ON pr.id_produto = i.id_produto
    WHERE i.id_pedido = p_pedido;

END $$

DELIMITER ;

-- Procedure Status Da Entrega
DELIMITER $$

CREATE PROCEDURE sp_status_entrega(IN p_entrega INT)
BEGIN

    DECLARE situacao VARCHAR(30);

    SELECT status_entrega
    INTO situacao
    FROM entregas
    WHERE id_entrega = p_entrega;

    IF situacao = 'Entregue' THEN
        SELECT 'Entrega concluída.' AS Resultado;
    ELSE
        SELECT 'Entrega em andamento.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Status de Devolução
DELIMITER $$

CREATE PROCEDURE sp_devolucao(IN p_devolucao INT)
BEGIN

    DECLARE situacao VARCHAR(30);

    SELECT status_devolucao
    INTO situacao
    FROM devolucoes
    WHERE id_devolucao = p_devolucao;

    IF situacao = 'Em análise' THEN
        SELECT 'Devolução em análise.' AS Resultado;
    ELSE
        SELECT 'Devolução finalizada.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Testes Das Stored Procedures

CALL sp_cliente_existe('ana@email.com');

CALL sp_fornecedor_material('Algodão Orgânico');

CALL sp_produto_estoque(1);

CALL sp_pedido_cliente(1);

CALL sp_itens_pedido(1);

CALL sp_status_entrega(1);

CALL sp_devolucao(1);

-- Consultas para Verificar os Dados

SELECT * FROM clientes;

SELECT * FROM fornecedores;

SELECT * FROM produtos;

SELECT * FROM pedidos;

SELECT * FROM itens_pedido;

SELECT * FROM entregas;

SELECT * FROM devolucoes;