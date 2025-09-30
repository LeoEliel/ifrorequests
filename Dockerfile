# Usa uma imagem oficial Python como base
FROM python:3.11-slim

# Define o diretório de trabalho dentro do container
WORKDIR /app

# Copia o arquivo de requisitos e instala as dependências
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copia o restante do código da aplicação para o diretório de trabalho
COPY . .

# Expõe a porta que o Flask vai usar
EXPOSE 5000

# Comando para iniciar o servidor Flask
# Usa 'gunicorn' para ser mais robusto que o servidor de desenvolvimento
CMD ["flask", "run", "--host", "0.0.0.0"]
