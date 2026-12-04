-- 1) JOIN múltiplo
SELECT s.nome_codigo, s.tipo, r.descricao AS recurso, sr.quantidade
FROM sala s
JOIN sala_recurso sr ON sr.id_sala = s.id_sala
JOIN recurso r ON r.id_recurso = sr.id_recurso
ORDER BY s.nome_codigo;

-- 2) GROUP BY + HAVING
SELECT s.nome_codigo, COUNT(r.id_reserva) AS total_reservas
FROM sala s
JOIN reserva r ON r.id_sala = s.id_sala
GROUP BY s.nome_codigo
HAVING COUNT(r.id_reserva) > 550;

-- 3) Subconsulta
SELECT id_usuario, nome, matricula_ou_nif
FROM usuario
WHERE id_usuario NOT IN (SELECT DISTINCT id_usuario FROM reserva);

-- 4) CTE
WITH horas_por_sala AS (
    SELECT id_sala, SUM(EXTRACT(EPOCH FROM (upper(periodo) - lower(periodo))) / 3600.0) AS total_horas
    FROM reserva
    GROUP BY id_sala
)
SELECT s.nome_codigo, ROUND(h.total_horas, 2) AS total_horas
FROM horas_por_sala h
JOIN sala s ON s.id_sala = h.id_sala
WHERE h.total_horas > (SELECT AVG(total_horas) FROM horas_por_sala);

-- 5) Window Function
SELECT mes, nome_codigo, horas_ocupadas,
       RANK() OVER (PARTITION BY mes ORDER BY horas_ocupadas DESC) AS ranking_mes
FROM mv_ocupacao_mensal
WHERE mes IS NOT NULL;