CREATE DATABASE MedPet;

USE MedPet;

CREATE TABLE donos (
    id_dono INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(120) UNIQUE,
    endereco VARCHAR(150) NOT NULL
);

CREATE TABLE animais (
    id_animal INT AUTO_INCREMENT PRIMARY KEY,
    id_dono INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    especie VARCHAR(50) NOT NULL,
    raca VARCHAR(80),
    data_nascimento DATE,
    sexo ENUM('M','F'),
    peso DECIMAL(5,2),

    CONSTRAINT fk_animal_dono
    FOREIGN KEY (id_dono)
    REFERENCES donos(id_dono)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE veterinarios (
    id_vet INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    crm_vet VARCHAR(20) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(120) UNIQUE,
    especialidade VARCHAR(100)
);

CREATE TABLE consultas (
    id_consulta INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    id_vet INT NOT NULL,
    data_consulta DATETIME NOT NULL,
    motivo VARCHAR(200) NOT NULL,
    diagnostico TEXT,
    valor DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_consulta_animal
    FOREIGN KEY (id_animal)
    REFERENCES animais(id_animal)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_consulta_vet
    FOREIGN KEY (id_vet)
    REFERENCES veterinarios(id_vet)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE internamentos (
    id_internamento INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    id_vet INT NOT NULL,
    data_entrada DATETIME NOT NULL,
    data_saida DATETIME,
    motivo TEXT,
    observacoes TEXT,
    valor_diaria DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_internamento_animal
    FOREIGN KEY (id_animal)
    REFERENCES animais(id_animal)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_internamento_vet
    FOREIGN KEY (id_vet)
    REFERENCES veterinarios(id_vet)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE historico_medico (
    id_historico INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    data_registro DATETIME NOT NULL,
    tipo ENUM('VACINA','ALERGIA','DOENCA','CIRURGIA','OUTRO') NOT NULL,
    descricao TEXT NOT NULL,

    CONSTRAINT fk_historico_animal
    FOREIGN KEY (id_animal)
    REFERENCES animais(id_animal)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE faturacoes (
    id_fatura INT AUTO_INCREMENT PRIMARY KEY,
    id_dono INT NOT NULL,
    data_emissao DATE NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    status ENUM('PENDENTE','PAGO','CANCELADO') NOT NULL,
    forma_pagamento ENUM('DINHEIRO','CARTAO','PIX','BOLETO') NOT NULL,

    CONSTRAINT fk_fatura_dono
    FOREIGN KEY (id_dono)
    REFERENCES donos(id_dono)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

ALTER TABLE donos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE animais
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE veterinarios
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE consultas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE internamentos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE historico_medico
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE faturacoes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- DONOS

INSERT INTO donos (nome, cpf, telefone, email, endereco)
VALUES
('Beatriz Cardoso', '741.963.258-10', '(31)99876-4521', 'beatriz.cardoso@email.com', 'Rua dos Ipês, 120'),
('Leonardo Pereira', '852.147.369-25', '(41)99785-3698', 'leonardo.pereira@email.com', 'Av. Paraná, 540');


-- ANIMAIS

INSERT INTO animais
(id_dono, nome, especie, raca, data_nascimento, sexo, peso)
VALUES
(1, 'Nina', 'Cachorro', 'Border Collie', '2021-04-18', 'F', 18.40),
(2, 'Simba', 'Gato', 'Persa', '2020-09-27', 'M', 5.70);


-- VETERINÁRIOS

INSERT INTO veterinarios
(nome, crm_vet, telefone, email, especialidade)
VALUES
('Dra. Camila Barbosa', 'CRMV-SP-45210', '(11)95511-2233', 'camila.barbosa@medpet.com', 'Cardiologia'),
('Dr. Henrique Duarte', 'CRMV-SP-87452', '(11)94422-5566', 'henrique.duarte@medpet.com', 'Neurologia');


-- CONSULTAS

INSERT INTO consultas
(id_animal, id_vet, data_consulta, motivo, diagnostico, valor)
VALUES
(1,1,'2026-07-09 09:00:00','Exame de rotina','Animal saudável',150.00),
(2,2,'2026-07-10 15:30:00','Perda de apetite','Infecção intestinal',220.00);


-- INTERNAMENTOS

INSERT INTO internamentos
(id_animal,id_vet,data_entrada,data_saida,motivo,observacoes,valor_diaria)
VALUES
(2,2,'2026-07-11 08:00:00','2026-07-13 17:00:00',
'Tratamento clínico',
'Paciente respondeu bem ao tratamento.',
180.00);


-- HISTÓRICO MÉDICO

INSERT INTO historico_medico
(id_animal,data_registro,tipo,descricao)
VALUES
(1,'2026-01-20 09:00:00','VACINA','Vacina V8 aplicada.'),
(1,'2026-03-18 10:15:00','OUTRO','Microchip implantado.'),
(2,'2026-05-12 14:30:00','DOENCA','Tratamento contra infecção intestinal.');


-- FATURAÇÕES

INSERT INTO faturacoes
(id_dono,data_emissao,valor_total,status,forma_pagamento)
VALUES
(1,'2026-07-09',150.00,'PAGO','PIX'),
(2,'2026-07-10',220.00,'PAGO','CARTAO'),
(2,'2026-07-13',540.00,'PENDENTE','BOLETO');

-- Procedure Verificar Dono
DELIMITER $$

CREATE PROCEDURE sp_verificar_dono(IN p_cpf VARCHAR(14))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM donos
    WHERE cpf = p_cpf;

    IF total > 0 THEN
        SELECT 'Dono cadastrado.' AS Mensagem;
    ELSE
        SELECT 'Dono não encontrado.' AS Mensagem;
    END IF;

END $$

DELIMITER ;

-- Procedure Verificar Animal
DELIMITER $$

CREATE PROCEDURE sp_verificar_animal(IN p_nome VARCHAR(80))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM animais
    WHERE nome = p_nome;

    IF total > 0 THEN
        SELECT 'Animal cadastrado.' AS Resultado;
    ELSE
        SELECT 'Animal não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Veterinario
DELIMITER $$

CREATE PROCEDURE sp_consultar_veterinario(IN p_id INT)
BEGIN

    SELECT
        id_vet,
        nome,
        especialidade
    FROM veterinarios
    WHERE id_vet = p_id;

END $$

DELIMITER ;

-- Procedure Consulta
DELIMITER $$

CREATE PROCEDURE sp_consulta_animal(IN p_consulta INT)
BEGIN

    SELECT
        c.id_consulta,
        a.nome AS animal,
        v.nome AS veterinario,
        c.motivo,
        c.valor
    FROM consultas c
    INNER JOIN animais a
        ON c.id_animal = a.id_animal
    INNER JOIN veterinarios v
        ON c.id_vet = v.id_vet
    WHERE c.id_consulta = p_consulta;

END $$

DELIMITER ;

-- Procedure Consultar Internamento
DELIMITER $$

CREATE PROCEDURE sp_internamento(IN p_id INT)
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM internamentos
    WHERE id_internamento = p_id;

    IF total > 0 THEN
        SELECT * FROM internamentos
        WHERE id_internamento = p_id;
    ELSE
        SELECT 'Internamento não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Historico Medico
DELIMITER $$

CREATE PROCEDURE sp_historico(IN p_animal INT)
BEGIN

    SELECT
        a.nome,
        h.tipo,
        h.descricao,
        h.data_registro
    FROM historico_medico h
    INNER JOIN animais a
        ON h.id_animal = a.id_animal
    WHERE a.id_animal = p_animal;

END $$

DELIMITER ;

-- Procedure Consultar Faturação
DELIMITER $$

CREATE PROCEDURE sp_faturacao(IN p_fatura INT)
BEGIN

    DECLARE situacao VARCHAR(20);

    SELECT status
    INTO situacao
    FROM faturacoes
    WHERE id_fatura = p_fatura;

    IF situacao = 'PAGO' THEN
        SELECT 'Fatura quitada.' AS Resultado;
    ELSE
        SELECT 'Fatura pendente.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Teste Das Stored Procedures

CALL sp_verificar_dono('741.963.258-10');

CALL sp_verificar_animal('Nina');

CALL sp_consultar_veterinario(1);

CALL sp_consulta_animal(1);

CALL sp_internamento(1);

CALL sp_historico(1);

CALL sp_faturacao(1);

-- Consultas Para Verificar os Dados

SELECT * FROM donos;

SELECT * FROM animais;

SELECT * FROM veterinarios;

SELECT * FROM consultas;

SELECT * FROM internamentos;

SELECT * FROM historico_medico;

SELECT * FROM faturacoes;