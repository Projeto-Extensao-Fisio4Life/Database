-- ------------------------------------------------------------------------------------------------------------------------
-- INSERTS AMPLIADOS PARA CENÁRIOS DE TESTE:
-- ------------------------------------------------------------------------------------------------------------------------

USE fisio4life;

-- -----------------------------------------------------
-- 1. ENDEREÇOS (1 a 8: clínicas e usuários)
-- -----------------------------------------------------
INSERT INTO endereco (logradouro, numero, bairro, cidade, estado, cep) VALUES
('Rua Domingos de Morais', 1200, 'Vila Mariana', 'São Paulo', 'SP', '04010200'),
('Av. Paulista', 1578, 'Bela Vista', 'São Paulo', 'SP', '01310200'),
('Rua Vergueiro', 2500, 'Vila Mariana', 'São Paulo', 'SP', '04101000'),
('Rua Humberto I', 450, 'Vila Mariana', 'São Paulo', 'SP', '04018030'),
('Rua França Pinto', 310, 'Vila Mariana', 'São Paulo', 'SP', '04016001'),
('Rua Sena Madureira', 820, 'Vila Clementino', 'São Paulo', 'SP', '04021001'),
('Rua Loefgreen', 1420, 'Vila Clementino', 'São Paulo', 'SP', '04040030'),
('Rua Botucatu', 740, 'Vila Clementino', 'São Paulo', 'SP', '04023062');

-- -----------------------------------------------------
-- 2. CLÍNICAS (id 1 e 2)
-- telefone: (xx)xxxx-xxxx (12 chars) | celular: (yy)yyyyy-yyyy (14 chars)
-- -----------------------------------------------------
INSERT INTO clinica (fk_endereco, nome, cnpj, telefone, celular, email, capacidade_simultanea) VALUES
(1, 'Fisio4Life Vila Mariana', '12345678000190', '(11)5571-1000', '(11)99999-1000', 'vilamariana@fisio4life.com.br', 4),
(2, 'Fisio4Life Paulista', '12345678000271', '(11)3285-2000', '(11)99999-2000', 'paulista@fisio4life.com.br', 2);

