INSERT INTO usuario (nome, email, matricula_ou_nif)
SELECT 'Usuário ' || i,
       'user' || i || '@instituicao.edu.br',
       'MAT2026' || LPAD(i::TEXT, 4, '0')
FROM generate_series(1, 10) AS i;

INSERT INTO sala (nome_codigo, capacidade, tipo)
SELECT 'LAB-' || LPAD(i::TEXT, 2, '0'),
       20 + (i % 30),
       CASE WHEN i % 10 = 0 THEN 'AUDITORIO'
            WHEN i % 2 = 0 THEN 'LABORATORIO'
            ELSE 'SALA_AULA' END
FROM generate_series(1, 20) AS i;

INSERT INTO recurso (descricao)
VALUES ('Projetor 4K'), ('Computadores Dell'), ('Quadro Interativo'), ('Ar-Condicionado');

INSERT INTO sala_recurso (id_sala, id_recurso, quantidade)
SELECT s.id_sala, r.id_recurso, (s.id_sala % 5) + 1
FROM sala s CROSS JOIN recurso r
WHERE (s.id_sala + r.id_recurso) % 2 = 0;

ALTER TABLE reserva DISABLE TRIGGER trg_auditar_reserva;

INSERT INTO reserva (id_usuario, id_sala, periodo, status)
SELECT
    (i % 10) + 1,
    (i % 20) + 1,
    tstzrange(
        TIMESTAMP '2025-01-01 08:00:00-03' + ((i / 20) * INTERVAL '3 hours'),
        TIMESTAMP '2025-01-01 10:00:00-03' + ((i / 20) * INTERVAL '3 hours'),
        '[)'
    ),
    'CONCLUIDA'
FROM generate_series(1, 12000) AS i;

ALTER TABLE reserva ENABLE TRIGGER trg_auditar_reserva;

REFRESH MATERIALIZED VIEW mv_ocupacao_mensal;
