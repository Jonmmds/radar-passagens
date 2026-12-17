-- Regra de "bom preco" e justificativa:
-- Comparar o menor preco do ultimo dia disponivel de cada rota com a media
-- dos ultimos 30 dias da propria rota (ancorada em MAX(data) da rota, e nao
-- em date('now'), para que a consulta funcione sempre sobre a base historica
-- e nao deixe de fora rotas cuja ultima coleta foi um dia antes, como CNF-SSA).
-- Usar a janela de 30 dias evita que precos mais antigos distorcam a comparacao,
-- ja que os valores sobem cerca de 15% entre setembro e dezembro.
--
-- Classificacao (CASE WHEN):
--   - Dados insuficientes: menos de 10 registros nos ultimos 30 dias
--   - Preco Otimo:         mais de 10% abaixo da media de 30 dias (<= -10%)
--   - Preco Justo:         entre 10% abaixo e 10% acima da media
--   - Preco Alto:          mais de 10% acima da media de 30 dias (> +10%)
--
-- Tendencia recente (ultimos 7 dias vs 7 dias anteriores):
--   - Em alta:  media dos ultimos 7 dias mais de 3% acima dos 7 dias anteriores
--   - Em queda: media dos ultimos 7 dias mais de 3% abaixo dos 7 dias anteriores
--   - Estavel:  variacao entre -3% e +3%

-- Visao historica geral por rota (menor preco, media, maximo e registros)

SELECT
    r.origem || ' -> ' || r.destino AS rota,
    COUNT(p.id) AS total_registros,
    MIN(p.data) AS primeira_data,
    MAX(p.data) AS ultima_data,
    ROUND(MIN(p.preco), 2) AS menor_preco,
    ROUND(AVG(p.preco), 2) AS preco_medio,
    ROUND(MAX(p.preco), 2) AS maior_preco
FROM precos p
JOIN voos v ON v.id = p.voo_id
JOIN rotas r ON r.id = v.rota_id
GROUP BY r.id
ORDER BY rota;


--Preco medio e menor preco apenas dos ultimos 30 dias por rota (CTEs)

WITH base AS (
    SELECT
        r.id AS rota_id,
        r.origem || ' -> ' || r.destino AS rota,
        p.data,
        p.preco
    FROM precos p
    JOIN voos v ON v.id = p.voo_id
    JOIN rotas r ON r.id = v.rota_id
),
ultima_data_rota AS (
    SELECT
        rota_id,
        MAX(data) AS ultima_data
    FROM base
    GROUP BY rota_id
)
SELECT
    b.rota,
    u.ultima_data,
    COUNT(*) AS registros_30d,
    ROUND(MIN(b.preco), 2) AS menor_30d,
    ROUND(AVG(b.preco), 2) AS media_30d,
    ROUND(MAX(b.preco), 2) AS maior_30d
FROM base b
JOIN ultima_data_rota u ON u.rota_id = b.rota_id
WHERE b.data > date(u.ultima_data, '-30 days')
GROUP BY b.rota_id
ORDER BY b.rota;

--    preco atual, menor historico, media 30d, classificacao de "bom preco" e tendencia recente

WITH base AS (
    SELECT
        r.id AS rota_id,
        r.origem || ' -> ' || r.destino AS rota,
        p.data,
        p.preco
    FROM precos p
    JOIN voos v ON v.id = p.voo_id
    JOIN rotas r ON r.id = v.rota_id
),
ultima_data_rota AS (
    SELECT
        rota_id,
        MAX(data) AS ultima_data
    FROM base
    GROUP BY rota_id
),
resumo AS (
    SELECT
        b.rota_id,
        b.rota,
        u.ultima_data,
        COUNT(CASE WHEN b.data > date(u.ultima_data, '-30 days') THEN 1 END) AS qtd_30d,
        ROUND(MIN(CASE WHEN b.data = u.ultima_data THEN b.preco END), 2) AS preco_atual,
        ROUND(MIN(b.preco), 2) AS menor_historico,
        ROUND(AVG(CASE WHEN b.data > date(u.ultima_data, '-30 days') THEN b.preco END), 2) AS media_30d,
        AVG(CASE WHEN b.data > date(u.ultima_data, '-7 days') THEN b.preco END) AS media_7d,
        AVG(CASE
            WHEN b.data <= date(u.ultima_data, '-7 days')
             AND b.data > date(u.ultima_data, '-14 days')
            THEN b.preco
        END) AS media_7d_ant
    FROM base b
    JOIN ultima_data_rota u ON u.rota_id = b.rota_id
    GROUP BY b.rota_id
)
SELECT
    rota,
    ultima_data,
    preco_atual,
    menor_historico,
    media_30d,
    ROUND(((preco_atual - media_30d) / media_30d) * 100, 1) AS diferenca_pct,
    CASE
        WHEN qtd_30d < 10 THEN 'Dados insuficientes'
        WHEN preco_atual <= media_30d * 0.90 THEN 'Preco Otimo'
        WHEN preco_atual <= media_30d * 1.10 THEN 'Preco Justo'
        ELSE 'Preco Alto'
    END AS classificacao,
    ROUND(((media_7d - media_7d_ant) / media_7d_ant) * 100, 1) AS variacao_7d_pct,
    CASE
        WHEN media_7d IS NULL OR media_7d_ant IS NULL THEN 'Sem historico'
        WHEN ((media_7d - media_7d_ant) / media_7d_ant) > 0.03 THEN 'Em alta'
        WHEN ((media_7d - media_7d_ant) / media_7d_ant) < -0.03 THEN 'Em queda'
        ELSE 'Estavel'
    END AS tendencia
FROM resumo
ORDER BY diferenca_pct ASC;
