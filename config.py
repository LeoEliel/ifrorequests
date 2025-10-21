import os

class Config:
    # Chave secreta para proteger sessões e formulários (CSRF)
    # Em produção, use uma variável de ambiente: os.environ.get('SECRET_KEY')
    SECRET_KEY = 'uma-chave-secreta-muito-forte-e-aleatoria'
    
    # String de conexão do seu banco de dados PostgreSQL
    # Formato: postgresql://[usuario]:[senha]@[host]:[porta]/[banco_de_dados]
    SQLALCHEMY_DATABASE_URI = os.environ.get('DATABASE_URL') or \
        'postgresql://postgres:sua_senha@localhost/seu_banco'
        
    SQLALCHEMY_TRACK_MODIFICATIONS = False