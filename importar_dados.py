import csv
import os
import sqlite3

DB_PATH = "radar.db"
SCHEMA_PATH = "schema.sql"
CSV_PATH = "precos-ficticios.csv"


def importar():
    if os.path.exists(DB_PATH):
        os.remove(DB_PATH)

    conn = sqlite3.connect(DB_PATH)
    try:
        conn.execute("PRAGMA foreign_keys = ON;")

        with open(SCHEMA_PATH, "r", encoding="utf-8") as f:
            conn.executescript(f.read())

        rotas_cache = {}
        voos_cache = {}

        with conn:
            cursor = conn.cursor()
            with open(CSV_PATH, "r", encoding="utf-8", newline="") as f:
                leitor = csv.DictReader(f)
                for linha in leitor:
                    origem = linha["origem"].strip()
                    destino = linha["destino"].strip()
                    companhia = linha["companhia"].strip()
                    numero_voo = linha["numero_voo"].strip()
                    data = linha["data"].strip()
                    preco = float(linha["preco"])

                    chave_rota = (origem, destino)
                    if chave_rota not in rotas_cache:
                        cursor.execute(
                            "INSERT INTO rotas (origem, destino) VALUES (?, ?)",
                            (origem, destino),
                        )
                        rotas_cache[chave_rota] = cursor.lastrowid
                    rota_id = rotas_cache[chave_rota]

                    chave_voo = (rota_id, companhia, numero_voo)
                    if chave_voo not in voos_cache:
                        cursor.execute(
                            "INSERT INTO voos (rota_id, companhia, numero_voo) VALUES (?, ?, ?)",
                            (rota_id, companhia, numero_voo),
                        )
                        voos_cache[chave_voo] = cursor.lastrowid
                    voo_id = voos_cache[chave_voo]

                    cursor.execute(
                        "INSERT INTO precos (voo_id, data, preco) VALUES (?, ?, ?)",
                        (voo_id, data, preco),
                    )

        total_rotas = conn.execute("SELECT COUNT(*) FROM rotas").fetchone()[0]
        total_voos = conn.execute("SELECT COUNT(*) FROM voos").fetchone()[0]
        total_precos = conn.execute("SELECT COUNT(*) FROM precos").fetchone()[0]

        print(f"Carregado em {DB_PATH}:")
        print(f"- rotas:  {total_rotas}")
        print(f"- voos:   {total_voos}")
        print(f"- precos: {total_precos}")
    finally:
        conn.close()


if __name__ == "__main__":
    importar()
