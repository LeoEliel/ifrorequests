BEGIN;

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
FROM '/pg_data_stage/data.csv'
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

COMMIT;
