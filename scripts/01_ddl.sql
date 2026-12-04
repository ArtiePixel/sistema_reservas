DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
SET search_path TO public;

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TYPE status_reserva AS ENUM ('ATIVA', 'CANCELADA', 'CONCLUIDA');

CREATE TABLE usuario (
    id_usuario SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    matricula_ou_nif VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE sala (
    id_sala SERIAL PRIMARY KEY,
    nome_codigo VARCHAR(50) NOT NULL UNIQUE,
    capacidade INT NOT NULL CHECK (capacidade > 0),
    tipo VARCHAR(30) NOT NULL CHECK (tipo IN ('SALA_AULA', 'LABORATORIO', 'AUDITORIO'))
);

CREATE TABLE recurso (
    id_recurso SERIAL PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE sala_recurso (
    id_sala INT NOT NULL REFERENCES sala(id_sala) ON DELETE CASCADE,
    id_recurso INT NOT NULL REFERENCES recurso(id_recurso) ON DELETE CASCADE,
    quantidade INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
    PRIMARY KEY (id_sala, id_recurso)
);

CREATE TABLE reserva (
    id_reserva SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    id_sala INT NOT NULL REFERENCES sala(id_sala) ON DELETE RESTRICT,
    periodo TSTZRANGE NOT NULL,
    status status_reserva NOT NULL DEFAULT 'ATIVA',
    data_criacao TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (NOT isempty(periodo) AND lower(periodo) < upper(periodo))
);

ALTER TABLE reserva ADD CONSTRAINT sem_conflito
    EXCLUDE USING gist (id_sala WITH =, periodo WITH &&)
    WHERE (status = 'ATIVA');

CREATE TABLE log_reserva (
    id_log SERIAL PRIMARY KEY,
    id_reserva_afetada INT NOT NULL,
    acao VARCHAR(20) NOT NULL,
    usuario_banco VARCHAR(50) NOT NULL DEFAULT CURRENT_USER,
    data_hora TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    dados_antigos JSONB,
    dados_novos JSONB
);