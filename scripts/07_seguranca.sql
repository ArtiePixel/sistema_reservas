DROP ROLE IF EXISTS app_reservas;
CREATE ROLE app_reservas WITH LOGIN PASSWORD 'mugiwara';

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM app_reservas;
GRANT USAGE ON SCHEMA public TO app_reservas;

GRANT SELECT ON v_agenda_dia, v_reservas_usuario, mv_ocupacao_mensal TO app_reservas;
GRANT EXECUTE ON FUNCTION criar_reserva(INT, INT, TIMESTAMPTZ, TIMESTAMPTZ) TO app_reservas;
GRANT EXECUTE ON FUNCTION cancelar_reserva(INT, INT) TO app_reservas;
GRANT EXECUTE ON FUNCTION taxa_ocupacao(INT, DATE) TO app_reservas;