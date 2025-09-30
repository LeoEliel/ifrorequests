import psycopg2
from psycopg2 import extras
import os

# ----------------------------------------------------------------------
# Configurações do Banco de Dados (Refatorado para Docker Compose)
# ----------------------------------------------------------------------

# As credenciais agora refletem o serviço 'postgres' no docker-compose.yml
DB_CONFIG = {
    # IMPORTANTE: Em ambiente Docker, o host é o nome do serviço do container (postgres)
    "host": os.getenv("DB_HOST", "postgres"),
    # Nome do banco de dados definido no docker-compose
    "database": os.getenv("DB_NAME", "mydatabase"),
    # Usuário definido no docker-compose
    "user": os.getenv("DB_USER", "aluno"),
    # Senha definida no docker-compose
    "password": os.getenv("DB_PASSWORD", "aluno"),
    "port": os.getenv("DB_PORT", "5432")
}

def get_db_connection():
    """Tenta estabelecer uma conexão com o banco de dados."""
    try:
        # Tenta conectar usando as configurações atualizadas
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except psycopg2.Error as e:
        print(f"Erro ao conectar ao PostgreSQL. Verifique se o container 'postgres' está ativo. Detalhe: {e}")
        return None

def get_all_views():
    """
    Retorna uma lista de todas as views criadas no schema 'public'
    que começam com 'v_'.
    """
    conn = get_db_connection()
    if conn is None:
        return []

    # Consulta para listar views com o prefixo 'v_' (como sugerido)
    query = """
    SELECT
        table_name
    FROM
        information_schema.views
    WHERE
        table_schema = 'public'
        AND table_name LIKE 'v_%';
    """
    views = []
    try:
        with conn.cursor() as cur:
            cur.execute(query)
            views = [row[0] for row in cur.fetchall()]
    except psycopg2.Error as e:
        print(f"Erro ao listar views: {e}")
    finally:
        if conn:
            conn.close()
    
    # As views que você criou são: v_funcionarios_ativos_info, v_enderecos_principais, v_telefones_contato
    # Fallback para mock se o DB real não estiver rodando
    if not views: 
        print("Usando lista de views mock (Conexão com DB falhou ou views não criadas).")
        return ['v_funcionarios_ativos_info', 'v_enderecos_principais', 'v_telefones_contato']
        
    return views


def get_view_details(view_name):
    """
    Executa um SELECT * na view especificada e retorna os cabeçalhos
    e os dados.
    
    Args:
        view_name (str): O nome da view a ser consultada.
        
    Returns:
        tuple: (list_of_headers, list_of_data_rows) ou (None, None) em caso de erro.
    """
    conn = get_db_connection()
    if conn is None:
        return None, None

    # VETANDO nomes de views que não sejam válidos para prevenir SQL Injection.
    # A view deve começar com 'v_' e conter apenas caracteres alfanuméricos e '_'.
    if not view_name or not view_name.startswith('v_') or not all(c.isalnum() or c == '_' for c in view_name):
        return None, None

    # Construindo a consulta com o nome da view já sanitizado.
    query = f"SELECT * FROM {view_name}"
    
    headers = []
    data = []
    
    try:
        # Usamos DictCursor para retornar os dados como dicionários (mais fácil de usar no template)
        with conn.cursor(cursor_factory=extras.DictCursor) as cur:
            cur.execute(query)
            
            # Obtém os nomes das colunas (cabeçalhos)
            headers = [desc[0] for desc in cur.description]
            
            # Obtém os dados, convertendo as linhas de DictRow para dict simples
            data = [dict(row) for row in cur.fetchall()]
            
    except psycopg2.Error as e:
        print(f"Erro ao executar SELECT na view {view_name}. Detalhe: {e}")
        return None, None
    finally:
        if conn:
            conn.close()
        
    return headers, data

# Código para criar as tabelas e views no seu DB para teste (opcional)
# Adicione aqui o código SQL de CREATE TABLE/VIEW se quiser rodar este módulo
# separadamente para configurar seu banco de dados pela primeira vez.
# Exemplo: database.setup_db()
# ...
