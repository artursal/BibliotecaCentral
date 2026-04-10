import os
import sys
from sqlalchemy.orm import Session
from app.db import SessionLocal, Base, engine
from app.models import Usuario
from app.security import hash_password

def main():
    if len(sys.argv) < 3:
        print("Uso: python scripts/create_user.py <usuario> <senha>")
        sys.exit(1)
    usuario = sys.argv[1]
    senha = sys.argv[2]
    Base.metadata.create_all(bind=engine)
    db: Session = SessionLocal()
    try:
        existing = db.query(Usuario).filter(Usuario.nome == usuario).first()
        if existing:
            print("Usuário já existe")
            return
        u = Usuario(nome=usuario, senha_hash=hash_password(senha), ativo=True)
        db.add(u)
        db.commit()
        print("Usuário criado")
    finally:
        db.close()

if __name__ == "__main__":
    main()
