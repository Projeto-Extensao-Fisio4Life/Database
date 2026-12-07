CREATE DATABASE IF NOT EXISTS fisio4life
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE fisio4life;

-- -----------------------------------------------------
-- Tabela: endereco
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS endereco (
  id_endereco INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  logradouro VARCHAR(45) NOT NULL, -- Tipo e nome da via
  numero INT NOT NULL, -- Número do local
  bairro VARCHAR(45) NOT NULL, -- Bairro
  cidade VARCHAR(45) NOT NULL, -- Cidade
  estado VARCHAR(2) NOT NULL, -- Sigla do estado (UF)
  cep VARCHAR(45) NOT NULL -- CEP
);

-- -----------------------------------------------------
-- Tabela: usuario
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS usuario (
  id_usuario INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_endereco INT NOT NULL, -- Foreign key para vincular endereço
  nome VARCHAR(255) NOT NULL, -- Nome completo do usuário
  data_nascimento DATE NOT NULL, -- Data de nascimento
  telefone VARCHAR(14), -- Número de telefone
  celular VARCHAR(14) NOT NULL, -- Número do celular
  email VARCHAR(120) NOT NULL UNIQUE, -- Endereço digital
  senha VARCHAR(60) NOT NULL, -- Senha de acesso
  tipo_usuario VARCHAR(45) NOT NULL, -- Tipo de usuário: 'DONO_CLINICA', 'FISIOTERAPEUTA', 'PACIENTE'
  data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Data de cadastro
  status_usuario TINYINT NOT NULL DEFAULT 1, -- Indica se está ativo ou inativo
  CONSTRAINT fk_usuario_endereco FOREIGN KEY (fk_endereco) REFERENCES endereco (id_endereco),
  CONSTRAINT chk_tipo_usuario CHECK (tipo_usuario IN ('DONO_CLINICA', 'FISIOTERAPEUTA', 'PACIENTE'))
);

-- -----------------------------------------------------
-- Tabela: fisioterapeuta
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS fisioterapeuta (
  id_fisioterapeuta INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_usuario INT NOT NULL UNIQUE, -- Referência à tabela de usuario
  crefito VARCHAR(10) NOT NULL UNIQUE, -- Registro profissional CREFITO
  especialidade VARCHAR(45) NOT NULL, -- Especialidade técnica
  cnpj VARCHAR(14) NOT NULL UNIQUE, -- CNPJ
  limite_pacientes_simultaneos INT NOT NULL DEFAULT 2, -- Limite de pacientes atendidos simultaneamente
  CONSTRAINT fk_fisioterapeuta_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario (id_usuario)
);

-- -----------------------------------------------------
-- Tabela: paciente
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS paciente (
  id_paciente INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_usuario INT NOT NULL UNIQUE, -- Foreign key para vincular usuario
  fk_fisioterapeuta_responsavel INT NULL, -- Foreign key para o fisioterapeuta responsável/vinculado
  cpf VARCHAR(11) NOT NULL UNIQUE, -- Cadastro de Pessoa Fisica (CPF)
  permite_atendimento_grupo TINYINT NOT NULL DEFAULT 0, -- Permite atendimento individual ou em grupo
  CONSTRAINT fk_paciente_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario (id_usuario),
  CONSTRAINT fk_paciente_fisio_resp FOREIGN KEY (fk_fisioterapeuta_responsavel) REFERENCES fisioterapeuta (id_fisioterapeuta)
);

-- -----------------------------------------------------
-- Tabela: clinica
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS clinica (
  id_clinica INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_endereco INT NOT NULL UNIQUE, -- Foreign key para vincular endereco
  nome VARCHAR(255) NOT NULL, -- Nome da clínica
  cnpj VARCHAR(14) NOT NULL UNIQUE, -- Cadastro Nacional da Pessoa Jurídica (CNPJ)
  telefone VARCHAR(14), -- Número de telefone
  celular VARCHAR(14) NOT NULL, -- Número do celular
  email VARCHAR(120) NOT NULL, -- Endereço digital
  capacidade_simultanea INT NOT NULL DEFAULT 6, -- Capacidade de atendimento simultâneo da unidade
  CONSTRAINT fk_clinica_endereco FOREIGN KEY (fk_endereco) REFERENCES endereco (id_endereco)
);

