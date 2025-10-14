/*BEGIN;

CREATE TEMP TABLE IF NOT EXISTS temp_funcionario (
	cpf char(11),
	nome_completo varchar(200),
	data_nascimento date,
	sexo char(1),
	email_institucional varchar(150),
	matricula varchar(50),
	data_admissao date,
	status_funcionario varchar(20)

) ON COMMIT DROP;

COPY temp_funcionario (
	cpf,
	nome_completo,
	data_nascimento,
	sexo,
	email_institucional,
	matricula,
	data_admissao,
	status_funcionario
) 
FROM '/pg_data_stage/funcionario.csv'
DELIMITER ','
CSV HEADER;

INSERT INTO funcionario (
	cpf,
	nome_completo,
	data_nascimento,
	sexo,
	email_institucional,
	matricula,
	data_admissao,
	status_funcionario
)
SELECT
	t.cpf,
	t.nome_completo,
	t.data_nascimento,
	t.sexo,
	t.email_institucional,
	t.matricula,
	t.data_admissao,
	t.status_funcionario
FROM temp_funcionario t

ON CONFLICT ON CONSTRAINT funcionario_unique_cpf DO UPDATE SET

	nome_completo	= EXCLUDED.nome_completo,
	data_nascimento	= EXCLUDED.data_nascimento,
	sexo			= EXCLUDED.sexo,
	email_institucional = EXCLUDED.email_institucional,
	matricula	=	EXCLUDED.matricula,
	data_admissao	=	EXCLUDED.data_admissao,
	status_funcionario	=	EXCLUDED.status_funcionario;

DROP TABLE temp_funcionario;

SELECT * FROM funcionario;

COMMIT;*/

-- ATENÇÃO: Execute este script SOMENTE após confirmar que todos os CSVs
-- estão no diretório mapeado './data' no seu host.

-- #################################################################
-- 1. CARGA DA TABELA UF (INDOLENTE)
-- #################################################################
BEGIN;
-- Cria a Stage
CREATE TEMP TABLE temp_uf (sigla CHAR(2), nome VARCHAR(100)) ON COMMIT DROP;
-- Importa os 27 registros
COPY temp_uf (sigla, nome) FROM '/pg_data_stage/uf.csv' DELIMITER ',' CSV HEADER;

-- UPSERT: Insere novos ou atualiza o nome (se a sigla coincidir)
INSERT INTO uf (sigla, nome)
SELECT t.sigla, t.nome FROM temp_uf t
ON CONFLICT (sigla) DO UPDATE SET nome = EXCLUDED.nome;
COMMIT;


-- #################################################################
-- 2. CARGA DE CATÁLOGOS FIXOS (TIPO_TELEFONE e TIPO_ENDERECO)
-- #################################################################

-- TIPO_TELEFONE
BEGIN;
CREATE TEMP TABLE temp_tipo_telefone (descricao VARCHAR(50)) ON COMMIT DROP;
COPY temp_tipo_telefone (descricao) FROM '/pg_data_stage/tipo_telefone.csv' DELIMITER ',' CSV HEADER;

INSERT INTO tipo_telefone (descricao)
SELECT t.descricao FROM temp_tipo_telefone t
ON CONFLICT (descricao) DO UPDATE SET descricao = EXCLUDED.descricao;
COMMIT;

-- TIPO_ENDERECO
BEGIN;
CREATE TEMP TABLE temp_tipo_endereco (descricao VARCHAR(50)) ON COMMIT DROP;
COPY temp_tipo_endereco (descricao) FROM '/pg_data_stage/tipo_endereco.csv' DELIMITER ',' CSV HEADER;

INSERT INTO tipo_endereco (descricao)
SELECT t.descricao FROM temp_tipo_endereco t
ON CONFLICT (descricao) DO UPDATE SET descricao = EXCLUDED.descricao;
COMMIT;


-- #################################################################
-- 3. CARGA DA TABELA MUNICIPIO (DEPENDE DE UF)
-- #################################################################
BEGIN;
-- Stage inclui sigla_uf para o join com a tabela UF
CREATE TEMP TABLE temp_municipio (cod_ibge CHAR(7), nome VARCHAR(150), sigla_uf CHAR(2)) ON COMMIT DROP;
-- Importa os 50 registros
COPY temp_municipio (cod_ibge, nome, sigla_uf) FROM '/pg_data_stage/municipio.csv' DELIMITER ',' CSV HEADER;

-- UPSERT: Faz o JOIN com UF para resolver a FK (id_uf) e insere ou atualiza
INSERT INTO municipio (cod_ibge, nome, id_uf)
SELECT
    t.cod_ibge,
    t.nome,
    u.id_uf
FROM
    temp_municipio t
JOIN
    uf u ON t.sigla_uf = u.sigla -- Chave de Negócio: sigla
ON CONFLICT (cod_ibge) DO UPDATE SET
    nome = EXCLUDED.nome,
    id_uf = EXCLUDED.id_uf;
COMMIT;


-- #################################################################
-- 4. CARGA DA TABELA CEP (DEPENDE DE MUNICIPIO)
-- #################################################################
BEGIN;
-- Stage inclui cod_ibge_municipio para o join
CREATE TEMP TABLE temp_cep (cep CHAR(8), cod_ibge_municipio CHAR(7)) ON COMMIT DROP;
-- Importa os 100 registros
COPY temp_cep (cep, cod_ibge_municipio) FROM '/pg_data_stage/cep.csv' DELIMITER ',' CSV HEADER;

-- UPSERT: Faz o JOIN com MUNICIPIO para resolver a FK (id_municipio) e insere ou atualiza
INSERT INTO cep (cep, id_municipio)
SELECT
    t.cep,
    m.id_municipio
FROM
    temp_cep t
JOIN
    municipio m ON t.cod_ibge_municipio = m.cod_ibge -- Chave de Negócio: cod_ibge
ON CONFLICT (cep) DO UPDATE SET
    id_municipio = EXCLUDED.id_municipio;
COMMIT;


-- #################################################################
-- 5. VALIDAÇÃO FINAL
-- #################################################################
SELECT 'uf' AS table_name, COUNT(*) FROM uf
UNION ALL
SELECT 'municipio', COUNT(*) FROM municipio
UNION ALL
SELECT 'cep', COUNT(*) FROM cep
ORDER BY 2 DESC; -- Ordena pelo volume