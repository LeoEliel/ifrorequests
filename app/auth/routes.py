from flask import render_template, redirect, url_for, flash, request
from flask_login import login_user, logout_user, login_required
from app.models import AuthUser
from app.forms import LoginForm
from app import db, bcrypt
from . import auth_bp # O Blueprint definido em app/auth/__init__.py

@auth_bp.route('/login', methods=['GET', 'POST'])
def login():
    form = LoginForm()
    
    if form.validate_on_submit():
        # 1. Buscar o usuário pelo email
        user = AuthUser.query.filter_by(email_login=form.email.data).first()
        
        # 2. Verificar se o usuário existe e se a senha está correta
        if user and bcrypt.check_password_hash(user.password_hash, form.password.data):
            # 3. Logar o usuário (Flask-Login cuida da sessão)
            login_user(user)
            
            # Atualiza o last_login
            user.last_login = db.func.now()
            db.session.commit()

            # Redireciona para o 'next' (se o usuário tentou acessar uma
            # página protegida) ou para o dashboard
            next_page = request.args.get('next')
            return redirect(next_page) if next_page else redirect(url_for('main.dashboard'))
        else:
            flash('Login inválido. Verifique seu email e senha.', 'danger')
            
    return render_template('auth/login.html', title='Login', form=form)


@auth_bp.route('/logout')
@login_required
def logout():
    logout_user()
    flash('Você foi desconectado.', 'info')
    return redirect(url_for('auth.login'))