-- -----------------------------------------------------
-- Tabela: agenda_fisioterapeuta
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS agenda_fisioterapeuta (
  id_agenda_fisioterapeuta INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_fisioterapeuta INT NOT NULL, -- Referência à tabela de fisioterapeuta
  fk_clinica INT NOT NULL, -- Referência à tabela de clinica
  data_agenda DATE NULL, -- Data específica para exceções (NULL quando regra é SEMANAL)
  dia_semana INT NULL, -- Dia da semana para regras SEMANAL (NULL quando exceção por data)
  hora_inicio TIME NOT NULL, -- Horário de início
  hora_fim TIME NOT NULL, -- Horário de término
  tipo_regra VARCHAR(20) NOT NULL, -- Tipo de regra: 'SEMANAL' ou 'SUBSTITUIR'
  CONSTRAINT fk_fisioterapeuta_agenda FOREIGN KEY (fk_fisioterapeuta) REFERENCES fisioterapeuta (id_fisioterapeuta),
  CONSTRAINT fk_clinica_agenda FOREIGN KEY (fk_clinica) REFERENCES clinica (id_clinica),
  CONSTRAINT chk_tipo_regra_agenda CHECK (tipo_regra IN ('SEMANAL', 'SUBSTITUIR'))
);

-- -----------------------------------------------------
-- Tabela: bloqueio_agenda
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS bloqueio_agenda (
  id_bloqueio INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_fisioterapeuta INT NOT NULL, -- Foreign key para vincular fisioterapeuta
  fk_clinica INT NULL, -- Referência à tabela de clinica (NULL quando bloqueio global)
  data_inicio DATETIME NOT NULL, -- Data e hora de início do bloqueio
  data_fim DATETIME NOT NULL, -- Data e hora de fim do bloqueio
  dia_inteiro TINYINT NOT NULL DEFAULT 1, -- 1 = Sim, 0 = Não
  tipo_bloqueio VARCHAR(45) NOT NULL, -- Tipo do bloqueio: 'COMPROMISSO', 'FERIAS', 'FOLGA'
  CONSTRAINT fk_bloqueio_fisio FOREIGN KEY (fk_fisioterapeuta) REFERENCES fisioterapeuta (id_fisioterapeuta),
  CONSTRAINT fk_clinica_bloqueio FOREIGN KEY (fk_clinica) REFERENCES clinica (id_clinica),
  CONSTRAINT chk_bloqueio_tipo CHECK (tipo_bloqueio IN ('COMPROMISSO', 'FERIAS', 'FOLGA'))
);

-- -----------------------------------------------------
-- Tabela: servico
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS servico (
  id_servico INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  valor_sessao DECIMAL(10,2) NOT NULL, -- Valor unitário de 1 sessão do serviço/pacote
  nome VARCHAR(45) NOT NULL, -- Nome do serviço
  quantidade_sessoes INT NOT NULL DEFAULT 1, -- Quantidade de sessões do serviço/pacote
  tipo VARCHAR(20) NOT NULL, -- Tipo do serviço: 'AVULSO' ou 'PACOTE'
  status_servico TINYINT NOT NULL DEFAULT 1, -- Indica se o serviço está ativo ou inativo no catálogo
  CONSTRAINT chk_servico_tipo CHECK (tipo IN ('AVULSO', 'PACOTE'))
);

