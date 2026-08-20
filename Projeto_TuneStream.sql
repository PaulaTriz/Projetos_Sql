CREATE DATABASE TuneStream;

USE TuneStream;

CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    email VARCHAR(100) UNIQUE,
    telefone VARCHAR(20)
);

CREATE TABLE artistas (
    id_artista INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    pais VARCHAR(50),
    genero_musical VARCHAR(50)
);

CREATE TABLE albuns (
    id_album INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    ano_lancamento INT,
    id_artista INT NOT NULL,

    CONSTRAINT fk_album_artista
    FOREIGN KEY (id_artista)
    REFERENCES artistas(id_artista)
);

CREATE TABLE musicas (
    id_musica INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    duracao TIME,
    genero VARCHAR(50),
    id_album INT NOT NULL,

    CONSTRAINT fk_musica_album
    FOREIGN KEY (id_album)
    REFERENCES albuns(id_album)
);

CREATE TABLE playlists (
    id_playlist INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100),
    id_usuario INT NOT NULL,

    CONSTRAINT fk_playlist_usuario
    FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario)
);

CREATE TABLE assinaturas (
    id_assinatura INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    plano VARCHAR(50),
    valor DECIMAL(10,2),
    data_inicio DATE,

    CONSTRAINT fk_assinatura_usuario
    FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario)
);

CREATE TABLE reproducoes (
    id_reproducao INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_musica INT NOT NULL,
    data_reproducao DATETIME,

    CONSTRAINT fk_reproducao_usuario
    FOREIGN KEY (id_usuario)
    REFERENCES usuarios(id_usuario),

    CONSTRAINT fk_reproducao_musica
    FOREIGN KEY (id_musica)
    REFERENCES musicas(id_musica)
);

ALTER TABLE usuarios
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE artistas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE albuns
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE musicas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE playlists
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE assinaturas
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE reproducoes
ADD COLUMN data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- USUÁRIOS

INSERT INTO usuarios
(nome, cpf, email, telefone)
VALUES
('Mariana Ribeiro','741.852.963-10','mariana.ribeiro@email.com','(61)99876-1234'),
('Felipe Martins','852.963.741-20','felipe.martins@email.com','(62)99765-4321');


-- ARTISTAS

INSERT INTO artistas
(nome,pais,genero_musical)
VALUES
('Aurora Sound','Brasil','Pop'),
('The Midnight Sky','Estados Unidos','Rock');


-- ÁLBUNS

INSERT INTO albuns
(titulo,ano_lancamento,id_artista)
VALUES
('Luzes da Cidade',2025,1),
('Beyond the Stars',2024,2);


-- MÚSICAS

INSERT INTO musicas
(titulo,duracao,genero,id_album)
VALUES
('Novo Amanhecer','00:03:45','Pop',1),
('Coração Livre','00:04:12','Pop',1),
('Endless Road','00:05:01','Rock',2);


-- PLAYLISTS

INSERT INTO playlists
(nome,id_usuario)
VALUES
('Favoritas',1),
('Rock Internacional',2);


-- ASSINATURAS

INSERT INTO assinaturas
(id_usuario,plano,valor,data_inicio)
VALUES
(1,'Premium',39.90,'2026-07-01'),
(2,'Família',59.90,'2026-07-05');


-- REPRODUÇÕES

INSERT INTO reproducoes
(id_usuario,id_musica,data_reproducao)
VALUES
(1,1,'2026-07-09 08:30:00'),
(1,2,'2026-07-09 09:15:00'),
(2,3,'2026-07-09 18:45:00');

-- Procedure Verificar Usuario
DELIMITER $$

CREATE PROCEDURE sp_verificar_usuario(IN p_email VARCHAR(100))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM usuarios
    WHERE email = p_email;

    IF total > 0 THEN
        SELECT 'Usuário cadastrado.' AS Mensagem;
    ELSE
        SELECT 'Usuário não encontrado.' AS Mensagem;
    END IF;

END $$

DELIMITER ;

-- Procedure Verificar Artista

DELIMITER $$

CREATE PROCEDURE sp_verificar_artista(IN p_nome VARCHAR(100))
BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM artistas
    WHERE nome = p_nome;

    IF total > 0 THEN
        SELECT 'Artista encontrado.' AS Resultado;
    ELSE
        SELECT 'Artista não encontrado.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Album
DELIMITER $$

CREATE PROCEDURE sp_consultar_album(IN p_id INT)
BEGIN

    SELECT
        a.titulo,
        ar.nome AS artista,
        a.ano_lancamento
    FROM albuns a
    INNER JOIN artistas ar
        ON a.id_artista = ar.id_artista
    WHERE a.id_album = p_id;

END $$

DELIMITER ;

-- Procedure Consultar Musica
DELIMITER $$

CREATE PROCEDURE sp_consultar_musica(IN p_id INT)
BEGIN

    SELECT
        m.titulo,
        m.genero,
        m.duracao,
        a.titulo AS album
    FROM musicas m
    INNER JOIN albuns a
        ON m.id_album = a.id_album
    WHERE m.id_musica = p_id;

END $$

DELIMITER ;

-- Procedure Consultar Pleylist
DELIMITER $$

CREATE PROCEDURE sp_consultar_playlist(IN p_id INT)
BEGIN

    SELECT
        p.nome,
        u.nome AS usuario
    FROM playlists p
    INNER JOIN usuarios u
        ON p.id_usuario = u.id_usuario
    WHERE p.id_playlist = p_id;

END $$

DELIMITER ;

-- Procedure Consultar Assinatura
DELIMITER $$

CREATE PROCEDURE sp_consultar_assinatura(IN p_id INT)
BEGIN

    DECLARE situacao VARCHAR(50);

    SELECT plano
    INTO situacao
    FROM assinaturas
    WHERE id_assinatura = p_id;

    IF situacao = 'Premium' THEN
        SELECT 'Usuário possui plano Premium.' AS Resultado;
    ELSE
        SELECT 'Usuário possui outro plano.' AS Resultado;
    END IF;

END $$

DELIMITER ;

-- Procedure Consultar Reprodução
DELIMITER $$

CREATE PROCEDURE sp_consultar_reproducao(IN p_id INT)
BEGIN

    SELECT
        r.id_reproducao,
        u.nome AS usuario,
        m.titulo AS musica,
        r.data_reproducao
    FROM reproducoes r
    INNER JOIN usuarios u
        ON r.id_usuario = u.id_usuario
    INNER JOIN musicas m
        ON r.id_musica = m.id_musica
    WHERE r.id_reproducao = p_id;

END $$

DELIMITER ;

CALL sp_verificar_usuario('mariana.ribeiro@email.com');

CALL sp_verificar_artista('Aurora Sound');

CALL sp_consultar_album(1);

CALL sp_consultar_musica(1);

CALL sp_consultar_playlist(1);

CALL sp_consultar_assinatura(1);

CALL sp_consultar_reproducao(1);

-- Consultas Para Verificar Os Dados
SELECT * FROM usuarios;

SELECT * FROM artistas;

SELECT * FROM albuns;

SELECT * FROM musicas;

SELECT * FROM playlists;

SELECT * FROM assinaturas;

SELECT * FROM reproducoes;