USE fisio4life_test;

-- =====================================================
-- 1. MÉTRICA FATURAMENTO MENSAL + VARIAÇÃO PERCENTUAL
-- Arquivo mantido por compatibilidade: views_002.sql já
-- recria esta view (e as demais). Executar qualquer um
-- dos dois na ordem produz o mesmo resultado.
-- =====================================================

CREATE OR REPLACE VIEW vw_faturamento_mensal AS

WITH faturamento AS (

    SELECT
        YEAR(data_concluida) AS ano,
        MONTH(data_concluida) AS mes,
        SUM(valor) AS receita_mensal,
        COUNT(id_pagamento) AS quantidade_pagamentos

    FROM pagamento

    -- Considera somente os pagamentos realizados e com data de conclusão
    WHERE status_pagamento = 1
      AND data_concluida IS NOT NULL

    GROUP BY
        YEAR(data_concluida),
        MONTH(data_concluida)

),

evolucao AS (

    SELECT
        ano,
        mes,
        receita_mensal,
        quantidade_pagamentos,
        LAG(receita_mensal) OVER (
            ORDER BY ano, mes
        ) AS receita_mes_anterior

    FROM faturamento

)

SELECT
    ano,
    mes,
    CONCAT(
        LPAD(mes, 2, '0'),
        '/',
        ano
    ) AS periodo,
    receita_mensal,
    quantidade_pagamentos,
    receita_mes_anterior,
    CASE
        WHEN receita_mes_anterior IS NULL
             OR receita_mes_anterior = 0
        THEN NULL
        ELSE ROUND(
            (
                (receita_mensal - receita_mes_anterior)
                / receita_mes_anterior
            ) * 100,
            2
        )
    END AS variacao_percentual

FROM evolucao;

SELECT *
FROM vw_faturamento_mensal
ORDER BY ano, mes;
