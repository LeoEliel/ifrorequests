/*
	A tabela authuser tem um id para o autenticador, email de login, hash da senha por questões de criptografia e segurança, mfa_secret 
	que não faço ideia pra que serve, histórico do ultimo login e um campo de chave estrageira relacionando a tabela de registros dos funcionários com as 
	suas credenciais de login.

	existem algumas constraints para essa tabela, como a constraint de id para definir a chave primária. Duas constraints de unicidade para os campos de email 
	e para o campo de chave estrangeira de funcionarios, além da constraint que define a chave estrangeira mencionada acima.

	Em caso de atualização nos registros não haverá ação, mesma coisa para o caso de deleção de registros.

	Sua função principal é armazenar credenciais de login para o perfil de funcionário com a tabela com a qual ela se relaciona.
	RELAÇÃO HIERARQUICA: FUNCIONÁRIO >>>>> AUTHUSER 
	
*/


/*

	A tabela telefone serve principalmente para guardar informações sobre o contato telefonico de cda perfil de usuário permitindo que este tenha
	vários registros telefonicos associados ao seu usuário, podendo apenas um ser o principal.

	id_telefone serve para identificar cada registro telefonico
	numero_e164 funciona para gravar o valor de cada número telefonico dentro do padrão e164
	is_principal funciona para indicar se aquele registro associado a aquele outro registro de funcionário indicado no campo 
		id_funcionario é o seu principal.
	id_funcionario indica para qual funcionário este registro telefonico pertence. É uma chave estrangeira que aponta para um registro na tabela funcionario
	id_tipo_telefone indica que tipo de telefone é este. É uma cahve estrangeira que aponta para para a tabela tipo_telefone.

	Três constraints para esta tabela, a primeira definindo o campo que é a chave primária (id_telefone), e duas constraints de chave estrangeira 
		apontando para as tabelas funcionario e tipo_telefone
	
	HIERARQUIA FUNCIONAL: FUNCIONARIO/TIPO_TELEFONE >>> TELEFONE
	
*/