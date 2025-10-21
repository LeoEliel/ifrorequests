from flask_sqlalchemy import SQLAlchemy
from flask_login import UserMixin
from app import db, login_manager

@login_manager.user_loader
def load_user(user_id):
    return AuthUser.query.get(int(user_id))

class AuthUser(db.Model, UserMixin):
    __tablename__ = 'auth_user'

    id_auth_user = db.Column(db.Integer, primary_key=True)
    email_login = db.Column(db.String(150), unique=True, nullable=False)
    password_hash = db.Column(db.Text, nullable=False)
    last_login = db.Column(db.TIMESTAMP)

    id_funcionario = db.Column(db.Integer, db.ForeignKey('funcionario.id_funcionario'), unique=True, nullable=False)
    funcionario = db.relationship('Funcionario', back_populates='auth_user', uselist=False)

    def get_id(self):
        return (self.id_auth_user)

class Funcionario(db.Model):
    __tablename__ = 'funcionario'

    id_funcionario = db.Column(db.Integer, primary_key=True)
    cpf = db.Column(db.String(11), unique=True, nullable=False)
    nome_completo = db.Column(db.String(200), nullable=False)
    status_funcionario = db.Column(db.String(20))

    auth_user = db.relationship('AuthUser', back_populates='funcionario', uselist=False)

    def __repr__(self):
        return f"Funcionario('{self.nome_completo}, '{self.cpf}')"
