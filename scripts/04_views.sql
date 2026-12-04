CREATE OR REPLACE VIEW v_agenda_dia AS
SELECT r.id_reserva, s.id_sala, s.nome_codigo AS sala,
       DATE(lower(r.periodo)) AS data_reserva,
       lower(r.periodo) AS inicio, upper(r.periodo) AS fim,
       u.nome AS responsavel, u.matricula_ou_nif, r.status
FROM reserva r
JOIN sala s ON s.id_sala = r.id_sala
JOIN usuario u ON u.id_usuario = r.id_usuario
WHERE r.status = 'ATIVA';

CREATE OR REPLACE VIEW v_reservas_usuario AS
SELECT u.id_usuario, u.nome, u.matricula_ou_nif,
       r.id_reserva, s.nome_codigo AS sala,
       lower(r.periodo) AS inicio, upper(r.periodo) AS fim, r.status
FROM usuario u
JOIN reserva r ON r.id_usuario = u.id_usuario
JOIN sala s ON s.id_sala = r.id_sala;

CREATE MATERIALIZED VIEW mv_ocupacao_mensal AS
SELECT s.id_sala, s.nome_codigo, s.tipo,
       DATE_TRUNC('month', lower(r.periodo))::DATE AS mes,
       COUNT(r.id_reserva) AS total_reservas,
       ROUND(SUM(EXTRACT(EPOCH FROM (upper(r.periodo) - lower(r.periodo))) / 3600.0), 2) AS horas_ocupadas,
       taxa_ocupacao(s.id_sala, DATE_TRUNC('month', lower(r.periodo))::DATE) AS percentual_ocupacao
FROM sala s
LEFT JOIN reserva r ON r.id_sala = s.id_sala AND r.status IN ('ATIVA', 'CONCLUIDA')
GROUP BY s.id_sala, s.nome_codigo, s.tipo, DATE_TRUNC('month', lower(r.periodo))::DATE;