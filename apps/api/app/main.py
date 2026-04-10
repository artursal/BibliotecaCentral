from fastapi import FastAPI
from sqlalchemy import text
import os
import redis
from .db import engine, Base
from .routers.taxonomias import router as tax_router
from .routers.conteudo import router as conteudo_router
from .routers.auth import router as auth_router
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="Biblioteca Central API", version="0.1.0")

REDIS_URL = os.environ.get("REDIS_URL")
r = redis.from_url(REDIS_URL) if REDIS_URL else None

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "*"
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(tax_router)
app.include_router(conteudo_router)
app.include_router(auth_router)

@app.get("/healthz")
def healthz():
    return {"status": "ok"}

@app.get("/readyz")
def readyz():
    if engine is None or r is None:
        raise RuntimeError("Missing configuration")
    with engine.connect() as conn:
        conn.execute(text("select 1"))
    r.ping()
    return {"status": "ready"}

@app.on_event("startup")
def on_startup():
    Base.metadata.create_all(bind=engine)
