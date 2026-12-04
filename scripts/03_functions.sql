CREATE OR REPLACE FUNCTION criar_reserva(
    p_id_usuario INT,
    p_id_sala INT,
    p_inicio TIMESTAMPTZ,
    p_fim TIMESTAMPTZ
) RETURNS INT AS $$
DECLARE
    v_nova_id INT;
BEGIN
    IF p_inicio < NOW() THEN
        RAISE EXCEPTION 'Não é possível realizar reservas no passado.';
    END IF;

    INSERT INTO reserva (id_usuario, id_sala, periodo)
    VALUES (p_id_usuario, p_id_sala, tstzrange(p_inicio, p_fim, '[)'))
    RETURNING id_reserva INTO v_nova_id;

    RETURN v_nova_id;
EXCEPTION
    WHEN exclusion_violation THEN
        RAISE EXCEPTION 'Conflito de horário: A sala já está reservada neste intervalo.';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION cancelar_reserva(p_id_reserva INT, p_id_usuario INT)
RETURNS VOID AS $$
BEGIN
    UPDATE reserva
    SET status = 'CANCELADA'
    WHERE id_reserva = p_id_reserva AND id_usuario = p_id_usuario AND status = 'ATIVA';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reserva não encontrada, já cancelada ou pertence a outro usuário.';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION taxa_ocupacao(p_id_sala INT, p_mes DATE)
RETURNS NUMERIC AS $$
DECLARE
    v_horas_reservadas NUMERIC;
    v_capacidade_horas NUMERIC := 264.0;
BEGIN
    SELECT COALESCE(SUM(EXTRACT(EPOCH FROM (upper(periodo) - lower(periodo))) / 3600.0), 0)
    INTO v_horas_reservadas
    FROM public.reserva
    WHERE id_sala = p_id_sala
      AND status IN ('ATIVA', 'CONCLUIDA')
      AND date_trunc('month', lower(periodo)) = date_trunc('month', p_mes);

    RETURN ROUND((v_horas_reservadas / v_capacidade_horas) * 100, 2);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;