-- -----------------------------------------------------
-- Tabela: servico_contratado
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS servico_contratado (
  id_servico_contratado INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_paciente INT NOT NULL, -- Identificar qual paciente contratou
  fk_servico INT NOT NULL, -- Identificar o serviço contratado
  sessoes_contratadas INT NOT NULL DEFAULT 1, -- Quantidade de sessões contratadas no vínculo
  sessoes_utilizadas INT NOT NULL DEFAULT 0, -- Quantidade de sessões já utilizadas
  data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Data e hora que o serviço foi contratado
  status_servico VARCHAR(20) NOT NULL DEFAULT 'EM_ANDAMENTO', -- Status do contrato: 'EM_ANDAMENTO', 'CONCLUIDO', 'CANCELADO'
  observacao VARCHAR(255) NULL, -- Informações complementares
  CONSTRAINT fk_paciente_serv_contratado FOREIGN KEY (fk_paciente) REFERENCES paciente (id_paciente),
  CONSTRAINT fk_servico_serv_contratado FOREIGN KEY (fk_servico) REFERENCES servico (id_servico),
  CONSTRAINT chk_servico_contratado_status CHECK (status_servico IN ('EM_ANDAMENTO', 'CONCLUIDO', 'CANCELADO'))
);

-- -----------------------------------------------------
-- Tabela: agendamento
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS agendamento (
  id_agendamento INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_clinica INT NOT NULL, -- Foreign key para vincular clinica
  fk_fisioterapeuta INT NOT NULL, -- Foreign key para vincular fisioterapeuta
  fk_paciente INT NOT NULL, -- Foreign key para vincular paciente
  fk_servico_contratado INT NOT NULL, -- Vínculo obrigatório com o contrato de serviço ativo
  data_agendamento DATE NOT NULL, -- Data do agendamento
  hora_inicio TIME NOT NULL, -- Horário de início do agendamento
  hora_fim TIME NOT NULL, -- Horário de término do agendamento
  status_agendamento TINYINT NOT NULL DEFAULT 1, -- Status do agendamento (1 = ativo, 0 = cancelado)
  observacao VARCHAR(255) NULL, -- Informações complementares
  CONSTRAINT fk_agendamento_clinica FOREIGN KEY (fk_clinica) REFERENCES clinica (id_clinica),
  CONSTRAINT fk_agendamento_fisioterapeuta FOREIGN KEY (fk_fisioterapeuta) REFERENCES fisioterapeuta (id_fisioterapeuta),
  CONSTRAINT fk_agendamento_paciente FOREIGN KEY (fk_paciente) REFERENCES paciente (id_paciente),
  CONSTRAINT fk_agendamento_serv_contratado FOREIGN KEY (fk_servico_contratado) REFERENCES servico_contratado (id_servico_contratado)
);

-- -----------------------------------------------------
-- Tabela: sessao
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS sessao (
  id_sessao INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da sessão realizada
  fk_agendamento INT NOT NULL, -- Agendamento que originou a sessão
  fk_servico_contratado INT NOT NULL, -- Contrato vinculado à sessão
  data_sessao DATETIME NOT NULL, -- Data e hora da sessão
  tipo_sessao VARCHAR(20) NOT NULL, -- Tipo da sessão: 'AVALIACAO', 'TRATAMENTO', 'RECOVERY'
  descricao VARCHAR(255) NOT NULL, -- Descrição das atividades realizadas
  status_sessao VARCHAR(20) NOT NULL, -- Status da sessão: 'CANCELADA', 'REALIZADA', 'FALTA'
  gera_cobranca TINYINT NOT NULL DEFAULT 1, -- Indica se gera cobrança: 1 = Sim, 0 = Não
  pago TINYINT NOT NULL DEFAULT 0, -- Indica se a sessão foi paga: 1 = Sim, 0 = Não
  CONSTRAINT fk_sessao_agendamento FOREIGN KEY (fk_agendamento) REFERENCES agendamento (id_agendamento),
  CONSTRAINT fk_sessao_serv_contratado FOREIGN KEY (fk_servico_contratado) REFERENCES servico_contratado (id_servico_contratado),
  CONSTRAINT chk_sessao_tipo CHECK (tipo_sessao IN ('AVALIACAO', 'TRATAMENTO', 'RECOVERY')),
  CONSTRAINT chk_sessao_status CHECK (status_sessao IN ('CANCELADA', 'REALIZADA', 'FALTA'))
);

