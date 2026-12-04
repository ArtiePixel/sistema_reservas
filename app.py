import psycopg

DB_CONFIG = "dbname=sistema_reservas user=app_reservas password=mugiwara host=localhost port=5432"

def listar_agenda(conn):
    id_sala = int(input("ID da Sala: "))
    data = input("Data (AAAA-MM-DD): ")
    with conn.cursor() as cur:
        cur.execute("""
            SELECT id_reserva, sala, inicio, fim, responsavel, matricula_ou_nif
            FROM v_agenda_dia
            WHERE id_sala = %s AND data_reserva = %s
            ORDER BY inicio
        """, (id_sala, data))
        rows = cur.fetchall()
        print("\n--- AGENDA DO DIA ---")
        if not rows:
            print("Nenhuma reserva ativa encontrada.")
        for r in rows:
            print(f"ID: {r[0]} | {r[1]} | {r[2].strftime('%H:%M')} - {r[3].strftime('%H:%M')} | {r[4]} ({r[5]})")

def criar_reserva(conn):
    id_usuario = int(input("ID do Usuário: "))
    id_sala = int(input("ID da Sala: "))
    inicio = input("Início (AAAA-MM-DD HH:MM:SS-03): ")
    fim = input("Fim (AAAA-MM-DD HH:MM:SS-03): ")
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT criar_reserva(%s, %s, %s, %s)",
                        (id_usuario, id_sala, inicio, fim))
            novo_id = cur.fetchone()[0]
        conn.commit()
        print(f"Reserva criada com sucesso! ID: {novo_id}")
    except psycopg.Error as e:
        conn.rollback()
        print(f"\n[ERRO DO BANCO]: {e.diag.message_primary}")

def cancelar_reserva(conn):
    id_reserva = int(input("ID da Reserva: "))
    id_usuario = int(input("Seu ID de Usuário: "))
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT cancelar_reserva(%s, %s)", (id_reserva, id_usuario))
        conn.commit()
        print("Reserva cancelada com sucesso!")
    except psycopg.Error as e:
        conn.rollback()
        print(f"\n[ERRO DO BANCO]: {e.diag.message_primary}")

def relatorio_ocupacao(conn):
    mes = input("Primeiro dia do mês (AAAA-MM-01): ")
    with conn.cursor() as cur:
        cur.execute("""
            SELECT nome_codigo, tipo, total_reservas, horas_ocupadas, percentual_ocupacao
            FROM mv_ocupacao_mensal
            WHERE mes = %s
            ORDER BY percentual_ocupacao DESC
        """, (mes,))
        print("\n--- RELATÓRIO DE OCUPAÇÃO MENSAL ---")
        for r in cur.fetchall():
            print(f"{r[0]} ({r[1]}) | Reservas: {r[2]} | Horas: {r[3]}h | Ocupação: {r[4]}%")

def main():
    with psycopg.connect(DB_CONFIG) as conn:
        while True:
            print("\n1. Listar agenda | 2. Criar reserva | 3. Cancelar reserva | 4. Relatório mensal | 0. Sair")
            op = input("Opção: ")
            if op == "1": listar_agenda(conn)
            elif op == "2": criar_reserva(conn)
            elif op == "3": cancelar_reserva(conn)
            elif op == "4": relatorio_ocupacao(conn)
            elif op == "0": break

if __name__ == "__main__":
    main()
