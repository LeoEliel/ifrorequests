from flask import render_template, redirect, url_for
from flask_login import login_required, current_user
from . import main_bp # O Blueprint

@main_bp.route('/')
def index():
    # Redireciona a raiz para a tela de login
    return redirect(url_for('auth.login'))

@main_bp.route('/dashboard')
@login_required  # Esta rota só pode ser acessada por usuários logados
def dashboard():
    # 'current_user' é o objeto AuthUser carregado pela sessão
    # Podemos acessar os dados do funcionário via 'current_user.funcionario'
    nome_funcionario = current_user.funcionario.nome_completo
    
    return render_template('main/dashboard.html', 
                           title='Dashboard', 
                           nome=nome_funcionario)