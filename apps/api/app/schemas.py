from pydantic import BaseModel
from typing import Optional, List

class TaxBase(BaseModel):
    nome: str
    ativo: bool = True

class TaxCreate(TaxBase):
    pass

class TaxUpdate(BaseModel):
    nome: str | None = None
    ativo: bool | None = None

class TaxOut(BaseModel):
    id: int
    nome: str
    slug: str
    ativo: bool
    class Config:
        from_attributes = True

class LoteCreate(BaseModel):
    nome_lote: str
    origem_provider: str
    status_lote: Optional[str] = "criado"

class LoteOut(BaseModel):
    id: int
    nome_lote: str
    origem_provider: str
    status_lote: str
    class Config:
        from_attributes = True

class ItemCreate(BaseModel):
    projeto_id: Optional[int] = None
    cliente_id: Optional[int] = None
    area_funcional_id: Optional[int] = None
    topico_id: Optional[int] = None
    lote_id: Optional[int] = None
    tipo_conteudo: str
    titulo: str
    descricao: Optional[str] = None
    tags: Optional[List[str]] = None
    status_editorial: Optional[str] = "rascunho"
    status_tecnico: Optional[str] = "pendente"
    status_publicacao: Optional[str] = "nao_enviado"
    pronto_para_publicacao: Optional[str] = "nao_publicavel"

class ItemOut(BaseModel):
    id: int
    projeto_id: Optional[int] = None
    cliente_id: Optional[int] = None
    area_funcional_id: Optional[int] = None
    topico_id: Optional[int] = None
    lote_id: Optional[int] = None
    tipo_conteudo: str
    titulo: str
    descricao: Optional[str] = None
    tags: Optional[str] = None
    status_editorial: str
    status_tecnico: str
    status_publicacao: str
    pronto_para_publicacao: str
    class Config:
        from_attributes = True

class ItemUpdate(BaseModel):
    projeto_id: Optional[int] = None
    cliente_id: Optional[int] = None
    area_funcional_id: Optional[int] = None
    topico_id: Optional[int] = None
    tipo_conteudo: Optional[str] = None
    titulo: Optional[str] = None
    descricao: Optional[str] = None
    tags: Optional[List[str] | str] = None
    status_editorial: Optional[str] = None
    status_tecnico: Optional[str] = None
    status_publicacao: Optional[str] = None
    pronto_para_publicacao: Optional[str] = None

class BatchUpdate(BaseModel):
    ids: List[int]
    patch: ItemUpdate

class ArquivoCreate(BaseModel):
    nome_arquivo: str
    tipo_arquivo: Optional[str] = None
    mime_type: Optional[str] = None
    tamanho: Optional[int] = None
    provider_origem: Optional[str] = None
    caminho_origem: Optional[str] = None
    caminho_destino: Optional[str] = None
    hash_arquivo: Optional[str] = None
    status_sincronizacao: Optional[str] = "pendente"

class ArquivoOut(BaseModel):
    id: int
    item_id: int
    nome_arquivo: str
    tipo_arquivo: Optional[str] = None
    mime_type: Optional[str] = None
    tamanho: Optional[int] = None
    provider_origem: Optional[str] = None
    caminho_origem: Optional[str] = None
    caminho_destino: Optional[str] = None
    hash_arquivo: Optional[str] = None
    status_sincronizacao: str
    class Config:
        from_attributes = True
