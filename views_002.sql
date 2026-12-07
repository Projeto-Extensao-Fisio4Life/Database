USE fisio4life;

-- =====================================================
-- 1. MÉTRICA FATURAMENTO MENSAL + VARIAÇÃO PERCENTUAL
-- =====================================================

CREATE OR REPLACE VIEW vw_faturamento_mensal AS

-- Primeira Tabela Temp: FATURAMENTO
-- Responsável por calcular o faturamento de cada mês
WITH faturamento AS (

    SELECT
        -- Extrai o ano da data em que o pagamento foi concluído
        YEAR(data_concluida) AS ano,

        -- Extrai o mês da data em que o pagamento foi concluído
        MONTH(data_concluida) AS mes,

        -- Soma os valores de todos os pagamentos realizados no mês
        SUM(valor) AS receita_mensal,

        -- Conta quantos pagamentos foram realizados no mês
        COUNT(id_pagamento) AS quantidade_pagamentos

    FROM pagamento

    -- Considera somente os pagamentos realizados e com data de conclusão
    WHERE status_pagamento = 1
      AND data_concluida IS NOT NULL

    -- Agrupa os pagamentos por ano e mês
    GROUP BY
        YEAR(data_concluida),
        MONTH(data_concluida)

),

-- Segunda Tabela Temp: EVOLUÇÃO
-- Responsável por recuperar o faturamento do mês anterior,
-- permitindo comparar a receita entre os meses
evolucao AS (

    SELECT
        ano,
        mes,
        receita_mensal,
        quantidade_pagamentos,

        -- LAG() acessa o valor da linha anterior
        LAG(receita_mensal) OVER (
            ORDER BY ano, mes
        ) AS receita_mes_anterior

    FROM faturamento

)

-- SELECT PRINCIPAL
-- Apresenta os dados do faturamento e calcula
-- a variação percentual em relação ao mês anterior.
SELECT
    ano,
    mes,
    -- Formata o período no padrão MM/AAAA
    CONCAT(
        LPAD(mes, 2, '0'),
        '/',
        ano
    ) AS periodo,

    -- Valor total recebido no mês
    receita_mensal,

    -- Quantidade de pagamentos realizados no mês
    quantidade_pagamentos,

    -- Valor recebido no mês anterior
    receita_mes_anterior,

    -- Calcula a variação percentual entre o mês atual e o anterior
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

-- CONSULTAR FATURAMENTO

SELECT *
FROM vw_faturamento_mensal
ORDER BY ano, mes;

-- /////////////////////////////////////////////////////////////////////////////////////

-- =====================================================
-- 2. % Usuários Ativos Agendando - Taxa de Conversão em Agenda
-- Prontuário: Em andamento
-- Paciente com prontuário EM_ANDAMENTO e com agendamento: usuário ativo.
-- Paciente com prontuário EM_ANDAMENTO, mas sem agendamento: usuário inativo.
-- =====================================================

CREATE OR REPLACE VIEW vw_usuarios_ativos_agendando AS

WITH classificacao AS (

    SELECT
        p.id_paciente,
        -- EXISTS verifica se existe pelo menos
        -- um agendamento ativo para o paciente.
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM agendamento a
                WHERE a.fk_paciente = p.id_paciente
                -- Considera apenas agendamentos ativos
                AND a.status_agendamento = 1
            )
            THEN 'ATIVO'
            ELSE 'INATIVO'
        END AS classificacao_usuario
    FROM paciente p
    -- Relaciona o paciente ao seu usuário ativo
    INNER JOIN usuario u
        ON u.id_usuario = p.fk_usuario
        AND u.status_usuario = 1
    -- Relaciona o paciente ao seu prontuário
    INNER JOIN prontuario pr
        ON pr.fk_paciente = p.id_paciente
    -- Considera somente prontuários em andamento
    WHERE pr.status_prontuario = 'EM_ANDAMENTO'
)

-- SELECT PRINCIPAL
-- Conta os pacientes ativos e inativos
-- e calcula a taxa de conversão em agenda.
SELECT
    COUNT(*) AS total_pacientes,
    SUM(
        CASE
            WHEN classificacao_usuario = 'ATIVO'
            THEN 1
            ELSE 0
        END
    ) AS usuarios_ativos,
    SUM(
        CASE
            WHEN classificacao_usuario = 'INATIVO'
            THEN 1
            ELSE 0
        END
    ) AS usuarios_inativos,
    ROUND(
        (
            SUM(
                CASE
                    WHEN classificacao_usuario = 'ATIVO'
                    THEN 1
                    ELSE 0
                END
            ) / NULLIF(COUNT(*), 0)
        ) * 100,
        2
    ) AS percentual_conversao
FROM classificacao;

-- CONSULTA DA VIEW

SELECT *
FROM vw_usuarios_ativos_agendando;

-- /////////////////////////////////////////////////////////////////////////////////////

-- =====================================================
-- 3. Índice de Concentração por Fisioterapeuta
-- =====================================================

CREATE OR REPLACE VIEW vw_concentracao_fisioterapeuta AS

