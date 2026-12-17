PRAGMA foreign_keys = ON;

CREATE TABLE rotas (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    origem TEXT NOT NULL,
    destino TEXT NOT NULL
);

CREATE TABLE voos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    rota_id INTEGER NOT NULL,
    companhia TEXT NOT NULL,
    numero_voo TEXT NOT NULL,
    FOREIGN KEY (rota_id) REFERENCES rotas(id)
);

CREATE TABLE precos (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    voo_id INTEGER NOT NULL,
    data TEXT NOT NULL,
    preco REAL NOT NULL CHECK (preco > 0),
    FOREIGN KEY (voo_id) REFERENCES voos(id)
);
