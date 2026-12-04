CREATE OR REPLACE FUNCTION fn_validar_regras_reserva()
RETURNS TRIGGER AS $$
DECLARE
    v_qtd_ativas INT;
BEGIN
    IF NEW.status = 'ATIVA' THEN
        IF (upper(NEW.periodo) - lower(NEW.periodo)) > INTERVAL '4 hours' THEN
            RAISE EXCEPTION 'Regra violada: A duração máxima de uma reserva é de 4 horas.';
        END IF;

        SELECT COUNT(*) INTO v_qtd_ativas
        FROM reserva
        WHERE id_usuario = NEW.id_usuario
          AND status = 'ATIVA'
          AND lower(periodo) > NOW()
          AND id_reserva <> COALESCE(NEW.id_reserva, -1);

        IF v_qtd_ativas >= 3 THEN
            RAISE EXCEPTION 'Regra violada: O usuário já possui o limite de 3 reservas ativas futuras.';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_reserva
BEFORE INSERT OR UPDATE ON reserva
FOR EACH ROW EXECUTE FUNCTION fn_validar_regras_reserva();

CREATE OR REPLACE FUNCTION fn_auditar_reserva()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO log_reserva (id_reserva_afetada, acao, dados_novos)
        VALUES (NEW.id_reserva, 'INSERT', to_jsonb(NEW));
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO log_reserva (id_reserva_afetada, acao, dados_antigos, dados_novos)
        VALUES (NEW.id_reserva, 'UPDATE', to_jsonb(OLD), to_jsonb(NEW));
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO log_reserva (id_reserva_afetada, acao, dados_antigos)
        VALUES (OLD.id_reserva, 'DELETE', to_jsonb(OLD));
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_auditar_reserva
AFTER INSERT OR UPDATE OR DELETE ON reserva
FOR EACH ROW EXECUTE FUNCTION fn_auditar_reserva();