-- -----------------------------------------------------
-- Tabela: prontuario
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS prontuario (
  id_prontuario INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_paciente INT NOT NULL UNIQUE, -- Foreign key para vincular paciente
  data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Data de abertura
  status_prontuario VARCHAR(30) NOT NULL DEFAULT 'EM_ANDAMENTO', -- Status: 'CONCLUIDO', 'EM_ANDAMENTO', 'SUSPENSO', 'CANCELADO'
  observacao_inicial VARCHAR(255) NULL, -- Informações complementares
  CONSTRAINT fk_prontuario_paciente FOREIGN KEY (fk_paciente) REFERENCES paciente (id_paciente),
  CONSTRAINT chk_status_prontuario CHECK (status_prontuario IN ('CONCLUIDO', 'EM_ANDAMENTO', 'SUSPENSO', 'CANCELADO'))
);

-- -----------------------------------------------------
-- Tabela: documento_prontuario
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS documento_prontuario (
  id_documento INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do documento
  fk_prontuario INT NOT NULL, -- Prontuário ao qual o documento pertence
  nome_arquivo VARCHAR(120) NOT NULL, -- Nome original ou identificador do arquivo
  tipo_documento VARCHAR(45) NOT NULL, -- Tipo/formato do documento
  s3_key VARCHAR(255) NOT NULL, -- Chave/caminho do objeto armazenado
  url_documento VARCHAR(500) NOT NULL, -- URL ou referência de acesso ao documento
  data_upload DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Data e hora do envio do documento
  CONSTRAINT fk_documento_prontuario_prontuario FOREIGN KEY (fk_prontuario) REFERENCES prontuario (id_prontuario)
);

-- -----------------------------------------------------
-- Tabela: pagamento
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS pagamento (
  id_pagamento INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do registro
  fk_paciente INT NULL, -- Foreign key para vincular paciente
  fk_servico INT NULL, -- Foreign key para vincular servico
  valor DECIMAL(10,2) NULL, -- Valor cobrado pelo serviço
  forma_pagamento VARCHAR(45) NULL, -- Meio utilizado para realizar o pagamento
  status_pagamento TINYINT NULL, -- Situação atual do pagamento
  data_concluida DATETIME NULL, -- Data e hora em que o pagamento foi concluído
  CONSTRAINT fk_pagamento_paciente FOREIGN KEY (fk_paciente) REFERENCES paciente (id_paciente),
  CONSTRAINT fk_pagamento_servico FOREIGN KEY (fk_servico) REFERENCES servico (id_servico)
);

-- -----------------------------------------------------
-- Tabela: evolucao
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS evolucao (
  id_evolucao INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da evolução clínica
  fk_sessao INT NOT NULL, -- Sessão à qual a evolução se refere
  fk_prontuario INT NOT NULL, -- Prontuário onde a evolução será registrada
  data_evolucao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, -- Data e hora do registro da evolução
  conduta VARCHAR(255) NOT NULL, -- Conduta ou procedimento aplicado
  avaliacao VARCHAR(255) NOT NULL, -- Avaliação feita pelo fisioterapeuta
  observacao VARCHAR(255) NULL, -- Observações complementares da evolução
  CONSTRAINT fk_evolucao_sessao FOREIGN KEY (fk_sessao) REFERENCES sessao (id_sessao),
  CONSTRAINT fk_evolucao_prontuario FOREIGN KEY (fk_prontuario) REFERENCES prontuario (id_prontuario)
);

