from sqlalchemy import Column, Integer, String, Boolean, DateTime, func
from .db import Base
from sqlalchemy import ForeignKey, Text

class Usuario(Base):
    __tablename__ = "usuarios"
    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String, unique=True, nullable=False)
    senha_hash = Column(String, nullable=False)
    ativo = Column(Boolean, default=True)
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class Projeto(Base):
    __tablename__ = "projetos"
    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String, unique=True, nullable=False)
    slug = Column(String, unique=True, nullable=False)
    ativo = Column(Boolean, default=True)
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class Cliente(Base):
    __tablename__ = "clientes"
    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String, unique=True, nullable=False)
    slug = Column(String, unique=True, nullable=False)
    ativo = Column(Boolean, default=True)
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class AreaFuncional(Base):
    __tablename__ = "areas_funcionais"
    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String, unique=True, nullable=False)
    slug = Column(String, unique=True, nullable=False)
    ativo = Column(Boolean, default=True)
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class Topico(Base):
    __tablename__ = "topicos"
    id = Column(Integer, primary_key=True, index=True)
    nome = Column(String, unique=True, nullable=False)
    slug = Column(String, unique=True, nullable=False)
    ativo = Column(Boolean, default=True)
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class LoteIngestao(Base):
    __tablename__ = "lotes_ingestao"
    id = Column(Integer, primary_key=True, index=True)
    nome_lote = Column(String, nullable=False)
    origem_provider = Column(String, nullable=False)
    status_lote = Column(String, default="criado")
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    processado_em = Column(DateTime(timezone=True))

class ItemBiblioteca(Base):
    __tablename__ = "itens_biblioteca"
    id = Column(Integer, primary_key=True, index=True)
    projeto_id = Column(Integer, ForeignKey("projetos.id"))
    cliente_id = Column(Integer, ForeignKey("clientes.id"))
    area_funcional_id = Column(Integer, ForeignKey("areas_funcionais.id"))
    topico_id = Column(Integer, ForeignKey("topicos.id"))
    lote_id = Column(Integer, ForeignKey("lotes_ingestao.id"))
    tipo_conteudo = Column(String, nullable=False)
    titulo = Column(String, nullable=False)
    descricao = Column(Text)
    tags = Column(String)
    status_editorial = Column(String, default="rascunho")
    status_tecnico = Column(String, default="pendente")
    status_publicacao = Column(String, default="nao_enviado")
    pronto_para_publicacao = Column(String, default="nao_publicavel")
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())

class ArquivoVinculado(Base):
    __tablename__ = "arquivos_vinculados"
    id = Column(Integer, primary_key=True, index=True)
    item_id = Column(Integer, ForeignKey("itens_biblioteca.id"))
    nome_arquivo = Column(String, nullable=False)
    tipo_arquivo = Column(String)
    mime_type = Column(String)
    tamanho = Column(Integer)
    provider_origem = Column(String)
    caminho_origem = Column(String)
    caminho_destino = Column(String)
    hash_arquivo = Column(String)
    status_sincronizacao = Column(String, default="pendente")
    criado_em = Column(DateTime(timezone=True), server_default=func.now())
    atualizado_em = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())
