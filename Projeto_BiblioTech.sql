CREATE DATABASE BiblioTech;

USE BiblioTech;

CREATE TABLE autores (
    id_autor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    nacionalidade VARCHAR(50),
    data_nascimento DATE
);

CREATE TABLE editoras (
    id_editora INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE livros (
    id_livro INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    genero VARCHAR(50),
    ano_publicacao INT,
    quantidade INT NOT NULL,
    id_autor INT NOT NULL,
    id_editora INT NOT NULL,

    CONSTRAINT fk_livro_autor
    FOREIGN KEY (id_autor)
    REFERENCES autores(id_autor)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_livro_editora
    FOREIGN KEY (id_editora)
    REFERENCES editoras(id_editora)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE leitores (
    id_leitor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE emprestimos (
    id_emprestimo INT AUTO_INCREMENT PRIMARY KEY,
    id_leitor INT NOT NULL,
    id_livro INT NOT NULL,
    data_emprestimo DATE NOT NULL,
    data_devolucao DATE,

    CONSTRAINT fk_emprestimo_leitor
    FOREIGN KEY (id_leitor)
    REFERENCES leitores(id_leitor)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_emprestimo_livro
    FOREIGN KEY (id_livro)
    REFERENCES livros(id_livro)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50),
    telefone VARCHAR(20),
    email VARCHAR(100)
);

CREATE TABLE reservas (
    id_reserva INT AUTO_INCREMENT PRIMARY KEY,
    id_leitor INT NOT NULL,
    id_livro INT NOT NULL,
    data_reserva DATE NOT NULL,
    status VARCHAR(30),

    CONSTRAINT fk_reserva_leitor
    FOREIGN KEY (id_leitor)
    REFERENCES leitores(id_leitor)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

    CONSTRAINT fk_reserva_livro
    FOREIGN KEY (id_livro)
    REFERENCES livros(id_livro)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

ALTER TABLE autores
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE editoras
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE livros
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE leitores
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE emprestimos
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE funcionarios
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE reservas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- AUTORES

INSERT INTO autores (nome, nacionalidade, data_nascimento)
VALUES
('Helena Farias','Brasileira','1982-05-14'),
('Ricardo Menezes','Portuguesa','1976-11-30');


-- EDITORAS

INSERT INTO editoras (nome, telefone, email)
VALUES
('Editora Horizonte','(11)3456-7890','contato@horizonte.com'),
('Nova Leitura','(21)3232-4545','atendimento@novaleitura.com');


-- LIVROS

INSERT INTO livros
(titulo,genero,ano_publicacao,quantidade,id_autor,id_editora)
VALUES
('Caminhos do Saber','Educação',2022,12,1,1),
('Mistérios da Noite','Suspense',2024,8,2,2);


-- LEITORES

INSERT INTO leitores
(nome,cpf,telefone,email)
VALUES
('Fernanda Oliveira','963.258.741-11','(31)99854-3210','fernanda.oliveira@email.com'),
('Gustavo Almeida','852.741.963-22','(41)99741-8520','gustavo.almeida@email.com');


-- EMPRÉSTIMOS

INSERT INTO emprestimos
(id_leitor,id_livro,data_emprestimo,data_devolucao)
VALUES
(1,1,'2026-07-10','2026-07-20'),
(2,2,'2026-07-11','2026-07-21');


-- FUNCIONÁRIOS

INSERT INTO funcionarios
(nome,cargo,telefone,email)
VALUES
('Juliana Costa','Bibliotecária','(11)98888-4455','juliana@biblioteca.com'),
('André Nascimento','Auxiliar','(11)97777-8899','andre@biblioteca.com');


-- RESERVAS

INSERT INTO reservas
(id_leitor,id_livro,data_reserva,status)
VALUES
(1,2,'2026-07-12','Ativa'),
(2,1,'2026-07-13','Concluída');

-- Procedure Verificar Autor
DELIMITER $$

CREATE PROCEDURE sp_verificar_autor(IN p_nome VARCHAR(100))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM autores
    WHERE nome = p_nome;

    IF total > 0 THEN
        SELECT 'Autor encontrado.' AS Mensagem;
    ELSE
        SELECT 'Autor não cadastrado.' AS Mensagem;
    END IF;

END $$

DELIMITER ;

-- Procedure Verificar Editora
DELIMITER $$

CREATE PROCEDURE sp_verificar_editora(IN p_nome VARCHAR(100))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM editoras
    WHERE nome = p_nome;

    IF total > 0 THEN
        SELECT 'Editora encontrada.' AS Resultado;
    ELSE
        SELECT 'Editora não encontrada.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Livro
DELIMITER $$

CREATE PROCEDURE sp_consultar_livro(IN p_id INT)
BEGIN

    SELECT
        l.titulo,
        a.nome AS autor,
        e.nome AS editora,
        l.genero,
        l.quantidade
    FROM livros l
    INNER JOIN autores a
        ON l.id_autor = a.id_autor
    INNER JOIN editoras e
        ON l.id_editora = e.id_editora
    WHERE l.id_livro = p_id;

END $$

DELIMITER ;

-- Procedure Verificar Leitor
DELIMITER $$

CREATE PROCEDURE sp_verificar_leitor(IN p_cpf VARCHAR(14))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM leitores
    WHERE cpf = p_cpf;

    IF total > 0 THEN
        SELECT 'Leitor cadastrado.' AS Resultado;
    ELSE
        SELECT 'Leitor não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Emprestimo
DELIMITER $$

CREATE PROCEDURE sp_consultar_emprestimo(IN p_id INT)
BEGIN

    SELECT
        emp.id_emprestimo,
        le.nome AS leitor,
        li.titulo,
        emp.data_emprestimo,
        emp.data_devolucao
    FROM emprestimos emp
    INNER JOIN leitores le
        ON emp.id_leitor = le.id_leitor
    INNER JOIN livros li
        ON emp.id_livro = li.id_livro
    WHERE emp.id_emprestimo = p_id;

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
        SELECT * FROM funcionarios
        WHERE id_funcionario = p_id;
    ELSE
        SELECT 'Funcionário não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Reserva
DELIMITER $$

CREATE PROCEDURE sp_consultar_reserva(IN p_id INT)
BEGIN

    SELECT
        r.id_reserva,
        le.nome AS leitor,
        li.titulo,
        r.data_reserva,
        r.status
    FROM reservas r
    INNER JOIN leitores le
        ON r.id_leitor = le.id_leitor
    INNER JOIN livros li
        ON r.id_livro = li.id_livro
    WHERE r.id_reserva = p_id;

END $$

DELIMITER ;

-- Teste Das Stored Procedures
CALL sp_verificar_autor('Helena Farias');

CALL sp_verificar_editora('Editora Horizonte');

CALL sp_consultar_livro(1);

CALL sp_verificar_leitor('963.258.741-11');

CALL sp_consultar_emprestimo(1);

CALL sp_consultar_funcionario(1);

CALL sp_consultar_reserva(1);

-- Consultas Para Verificar Os Dados
SELECT * FROM autores;

SELECT * FROM editoras;

SELECT * FROM livros;

SELECT * FROM leitores;

SELECT * FROM emprestimos;

SELECT * FROM funcionarios;

SELECT * FROM reservas;
