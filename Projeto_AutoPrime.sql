CREATE DATABASE AutoPrime;

USE AutoPrime;

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50),
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE fornecedores (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cnpj VARCHAR(18) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE veiculos (
    id_veiculo INT AUTO_INCREMENT PRIMARY KEY,
    modelo VARCHAR(100) NOT NULL,
    marca VARCHAR(50),
    ano INT,
    cor VARCHAR(30),
    preco DECIMAL(10,2),
    id_fornecedor INT NOT NULL,

    CONSTRAINT fk_veiculo_fornecedor
    FOREIGN KEY (id_fornecedor)
    REFERENCES fornecedores(id_fornecedor)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE vendas (
    id_venda INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_funcionario INT NOT NULL,
    id_veiculo INT NOT NULL,
    data_venda DATE,
    valor DECIMAL(10,2),

    CONSTRAINT fk_venda_cliente
    FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_venda_funcionario
    FOREIGN KEY (id_funcionario)
    REFERENCES funcionarios(id_funcionario)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_venda_veiculo
    FOREIGN KEY (id_veiculo)
    REFERENCES veiculos(id_veiculo)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE financiamentos (
    id_financiamento INT AUTO_INCREMENT PRIMARY KEY,
    id_venda INT NOT NULL,
    banco VARCHAR(100),
    parcelas INT,
    valor_parcela DECIMAL(10,2),

    CONSTRAINT fk_financiamento_venda
    FOREIGN KEY (id_venda)
    REFERENCES vendas(id_venda)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE manutencoes (
    id_manutencao INT AUTO_INCREMENT PRIMARY KEY,
    id_veiculo INT NOT NULL,
    descricao VARCHAR(200),
    data_manutencao DATE,
    custo DECIMAL(10,2),

    CONSTRAINT fk_manutencao_veiculo
    FOREIGN KEY (id_veiculo)
    REFERENCES veiculos(id_veiculo)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

ALTER TABLE clientes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE funcionarios
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE fornecedores
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE veiculos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE vendas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE financiamentos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE manutencoes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- CLIENTES

INSERT INTO clientes
(nome, cpf, telefone, email)
VALUES
('Gabriel Fernandes','951.357.684-10','(51)99874-2233','gabriel.fernandes@email.com'),
('Larissa Monteiro','753.951.486-25','(51)99785-1144','larissa.monteiro@email.com');


-- FUNCIONÁRIOS

INSERT INTO funcionarios
(nome,cargo,telefone,email)
VALUES
('Renato Almeida','Vendedor','(51)99663-4455','renato@autoprime.com'),
('Juliana Freitas','Gerente','(51)99552-3366','juliana@autoprime.com');


-- FORNECEDORES

INSERT INTO fornecedores
(nome,cnpj,telefone,email)
VALUES
('Hyundai Brasil','12.654.987/0001-88','(11)4002-1000','contato@hyundai.com'),
('Honda Automóveis','45.321.789/0001-77','(11)4002-2000','contato@honda.com');


-- VEÍCULOS

INSERT INTO veiculos
(modelo,marca,ano,cor,preco,id_fornecedor)
VALUES
('Creta Platinum','Hyundai',2025,'Cinza',189900.00,1),
('HR-V EXL','Honda',2025,'Preto',179900.00,2);


-- VENDAS

INSERT INTO vendas
(id_cliente,id_funcionario,id_veiculo,data_venda,valor)
VALUES
(1,1,1,'2026-07-09',189900.00),
(2,2,2,'2026-07-10',179900.00);


-- FINANCIAMENTOS

INSERT INTO financiamentos
(id_venda,banco,parcelas,valor_parcela)
VALUES
(1,'Santander',48,4525.00),
(2,'Itaú',60,3498.00);


-- MANUTENÇÕES

INSERT INTO manutencoes
(id_veiculo,descricao,data_manutencao,custo)
VALUES
(1,'Revisão dos 10.000 km','2026-08-15',920.00),
(2,'Alinhamento e balanceamento','2026-08-18',350.00);

-- Procedure Verificar Cliente
DELIMITER $$

CREATE PROCEDURE sp_verificar_cliente(IN p_cpf VARCHAR(14))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM clientes
    WHERE cpf = p_cpf;

    IF total > 0 THEN
        SELECT 'Cliente cadastrado.' AS Mensagem;
    ELSE
        SELECT 'Cliente não encontrado.' AS Mensagem;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Funcionario
DELIMITER $$

CREATE PROCEDURE sp_consultar_funcionario(IN p_id INT)
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM funcionarios
    WHERE id_funcionario = p_id;

    IF total > 0 THEN
        SELECT *
        FROM funcionarios
        WHERE id_funcionario = p_id;
    ELSE
        SELECT 'Funcionário não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Verificar Fornecedor
DELIMITER $$

CREATE PROCEDURE sp_verificar_fornecedor(IN p_nome VARCHAR(100))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM fornecedores
    WHERE nome = p_nome;

    IF total > 0 THEN
        SELECT 'Fornecedor encontrado.' AS Resultado;
    ELSE
        SELECT 'Fornecedor não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Veiculo
DELIMITER $$

CREATE PROCEDURE sp_consultar_veiculo(IN p_id INT)
BEGIN

    SELECT
        v.modelo,
        v.marca,
        v.ano,
        v.cor,
        v.preco,
        f.nome AS fornecedor
    FROM veiculos v
    INNER JOIN fornecedores f
        ON v.id_fornecedor = f.id_fornecedor
    WHERE v.id_veiculo = p_id;

END $$

DELIMITER ;

-- Procedure Consultar Venda
DELIMITER $$

CREATE PROCEDURE sp_consultar_venda(IN p_id INT)
BEGIN

    SELECT
        ve.id_venda,
        c.nome AS cliente,
        fu.nome AS funcionario,
        vc.modelo,
        ve.valor,
        ve.data_venda
    FROM vendas ve
    INNER JOIN clientes c
        ON ve.id_cliente = c.id_cliente
    INNER JOIN funcionarios fu
        ON ve.id_funcionario = fu.id_funcionario
    INNER JOIN veiculos vc
        ON ve.id_veiculo = vc.id_veiculo
    WHERE ve.id_venda = p_id;

END $$

DELIMITER ;

-- Procedure Consultar Financiamento
DELIMITER $$

CREATE PROCEDURE sp_consultar_financiamento(IN p_id INT)
BEGIN

    DECLARE banco_nome VARCHAR(100);

    SELECT banco
    INTO banco_nome
    FROM financiamentos
    WHERE id_financiamento = p_id;

    IF banco_nome IS NOT NULL THEN
        SELECT *
        FROM financiamentos
        WHERE id_financiamento = p_id;
    ELSE
        SELECT 'Financiamento não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Manutenção
DELIMITER $$

CREATE PROCEDURE sp_consultar_manutencao(IN p_id INT)
BEGIN

    SELECT
        m.id_manutencao,
        v.modelo,
        m.descricao,
        m.data_manutencao,
        m.custo
    FROM manutencoes m
    INNER JOIN veiculos v
        ON m.id_veiculo = v.id_veiculo
    WHERE m.id_manutencao = p_id;

END $$

DELIMITER ;

CALL sp_verificar_cliente('951.357.684-10');

CALL sp_consultar_funcionario(1);

CALL sp_verificar_fornecedor('Hyundai Brasil');

CALL sp_consultar_veiculo(1);

CALL sp_consultar_venda(1);

CALL sp_consultar_financiamento(1);

CALL sp_consultar_manutencao(1);

-- Consultas para verificar os dados
SELECT * FROM clientes;

SELECT * FROM funcionarios;

SELECT * FROM fornecedores;

SELECT * FROM veiculos;

SELECT * FROM vendas;

SELECT * FROM financiamentos;

SELECT * FROM manutencoes;