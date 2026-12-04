-- SESSÃO .2
BEGIN;
SELECT criar_reserva(2, 1, '2026-12-21 15:00:00-03', '2026-12-21 17:00:00-03');
-- Execute ROLLBACK; após receber o erro de conflito
ROLLBACK;