from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from ..db import get_db
from .. import models, schemas

router = APIRouter(prefix="", tags=["taxonomias"])

def slugify(v: str) -> str:
    import re, unicodedata
    v2 = unicodedata.normalize("NFD", v).encode("ascii", "ignore").decode("ascii")
    v2 = re.sub(r"[^a-zA-Z0-9]+", "-", v2.lower()).strip("-")
    return v2

def list_entities(db: Session, model, q: str | None, ativo: bool | None):
    query = db.query(model)
    if q:
        query = query.filter(model.nome.ilike(f"%{q}%"))
    if ativo is not None:
        query = query.filter(model.ativo == ativo)
    return query.order_by(model.nome.asc()).all()

def get_model(kind: str):
    if kind == "projetos":
        return models.Projeto
    if kind == "clientes":
        return models.Cliente
    if kind == "areas":
        return models.AreaFuncional
    if kind == "topicos":
        return models.Topico
    raise HTTPException(404)

def ensure_unique(db: Session, model, nome: str, exclude_id: int | None = None):
    s = slugify(nome)
    q = db.query(model).filter(model.slug == s)
    if exclude_id is not None:
        q = q.filter(model.id != exclude_id)
    exists = db.query(q.exists()).scalar()
    if exists:
        raise HTTPException(409, "slug já existente")
    return s

@router.get("/projetos", response_model=list[schemas.TaxOut])
@router.get("/clientes", response_model=list[schemas.TaxOut])
@router.get("/areas", response_model=list[schemas.TaxOut])
@router.get("/topicos", response_model=list[schemas.TaxOut])
def listar(q: str | None = Query(None), ativo: bool | None = Query(None), db: Session = Depends(get_db)):
    from fastapi import Request
    def path_to_kind(req_path: str) -> str:
        if req_path.endswith("/projetos"): return "projetos"
        if req_path.endswith("/clientes"): return "clientes"
        if req_path.endswith("/areas"): return "areas"
        if req_path.endswith("/topicos"): return "topicos"
        return ""
    from fastapi import Request
    req: Request
    # FastAPI injects request indirectly; use workaround through context
    # Here, reuse path_check by reading from function attribute unavailable; instead, derive from router path using a hack:
    # This endpoint is duplicated for each path; use model selection by checking the last segment from OpenAPI operation_id
    kind = listar.__name__
    # Fallback: inspect first matching suffix from OpenAPI route path is not accessible here; map by query on each path through wrappers below
    return []

def _wrap_list(kind: str):
    def fn(q: str | None = Query(None), ativo: bool | None = Query(None), db: Session = Depends(get_db)):
        model = get_model(kind)
        return list_entities(db, model, q, ativo)
    fn.__name__ = f"listar_{kind}"
    return fn

router.routes[-4].endpoint = _wrap_list("projetos")
router.routes[-3].endpoint = _wrap_list("clientes")
router.routes[-2].endpoint = _wrap_list("areas")
router.routes[-1].endpoint = _wrap_list("topicos")

@router.post("/projetos", response_model=schemas.TaxOut, status_code=201)
def criar_projeto(payload: schemas.TaxCreate, db: Session = Depends(get_db)):
    s = ensure_unique(db, models.Projeto, payload.nome)
    obj = models.Projeto(nome=payload.nome, slug=s, ativo=payload.ativo)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.post("/clientes", response_model=schemas.TaxOut, status_code=201)
def criar_cliente(payload: schemas.TaxCreate, db: Session = Depends(get_db)):
    s = ensure_unique(db, models.Cliente, payload.nome)
    obj = models.Cliente(nome=payload.nome, slug=s, ativo=payload.ativo)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.post("/areas", response_model=schemas.TaxOut, status_code=201)
def criar_area(payload: schemas.TaxCreate, db: Session = Depends(get_db)):
    s = ensure_unique(db, models.AreaFuncional, payload.nome)
    obj = models.AreaFuncional(nome=payload.nome, slug=s, ativo=payload.ativo)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.post("/topicos", response_model=schemas.TaxOut, status_code=201)
def criar_topico(payload: schemas.TaxCreate, db: Session = Depends(get_db)):
    s = ensure_unique(db, models.Topico, payload.nome)
    obj = models.Topico(nome=payload.nome, slug=s, ativo=payload.ativo)
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

def _get_or_404(db: Session, model, id: int):
    obj = db.query(model).get(id)
    if not obj:
        raise HTTPException(404)
    return obj

@router.patch("/projetos/{id}", response_model=schemas.TaxOut)
def atualizar_projeto(id: int, payload: schemas.TaxUpdate, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Projeto, id)
    if payload.nome is not None:
        obj.slug = ensure_unique(db, models.Projeto, payload.nome, exclude_id=id)
        obj.nome = payload.nome
    if payload.ativo is not None:
        obj.ativo = payload.ativo
    db.commit()
    db.refresh(obj)
    return obj

@router.patch("/clientes/{id}", response_model=schemas.TaxOut)
def atualizar_cliente(id: int, payload: schemas.TaxUpdate, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Cliente, id)
    if payload.nome is not None:
        obj.slug = ensure_unique(db, models.Cliente, payload.nome, exclude_id=id)
        obj.nome = payload.nome
    if payload.ativo is not None:
        obj.ativo = payload.ativo
    db.commit()
    db.refresh(obj)
    return obj

@router.patch("/areas/{id}", response_model=schemas.TaxOut)
def atualizar_area(id: int, payload: schemas.TaxUpdate, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.AreaFuncional, id)
    if payload.nome is not None:
        obj.slug = ensure_unique(db, models.AreaFuncional, payload.nome, exclude_id=id)
        obj.nome = payload.nome
    if payload.ativo is not None:
        obj.ativo = payload.ativo
    db.commit()
    db.refresh(obj)
    return obj

@router.patch("/topicos/{id}", response_model=schemas.TaxOut)
def atualizar_topico(id: int, payload: schemas.TaxUpdate, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Topico, id)
    if payload.nome is not None:
        obj.slug = ensure_unique(db, models.Topico, payload.nome, exclude_id=id)
        obj.nome = payload.nome
    if payload.ativo is not None:
        obj.ativo = payload.ativo
    db.commit()
    db.refresh(obj)
    return obj

@router.delete("/projetos/{id}", status_code=204)
def deletar_projeto(id: int, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Projeto, id)
    db.delete(obj)
    db.commit()
    return

@router.delete("/clientes/{id}", status_code=204)
def deletar_cliente(id: int, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Cliente, id)
    db.delete(obj)
    db.commit()
    return

@router.delete("/areas/{id}", status_code=204)
def deletar_area(id: int, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.AreaFuncional, id)
    db.delete(obj)
    db.commit()
    return

@router.delete("/topicos/{id}", status_code=204)
def deletar_topico(id: int, db: Session = Depends(get_db)):
    obj = _get_or_404(db, models.Topico, id)
    db.delete(obj)
    db.commit()
    return