-- -----------------------------------------------------
-- 3. USUÁRIOS (1: dono, 2 e 3: fisioterapeutas, 4 a 9: pacientes)
-- telefone: (xx)xxxx-xxxx (12 chars) | celular: (yy)yyyyy-yyyy (14 chars)
-- -----------------------------------------------------
INSERT INTO usuario (fk_endereco, nome, data_nascimento, telefone, celular, email, senha, tipo_usuario, status_usuario) VALUES
(3, 'Carlos Eduardo Almeida', '1982-04-15', '(11)5081-3000', '(11)99999-3000', 'dono@fisio4life.com.br', '$2a$10$abcdefghijklmnopqrstuv', 'DONO_CLINICA', 1),
(4, 'Dra. Marina Costa', '1990-08-22', '(11)5081-4000', '(11)99999-4000', 'marina.fisio@fisio4life.com.br', '$2a$10$abcdefghijklmnopqrstuv', 'FISIOTERAPEUTA', 1),
(5, 'Dr. Rafael Mendes', '1988-11-10', '(11)5081-5000', '(11)99999-5000', 'rafael.fisio@fisio4life.com.br', '$2a$10$abcdefghijklmnopqrstuv', 'FISIOTERAPEUTA', 1),
(3, 'Lucas Henrique Silva', '1995-03-12', '(11)5081-6000', '(11)99999-6000', 'lucas.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1),
(4, 'Beatriz Souza Lima', '1992-07-05', '(11)5081-7000', '(11)99999-7000', 'beatriz.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1),
(5, 'Thiago Oliveira Rocha', '1985-01-30', NULL, '(11)99999-8000', 'thiago.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1),
(6, 'Camila Ferreira Dias', '1999-09-18', '(11)5081-9000', '(11)99999-9000', 'camila.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1),
(7, 'Fernanda Alves Costa', '1994-06-21', '(11)5081-1100', '(11)99999-1100', 'fernanda.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1),
(8, 'Gabriel Martins Pinto', '1991-12-03', '(11)5081-1200', '(11)99999-1200', 'gabriel.paciente@email.com', '$2a$10$abcdefghijklmnopqrstuv', 'PACIENTE', 1);

-- -----------------------------------------------------
-- 4. FISIOTERAPEUTAS (id 1: Marina limite 3, id 2: Rafael limite 3)
-- -----------------------------------------------------
INSERT INTO fisioterapeuta (fk_usuario, crefito, especialidade, cnpj, limite_pacientes_simultaneos) VALUES
(2, '312345F', 'Ortopedia e Traumatologia', '23456789000111', 3),
(3, '365432F', 'Reabilitação Esportiva', '34567890000122', 3);

-- -----------------------------------------------------
-- 5. PACIENTES
--   id 1 (Lucas): permite_atendimento_grupo = 1 (cenário feliz grupo)
--   id 2 (Beatriz): permite_atendimento_grupo = 1 (cenário feliz grupo)
--   id 3 (Thiago): permite_atendimento_grupo = 0 (cenário triste grupo: não aceita grupo)
--   id 4 (Camila): permite_atendimento_grupo = 1 (cenário feliz grupo)
--   id 5 (Fernanda): permite_atendimento_grupo = 1 (3º paciente no mesmo horário)
--   id 6 (Gabriel): permite_atendimento_grupo = 0 (bloqueia entrada em horário já ocupado/grupo)
-- -----------------------------------------------------
INSERT INTO paciente (fk_usuario, fk_fisioterapeuta_responsavel, cpf, permite_atendimento_grupo) VALUES
(4, 1, '11122233344', 1),
(5, 1, '22233344455', 1),
(6, 2, '33344455566', 0),
(7, 2, '44455566677', 1),
(8, 1, '55566677788', 1),
(9, 1, '66677788899', 0);

-- -----------------------------------------------------
-- 6. AGENDA DO FISIOTERAPEUTA (SEMANAL e SUBSTITUIR)
-- Nota: dia_semana segue 1=Domingo ... 7=Sábado (2=Segunda, 3=Terça, 4=Quarta)
-- -----------------------------------------------------
INSERT INTO agenda_fisioterapeuta (fk_fisioterapeuta, fk_clinica, data_agenda, dia_semana, hora_inicio, hora_fim, tipo_regra) VALUES
(1, 1, NULL, 2, '08:00:00', '18:00:00', 'SEMANAL'),
(1, 2, NULL, 3, '09:00:00', '13:00:00', 'SEMANAL'),
(1, 1, '2026-12-07', NULL, '14:00:00', '16:00:00', 'SUBSTITUIR'),
(2, 1, NULL, 2, '08:00:00', '18:00:00', 'SEMANAL'),
(2, 1, NULL, 4, '10:00:00', '17:00:00', 'SEMANAL');

-- -----------------------------------------------------
-- 7. BLOQUEIOS DE AGENDA (COMPROMISSO, FERIAS, FOLGA)
-- -----------------------------------------------------
INSERT INTO bloqueio_agenda (fk_fisioterapeuta, fk_clinica, data_inicio, data_fim, dia_inteiro, tipo_bloqueio) VALUES
(1, 1, '2026-12-07 08:00:00', '2026-12-07 12:00:00', 0, 'COMPROMISSO'),
(1, NULL, '2026-12-14 00:00:00', '2026-12-14 23:59:59', 1, 'FERIAS'),
(2, 1, '2026-12-09 13:00:00', '2026-12-09 15:00:00', 0, 'FOLGA');

-- -----------------------------------------------------
-- 8. SERVIÇOS E SERVIÇOS CONTRATADOS
--   id 1: Lucas -> 10 sessões, 2 utilizadas (EM_ANDAMENTO)
--   id 2: Beatriz -> 10 sessões, 1 utilizada (EM_ANDAMENTO)
--   id 3: Thiago -> 5 sessões, 5 utilizadas (CONCLUIDO)
--   id 4: Lucas -> 5 sessões, 5 utilizadas (CONCLUIDO)
--   id 5: Camila -> 5 sessões, 4 utilizadas (EM_ANDAMENTO)
--   id 6: Beatriz -> 5 sessões, 0 utilizadas (CANCELADO)
--   id 7: Fernanda -> 10 sessões, 0 utilizadas (EM_ANDAMENTO)
--   id 8: Gabriel -> 5 sessões, 0 utilizadas (EM_ANDAMENTO)
-- -----------------------------------------------------
INSERT INTO servico (valor_sessao, nome, quantidade_sessoes, tipo, status_servico) VALUES
(280.00, 'Sessão Avulsa Fisioterapia', 1, 'AVULSO', 1),
(250.00, 'Pacote 10 Sessões', 10, 'PACOTE', 1),
(265.00, 'Pacote 5 Sessões', 5, 'PACOTE', 1);

INSERT INTO servico_contratado (fk_paciente, fk_servico, sessoes_contratadas, sessoes_utilizadas, data_hora, status_servico, observacao) VALUES
(1, 2, 10, 2, '2026-10-05 10:00:00', 'EM_ANDAMENTO', 'Pacote inicial em andamento'),
(2, 2, 10, 1, '2026-11-02 14:30:00', 'EM_ANDAMENTO', 'Atendimento em grupo liberado'),
(3, 3, 5, 5, '2026-09-10 09:00:00', 'CONCLUIDO', 'Saldo esgotado'),
(1, 3, 5, 5, '2026-08-01 09:00:00', 'CONCLUIDO', 'Ciclo anterior concluído'),
(4, 3, 5, 4, '2026-11-01 08:30:00', 'EM_ANDAMENTO', 'Quase concluindo o pacote'),
(2, 3, 5, 0, '2026-10-15 11:00:00', 'CANCELADO', 'Contrato cancelado sem consumo'),
(5, 2, 10, 0, '2026-11-20 09:00:00', 'EM_ANDAMENTO', 'Pacote novo para grupo'),
(6, 3, 5, 0, '2026-11-21 10:00:00', 'EM_ANDAMENTO', 'Sem permissão para grupo');

-- -----------------------------------------------------
-- 9. AGENDAMENTOS E SESSÕES
-- Cenário de 3 agendamentos no mesmo horário (2026-11-30 09:00:00 - 10:00:00, Marina, clínica 1):
--   ag 7: Lucas (grupo=1) - ATIVO
--   ag 8: Beatriz (grupo=1) - ATIVO
--   ag 9: Fernanda (grupo=1) - ATIVO (3º agendamento válido no mesmo horário)
-- -----------------------------------------------------
INSERT INTO agendamento (fk_clinica, fk_fisioterapeuta, fk_paciente, fk_servico_contratado, data_agendamento, hora_inicio, hora_fim, status_agendamento, observacao) VALUES
(1, 1, 1, 1, '2026-11-09', '10:00:00', '11:00:00', 1, 'Sessão realizada 1'),
(1, 1, 2, 2, '2026-11-16', '10:00:00', '11:00:00', 1, 'Sessão realizada paciente grupo'),
(1, 1, 1, 1, '2026-12-07', '14:00:00', '15:00:00', 1, 'Agendamento futuro na janela SUBSTITUIR'),
(1, 2, 4, 5, '2026-11-18', '10:00:00', '11:00:00', 1, 'Falta com cobrança'),
(1, 2, 4, 5, '2026-11-25', '10:00:00', '11:00:00', 0, 'Agendamento cancelado sem cobrança'),
(1, 2, 3, 3, '2026-11-23', '09:00:00', '10:00:00', 0, 'Agendamento cancelado de contrato concluído'),
(1, 1, 1, 1, '2026-11-30', '09:00:00', '10:00:00', 1, 'Grupo 1/3 - Lucas'),
(1, 1, 2, 2, '2026-11-30', '09:00:00', '10:00:00', 1, 'Grupo 2/3 - Beatriz'),
(1, 1, 5, 7, '2026-11-30', '09:00:00', '10:00:00', 1, 'Grupo 3/3 - Fernanda');

INSERT INTO sessao (fk_agendamento, fk_servico_contratado, data_sessao, tipo_sessao, descricao, status_sessao, gera_cobranca, pago) VALUES
(1, 1, '2026-11-09 10:00:00', 'AVALIACAO', 'Avaliação cinético-funcional inicial do joelho direito.', 'REALIZADA', 1, 1),
(2, 2, '2026-11-16 10:00:00', 'TRATAMENTO', 'Exercícios de mobilidade e fortalecimento em grupo.', 'REALIZADA', 1, 1),
(4, 5, '2026-11-18 10:00:00', 'TRATAMENTO', 'Falta registrada com cobrança aplicada.', 'FALTA', 1, 0),
(5, 5, '2026-11-25 10:00:00', 'TRATAMENTO', 'Sessão cancelada sem cobrança, contrato segue EM_ANDAMENTO.', 'CANCELADA', 0, 0);

-- -----------------------------------------------------
-- 10. PRONTUÁRIO, DOCUMENTOS, EVOLUÇÃO, ESCALAS E EXERCÍCIOS
-- -----------------------------------------------------
INSERT INTO prontuario (fk_paciente, data_abertura, status_prontuario, observacao_inicial) VALUES
(1, '2026-08-01 08:30:00', 'EM_ANDAMENTO', 'Queixa principal: dor patelofemoral.'),
(2, '2026-11-02 14:00:00', 'EM_ANDAMENTO', 'Reabilitação pós-entorse de tornozelo.'),
(3, '2026-09-10 08:45:00', 'EM_ANDAMENTO', 'Acompanhamento lombar.'),
(4, '2026-11-01 08:00:00', 'EM_ANDAMENTO', 'Reabilitação de ombro e coluna cervical.'),
(5, '2026-11-20 09:00:00', 'EM_ANDAMENTO', 'Condicionamento funcional em grupo.'),
(6, '2026-11-21 10:00:00', 'EM_ANDAMENTO', 'Atendimento individual sem grupo.');

INSERT INTO documento_prontuario (fk_prontuario, nome_arquivo, tipo_documento, s3_key, url_documento, data_upload) VALUES
(1, 'laudo_rm_joelho.pdf', 'LAUDO_IMAGEM', 'prontuarios/1/laudo_rm_joelho.pdf', 'https://s3.amazonaws.com/fisio4life-test/prontuarios/1/laudo_rm_joelho.pdf', '2026-11-08 16:00:00'),
(4, 'exame_rx_ombro.pdf', 'LAUDO_IMAGEM', 'prontuarios/4/exame_rx_ombro.pdf', 'https://s3.amazonaws.com/fisio4life-test/prontuarios/4/exame_rx_ombro.pdf', '2026-11-15 09:30:00');

INSERT INTO evolucao (fk_sessao, fk_prontuario, data_evolucao, conduta, avaliacao, observacao) VALUES
(1, 1, '2026-11-09 11:05:00', 'Mobilização patelar, crioterapia e fortalecimento de quadríceps.', 'Redução de dor EVA 6 para 4.', 'Boa tolerância ao esforço.'),
(2, 2, '2026-11-16 11:10:00', 'Treino proprioceptivo e fortalecimento de fibulares.', 'Melhora de estabilidade articular.', 'Sem dor durante exercícios.');

INSERT INTO escala (nome, descricao) VALUES
('EVA', 'Escala Visual Analógica de Dor'),
('KOOS', 'Avaliação de joelho e qualidade de vida');

INSERT INTO escala_perguntas (fk_escala, titulo_pergunta, tipo_dado) VALUES
(1, 'Nível de dor em repouso (0 a 10)', 'INTEGER'),
(1, 'Nível de dor ao esforço (0 a 10)', 'INTEGER');

INSERT INTO escala_prontuario (fk_prontuario, fk_escala, data_resposta) VALUES
(1, 1, '2026-11-09 09:50:00'),
(2, 1, '2026-11-16 09:45:00');

INSERT INTO escala_respostas (fk_escala_prontuario, fk_escala_perguntas, valor_resposta) VALUES
(1, 1, '2'),
(1, 2, '6'),
(2, 1, '1'),
(2, 2, '4');

INSERT INTO exercicio (categoria, nome) VALUES
('Fortalecimento', 'Agachamento isométrico na parede'),
('Mobilidade', 'Alongamento de isquiotibiais'),
('Estabilidade', 'Prancha frontal com apoio de cotovelos');

INSERT INTO exercicio_passado (fk_exercicio, fk_evolucao, segmento, quantidade_series, quantidade_repeticoes, carga, tempo, local) VALUES
(1, 1, 'Membro inferior direito', 3, 12, 5, '00:05:00', 'Clinica Vila Mariana'),
(2, 1, 'Cadeia posterior', 3, 30, 0, '00:03:00', 'Domicilio'),
(3, 2, 'Core e estabilizadores', 3, 15, 0, '00:04:00', 'Clinica Vila Mariana');

-- -----------------------------------------------------
-- 11. PAGAMENTOS (pagos e pendentes para testar faturamento e inadimplência/pendência)
-- -----------------------------------------------------
INSERT INTO pagamento (fk_paciente, fk_servico, valor, forma_pagamento, status_pagamento, data_concluida) VALUES
(1, 3, 1325.00, 'PIX', 1, '2026-10-05 10:15:00'),
(1, 2, 250.00, 'CARTAO_CREDITO', 1, '2026-11-05 11:00:00'),
(2, 2, 250.00, 'PIX', 1, '2026-11-10 15:20:00'),
(3, 1, 280.00, 'PIX', 0, NULL),
(4, 3, 1325.00, 'CARTAO_DEBITO', 1, '2026-11-01 08:40:00'),
(4, 1, 280.00, 'PIX', 0, NULL);