-- SESSÃO .1
BEGIN;
SELECT criar_reserva(1, 1, '2026-12-21 14:00:00-03', '2026-12-21 16:00:00-03');
-- Execute COMMIT; somente após disparar a Sessão .2
COMMIT;
