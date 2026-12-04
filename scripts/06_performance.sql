-- garante que o índice ainda não existe
DROP INDEX IF EXISTS idx_reserva_periodo_lower;
DROP INDEX IF EXISTS idx_reserva_usuario_status;

ANALYZE reserva;

-- 1. ANTES DO ÍNDICE (Rode e tire print: vai mostrar "Seq Scan on reserva")
EXPLAIN ANALYZE
SELECT * FROM reserva
WHERE lower(periodo) >= '2025-02-15 08:00:00-03'
  AND lower(periodo) <= '2025-02-15 18:00:00-03';

-- 2. CRIA OS 2 ÍNDICES
CREATE INDEX idx_reserva_periodo_lower ON reserva(lower(periodo));
CREATE INDEX idx_reserva_usuario_status ON reserva(id_usuario, status);

ANALYZE reserva;

-- 3. DEPOIS DO ÍNDICE (Rode e tire print: vai mostrar "Index Scan using idx_reserva_periodo_lower")
EXPLAIN ANALYZE
SELECT * FROM reserva
WHERE lower(periodo) >= '2025-02-15 08:00:00-03'
  AND lower(periodo) <= '2025-02-15 18:00:00-03';