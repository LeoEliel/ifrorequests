CREATE TABLE uf (
    id_uf SERIAL PRIMARY KEY,
    sigla CHAR(2) NOT NULL UNIQUE,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE municipio (
    id_municipio SERIAL PRIMARY KEY,
    cod_ibge CHAR(7) NOT NULL UNIQUE,
    nome VARCHAR(150) NOT NULL,
    id_uf INT NOT NULL REFERENCES uf(id_uf)
);

CREATE TABLE cep (
    id_cep SERIAL PRIMARY KEY,
    cep CHAR(8) NOT NULL UNIQUE CHECK (cep ~ '^[0-9]{8}$'),
    id_municipio INT NOT NULL REFERENCES municipio(id_municipio)
);

CREATE TABLE funcionario (
    id_funcionario SERIAL PRIMARY KEY,
    cpf CHAR(11) NOT NULL UNIQUE CHECK (cpf ~ '^[0-9]{11}$'),
    nome_completo VARCHAR(200) NOT NULL,
    data_nascimento DATE,
    sexo CHAR(1), -- M, F, O (ou catálogo separado)
    email_institucional VARCHAR(150) UNIQUE,
    matricula VARCHAR(50),
    data_admissao DATE,
    status_funcionario VARCHAR(20) -- ativo, inativo (ou catálogo separado)
);

CREATE TABLE auth_user (
    id_auth_user SERIAL PRIMARY KEY,
    email_login VARCHAR(150) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    mfa_secret VARCHAR(255),
    last_login TIMESTAMP,
    id_funcionario INT NOT NULL UNIQUE REFERENCES funcionario(id_funcionario)
);

CREATE TABLE tipo_telefone (
    id_tipo_telefone SERIAL PRIMARY KEY,
    descricao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE telefone (
    id_telefone SERIAL PRIMARY KEY,
    numero_e164 VARCHAR(20) NOT NULL CHECK (numero_e164 ~ '^\+55[0-9]{10,13}$'),
    is_principal BOOLEAN NOT NULL DEFAULT FALSE,
    id_funcionario INT NOT NULL REFERENCES funcionario(id_funcionario),
    id_tipo_telefone INT NOT NULL REFERENCES tipo_telefone(id_tipo_telefone)
);

CREATE TABLE tipo_endereco (
    id_tipo_endereco SERIAL PRIMARY KEY,
    descricao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE endereco (
    id_endereco SERIAL PRIMARY KEY,
    logradouro VARCHAR(200) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    bairro VARCHAR(100) NOT NULL,
    complemento VARCHAR(150),
    is_principal BOOLEAN NOT NULL DEFAULT FALSE,
    valid_from DATE,
    valid_to DATE,
    id_funcionario INT NOT NULL REFERENCES funcionario(id_funcionario),
    id_cep INT NOT NULL REFERENCES cep(id_cep),
    id_tipo_endereco INT NOT NULL REFERENCES tipo_endereco(id_tipo_endereco),
    CONSTRAINT unico_endereco_principal UNIQUE (id_funcionario, is_principal)
        DEFERRABLE INITIALLY DEFERRED
);