-- -----------------------------------------------------
-- Tabela: escala
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS escala (
  id_escala INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da escala de avaliação
  nome VARCHAR(45) NOT NULL, -- Nome da escala aplicada ao paciente
  descricao VARCHAR(45) NOT NULL -- Descrição resumida da escala
);

-- -----------------------------------------------------
-- Tabela: escala_perguntas
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS escala_perguntas (
  id_escala_perguntas INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da pergunta da escala
  fk_escala INT NOT NULL, -- Escala à qual a pergunta pertence
  titulo_pergunta VARCHAR(45) NOT NULL, -- Texto/título da pergunta
  tipo_dado VARCHAR(45) NOT NULL, -- Tipo de resposta esperado para a pergunta
  CONSTRAINT fk_escala_perguntas_escala FOREIGN KEY (fk_escala) REFERENCES escala (id_escala)
);

-- -----------------------------------------------------
-- Tabela: escala_prontuario
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS escala_prontuario (
  id_escala_prontuario INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da aplicação da escala ao prontuário
  fk_prontuario INT NOT NULL, -- Prontuário do paciente avaliado
  fk_escala INT NOT NULL, -- Escala aplicada
  data_resposta DATETIME NOT NULL, -- Data e hora em que a escala foi respondida
  CONSTRAINT fk_escala_prontuario_prontuario FOREIGN KEY (fk_prontuario) REFERENCES prontuario (id_prontuario),
  CONSTRAINT fk_escala_prontuario_escala FOREIGN KEY (fk_escala) REFERENCES escala (id_escala)
);

-- -----------------------------------------------------
-- Tabela: escala_respostas
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS escala_respostas (
  id_escala_respostas INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único da resposta
  fk_escala_prontuario INT NOT NULL, -- Aplicação da escala respondida no prontuário
  fk_escala_perguntas INT NOT NULL, -- Pergunta respondida
  valor_resposta VARCHAR(45) NOT NULL, -- Valor/texto informado como resposta
  CONSTRAINT fk_escala_respostas_escala_prontuario FOREIGN KEY (fk_escala_prontuario) REFERENCES escala_prontuario (id_escala_prontuario),
  CONSTRAINT fk_escala_respostas_pergunta FOREIGN KEY (fk_escala_perguntas) REFERENCES escala_perguntas (id_escala_perguntas)
);

-- -----------------------------------------------------
-- Tabela: exercicio
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS exercicio (
  id_exercicio INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do exercício
  categoria VARCHAR(45) NOT NULL, -- Categoria ou tipo de exercício
  nome VARCHAR(45) NOT NULL -- Nome do exercício
);

-- -----------------------------------------------------
-- Tabela: exercicio_passado
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS exercicio_passado (
  id_exercicio_passado INT PRIMARY KEY AUTO_INCREMENT, -- Identificador único do exercício prescrito/registrado
  fk_exercicio INT NOT NULL, -- Exercício relacionado ao registro
  fk_evolucao INT NOT NULL, -- Evolução clínica em que o exercício foi registrado
  segmento VARCHAR(45) NOT NULL, -- Segmento corporal trabalhado
  quantidade_series INT NOT NULL, -- Quantidade de séries realizadas ou recomendadas
  quantidade_repeticoes INT NOT NULL, -- Quantidade de repetições por série
  carga INT NOT NULL, -- Carga ou nível de resistência utilizado
  tempo TIME NOT NULL, -- Tempo de execução do exercício
  local VARCHAR(45) NOT NULL, -- Local em que o exercício deve/foi realizado
  CONSTRAINT fk_exercicio_passado_exercicio FOREIGN KEY (fk_exercicio) REFERENCES exercicio (id_exercicio),
  CONSTRAINT fk_exercicio_passado_evolucao FOREIGN KEY (fk_evolucao) REFERENCES evolucao (id_evolucao)
);
