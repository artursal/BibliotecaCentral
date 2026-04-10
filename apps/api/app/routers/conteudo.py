from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from ..db import get_db
from .. import models, schemas

router = APIRouter(prefix="", tags=["conteudo"])

@router.post("/lotes", response_model=schemas.LoteOut, status_code=201)
def criar_lote(payload: schemas.LoteCreate, db: Session = Depends(get_db)):
    obj = models.LoteIngestao(nome_lote=payload.nome_lote, origem_provider=payload.origem_provider, status_lote=payload.status_lote or "criado")
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.get("/lotes", response_model=list[schemas.LoteOut])
def listar_lotes(db: Session = Depends(get_db)):
    return db.query(models.LoteIngestao).order_by(models.LoteIngestao.id.desc()).all()

@router.post("/itens", response_model=schemas.ItemOut, status_code=201)
def criar_item(payload: schemas.ItemCreate, db: Session = Depends(get_db)):
    tags = ",".join(payload.tags) if isinstance(payload.tags, list) else payload.tags
    obj = models.ItemBiblioteca(
        projeto_id=payload.projeto_id,
        cliente_id=payload.cliente_id,
        area_funcional_id=payload.area_funcional_id,
        topico_id=payload.topico_id,
        lote_id=payload.lote_id,
        tipo_conteudo=payload.tipo_conteudo,
        titulo=payload.titulo,
        descricao=payload.descricao,
        tags=tags,
        status_editorial=payload.status_editorial or "rascunho",
        status_tecnico=payload.status_tecnico or "pendente",
        status_publicacao=payload.status_publicacao or "nao_enviado",
        pronto_para_publicacao=payload.pronto_para_publicacao or "nao_publicavel",
    )
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.get("/itens", response_model=list[schemas.ItemOut])
def listar_itens(q: str | None = Query(None), tipo: str | None = Query(None), projeto_id: int | None = Query(None), db: Session = Depends(get_db)):
    query = db.query(models.ItemBiblioteca)
    if q:
        query = query.filter(models.ItemBiblioteca.titulo.ilike(f"%{q}%"))
    if tipo:
        query = query.filter(models.ItemBiblioteca.tipo_conteudo == tipo)
    if projeto_id:
        query = query.filter(models.ItemBiblioteca.projeto_id == projeto_id)
    return query.order_by(models.ItemBiblioteca.id.desc()).all()

@router.get("/itens/{item_id}", response_model=schemas.ItemOut)
def obter_item(item_id: int, db: Session = Depends(get_db)):
    it = db.query(models.ItemBiblioteca).get(item_id)
    if not it:
        raise HTTPException(404)
    return it

@router.patch("/itens/{item_id}", response_model=schemas.ItemOut)
def atualizar_item(item_id: int, payload: schemas.ItemUpdate, db: Session = Depends(get_db)):
    it = db.query(models.ItemBiblioteca).get(item_id)
    if not it:
        raise HTTPException(404)
    if payload.projeto_id is not None: it.projeto_id = payload.projeto_id
    if payload.cliente_id is not None: it.cliente_id = payload.cliente_id
    if payload.area_funcional_id is not None: it.area_funcional_id = payload.area_funcional_id
    if payload.topico_id is not None: it.topico_id = payload.topico_id
    if payload.tipo_conteudo is not None: it.tipo_conteudo = payload.tipo_conteudo
    if payload.titulo is not None: it.titulo = payload.titulo
    if payload.descricao is not None: it.descricao = payload.descricao
    if payload.tags is not None:
        it.tags = ",".join(payload.tags) if isinstance(payload.tags, list) else payload.tags
    if payload.status_editorial is not None: it.status_editorial = payload.status_editorial
    if payload.status_tecnico is not None: it.status_tecnico = payload.status_tecnico
    if payload.status_publicacao is not None: it.status_publicacao = payload.status_publicacao
    if payload.pronto_para_publicacao is not None: it.pronto_para_publicacao = payload.pronto_para_publicacao
    db.commit()
    db.refresh(it)
    return it

@router.patch("/itens/batch", response_model=int)
def atualizar_itens_batch(payload: schemas.BatchUpdate, db: Session = Depends(get_db)):
    count = 0
    for item_id in payload.ids:
        it = db.query(models.ItemBiblioteca).get(item_id)
        if not it:
            continue
        p = payload.patch
        if p.projeto_id is not None: it.projeto_id = p.projeto_id
        if p.cliente_id is not None: it.cliente_id = p.cliente_id
        if p.area_funcional_id is not None: it.area_funcional_id = p.area_funcional_id
        if p.topico_id is not None: it.topico_id = p.topico_id
        if p.tipo_conteudo is not None: it.tipo_conteudo = p.tipo_conteudo
        if p.titulo is not None: it.titulo = p.titulo
        if p.descricao is not None: it.descricao = p.descricao
        if p.tags is not None:
            it.tags = ",".join(p.tags) if isinstance(p.tags, list) else p.tags
        if p.status_editorial is not None: it.status_editorial = p.status_editorial
        if p.status_tecnico is not None: it.status_tecnico = p.status_tecnico
        if p.status_publicacao is not None: it.status_publicacao = p.status_publicacao
        if p.pronto_para_publicacao is not None: it.pronto_para_publicacao = p.pronto_para_publicacao
        count += 1
    db.commit()
    return count
@router.post("/itens/{item_id}/arquivos", response_model=schemas.ArquivoOut, status_code=201)
def anexar_arquivo(item_id: int, payload: schemas.ArquivoCreate, db: Session = Depends(get_db)):
    it = db.query(models.ItemBiblioteca).get(item_id)
    if not it:
        raise HTTPException(404)
    obj = models.ArquivoVinculado(
        item_id=item_id,
        nome_arquivo=payload.nome_arquivo,
        tipo_arquivo=payload.tipo_arquivo,
        mime_type=payload.mime_type,
        tamanho=payload.tamanho,
        provider_origem=payload.provider_origem,
        caminho_origem=payload.caminho_origem,
        caminho_destino=payload.caminho_destino,
        hash_arquivo=payload.hash_arquivo,
        status_sincronizacao=payload.status_sincronizacao or "pendente"
    )
    db.add(obj)
    db.commit()
    db.refresh(obj)
    return obj

@router.get("/arquivos", response_model=list[schemas.ArquivoOut])
def listar_arquivos(item_id: int | None = Query(None), db: Session = Depends(get_db)):
    q = db.query(models.ArquivoVinculado)
    if item_id:
        q = q.filter(models.ArquivoVinculado.item_id == item_id)
    return q.order_by(models.ArquivoVinculado.id.desc()).all()
