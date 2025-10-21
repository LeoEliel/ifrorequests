CREATE VIEW vw_LocalizacaoCompleta AS
SELECT 
    c.cep,
    m.nome AS municipio,
    m.cod_ibge,
    u.nome AS uf_nome,
    u.sigla AS uf_sigla
FROM cep c
JOIN municipio m ON c.id_municipio = m.id_municipio
JOIN uf u ON m.id_uf = u.id_uf;

CREATE VIEW vw_FuncionariosAtivos AS
SELECT 
    id_funcionario,
    cpf,
    nome_completo,
    data_nascimento,
    sexo,
    email_institucional,
    matricula,
    data_admissao
FROM funcionario
WHERE status_funcionario = 'ativo';

CREATE VIEW vw_ContagemFuncionariosPorUF AS
SELECT 
    vl.sigla,
    vl.nome,
    COUNT(DISTINCT f.id_funcionario) AS total_funcionarios
FROM funcionario f
JOIN endereco e ON f.id_funcionario = e.id_funcionario AND e.is_principal = TRUE
JOIN cep c ON e.id_cep = c.id_cep
JOIN municipio m ON c.id_municipio = m.id_municipio
JOIN uf vl ON m.id_uf = vl.id_uf
WHERE f.status_funcionario = 'ativo'
GROUP BY vl.id_uf, vl.sigla, vl.nome
ORDER BY total_funcionarios DESC;