-- Conta pacientes distintos e agendamentos
-- de cada fisioterapeuta por clínica.
WITH distribuicao AS (
    SELECT
        a.fk_clinica,
        f.id_fisioterapeuta,
        u.nome AS fisioterapeuta,
        f.crefito AS crefito,
        COUNT(DISTINCT a.fk_paciente) AS total_pacientes,
        COUNT(a.id_agendamento) AS total_agendamentos
    FROM fisioterapeuta f
    INNER JOIN usuario u
        ON u.id_usuario = f.fk_usuario
    LEFT JOIN agendamento a
        ON a.fk_fisioterapeuta = f.id_fisioterapeuta
        AND a.status_agendamento = 1
    GROUP BY
        a.fk_clinica,
        f.id_fisioterapeuta,
        u.nome,
        f.crefito
)
SELECT
    fk_clinica,
    id_fisioterapeuta,
    fisioterapeuta,
    crefito,
    total_pacientes,
    total_agendamentos,
    -- Percentual de pacientes na carteira
    ROUND(
        total_pacientes * 100.0 /
        NULLIF(SUM(total_pacientes) OVER (), 0),
        2
    ) AS percentual_carteira,
    -- Percentual de participação nos agendamentos
    ROUND(
        total_agendamentos * 100.0 /
        NULLIF(SUM(total_agendamentos) OVER (), 0),
        2
    ) AS percentual_consultas

FROM distribuicao;

-- CONSULTA DA VIEW

SELECT *
FROM vw_concentracao_fisioterapeuta;

-- /////////////////////////////////////////////////////////////////////////////////////

-- =====================================================
-- 4. Satisfação & Renovação de Pacotes
-- =====================================================

CREATE OR REPLACE VIEW vw_satisfacao_renovacao AS

WITH indicadores_paciente AS (

    SELECT
        p.id_paciente,
        u.nome AS nome_paciente,

        -- Quantidade total de serviços contratados
        COUNT(sc.id_servico_contratado) AS total_servicos,

        -- Quantidade de serviços concluídos
        SUM(
            CASE
                WHEN sc.status_servico = 'CONCLUIDO'
                THEN 1
                ELSE 0
            END
        ) AS servicos_concluidos,

        -- Quantidade de serviços em andamento
        SUM(
            CASE
                WHEN sc.status_servico = 'EM_ANDAMENTO'
                THEN 1
                ELSE 0
            END
        ) AS servicos_em_andamento,

        -- Quantidade de serviços cancelados
        SUM(
            CASE
                WHEN sc.status_servico = 'CANCELADO'
                THEN 1
                ELSE 0
            END
        ) AS servicos_cancelados,

        -- Verifica se o paciente possui algum serviço concluído
        MAX(
            CASE
                WHEN sc.status_servico = 'CONCLUIDO'
                THEN 1
                ELSE 0
            END
        ) AS possui_servico_concluido

    FROM paciente p

    INNER JOIN usuario u
        ON u.id_usuario = p.fk_usuario
        AND u.status_usuario = 1

    INNER JOIN prontuario pr
        ON pr.fk_paciente = p.id_paciente
        AND pr.status_prontuario = 'EM_ANDAMENTO'

    INNER JOIN servico_contratado sc
        ON sc.fk_paciente = p.id_paciente

    GROUP BY
        p.id_paciente,
        u.nome
),

classificacao AS (

    SELECT
        id_paciente,
        nome_paciente,
        total_servicos,
        servicos_concluidos,
        servicos_em_andamento,
        servicos_cancelados,

        -- Serviços positivos:
        -- Concluídos e em andamento quando existe
        -- pelo menos outro serviço concluído.
        servicos_concluidos
        +
        CASE
            WHEN possui_servico_concluido = 1
            THEN servicos_em_andamento
            ELSE 0
        END AS servicos_positivos,

        -- Serviços negativos: cancelados
        servicos_cancelados AS servicos_negativos,

        -- Serviços em andamento sem histórico concluído
        CASE
            WHEN possui_servico_concluido = 0
            THEN servicos_em_andamento
            ELSE 0
        END AS servicos_neutros,

        -- Considera renovação quando existem
        -- pelo menos dois serviços não cancelados
        -- e pelo menos um deles foi concluído.
        CASE
            WHEN total_servicos - servicos_cancelados > 1
                 AND possui_servico_concluido = 1
            THEN 1
            ELSE 0
        END AS realizou_renovacao

    FROM indicadores_paciente
)

SELECT

    COUNT(*) AS total_pacientes,
    SUM(total_servicos) AS total_servicos_contratados,
    SUM(servicos_positivos) AS total_servicos_positivos,
    SUM(servicos_negativos) AS total_servicos_negativos,
    SUM(servicos_neutros) AS total_servicos_neutros,
    SUM(realizou_renovacao) AS pacientes_com_renovacao,

    -- Percentual de renovação entre os pacientes
    ROUND(
        SUM(realizou_renovacao) * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS percentual_renovacao,

    -- Percentual de serviços positivos
    ROUND(
        SUM(servicos_positivos) * 100.0
        / NULLIF(SUM(total_servicos), 0),
        2
    ) AS percentual_servicos_positivos,

    -- Percentual de serviços negativos
    ROUND(
        SUM(servicos_negativos) * 100.0
        / NULLIF(SUM(total_servicos), 0),
        2
    ) AS percentual_servicos_negativos

FROM classificacao;

SELECT *
FROM vw_satisfacao_renovacao;
