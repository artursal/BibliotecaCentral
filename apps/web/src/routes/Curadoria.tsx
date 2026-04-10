import React, { useEffect, useState } from 'react'
import { authHeaders } from '../auth'

export default function Curadoria() {
  const [titulo,setTitulo]=useState('Vídeo de exemplo')
  const [descricao,setDescricao]=useState('Descrição inicial')
  const [tags,setTags]=useState('produto, lançamento')
  const [projeto,setProjeto]=useState<string>('')
  const [cliente,setCliente]=useState<string>('')
  const [area,setArea]=useState<string>('')
  const [topico,setTopico]=useState<string>('')
  const [tipo,setTipo]=useState<string>('Vídeo')
  const [projetos,setProjetos]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [clientes,setClientes]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [areas,setAreas]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [topicos,setTopicos]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [itemId,setItemId]=useState<number|undefined>(undefined)
  const [arquivos,setArquivos]=useState<Array<any>>([])
  const API='http://127.0.0.1:8001'
  useEffect(()=>{
    async function fetchTax() {
      const h = { headers:{ ...authHeaders() } }
      const [p,c,a,t] = await Promise.all([
        fetch(`${API}/projetos`,h).then(r=>r.json()),
        fetch(`${API}/clientes`,h).then(r=>r.json()),
        fetch(`${API}/areas`,h).then(r=>r.json()),
        fetch(`${API}/topicos`,h).then(r=>r.json()),
      ])
      setProjetos(p); setClientes(c); setAreas(a); setTopicos(t)
    }
    fetchTax()
    const id = Number(localStorage.getItem('curItemId')||'0')||undefined
    setItemId(id)
    if(id){
      fetch(`${API}/itens/${id}`,{ headers:{ ...authHeaders() } }).then(r=>r.json()).then(it=>{
        setTitulo(it.titulo||'')
        setDescricao(it.descricao||'')
        setTags(it.tags||'')
        setTipo(it.tipo_conteudo? it.tipo_conteudo.charAt(0).toUpperCase()+it.tipo_conteudo.slice(1):'Vídeo')
        const findById=(list:any[], id?:number)=> list.find(x=>x.id===id)?.nome || ''
        setProjeto(findById(p, it.projeto_id))
        setCliente(findById(c, it.cliente_id))
        setArea(findById(a, it.area_funcional_id))
        setTopico(findById(t, it.topico_id))
      }).catch(()=>{})
      fetch(`${API}/arquivos?item_id=${id}`,{ headers:{ ...authHeaders() } }).then(r=>r.json()).then(setArquivos).catch(()=>setArquivos([]))
    }
  },[])
  function idByNome(list:any[], nome:string){ return list.find(x=>x.nome===nome)?.id }
  async function aplicarItem(){
    if(!itemId) return
    const payload:any = {
      titulo, descricao,
      tags: tags.split(',').map(s=>s.trim()).filter(Boolean),
      tipo_conteudo: tipo.toLowerCase()
    }
    const pj = idByNome(projetos, projeto)
    const cl = idByNome(clientes, cliente)
    const ar = idByNome(areas, area)
    const tp = idByNome(topicos, topico)
    if(pj) payload.projeto_id = pj
    if(cl) payload.cliente_id = cl
    if(ar) payload.area_funcional_id = ar
    if(tp) payload.topico_id = tp
    await fetch(`${API}/itens/${itemId}`,{
      method:'PATCH',
      headers:{'Content-Type':'application/json', ...authHeaders()},
      body: JSON.stringify(payload)
    })
    alert('Item atualizado')
  }
  async function aplicarLote(){
    const raw = localStorage.getItem('curBatchIds')
    if(!raw) return
    const ids = JSON.parse(raw) as number[]
    if(!ids || ids.length===0) return
    const payload:any = {
      ids,
      patch: {
        titulo, descricao,
        tags: tags.split(',').map((s:string)=>s.trim()).filter(Boolean),
        tipo_conteudo: tipo.toLowerCase()
      }
    }
    const pj = idByNome(projetos, projeto)
    const cl = idByNome(clientes, cliente)
    const ar = idByNome(areas, area)
    const tp = idByNome(topicos, topico)
    if(pj) payload.patch.projeto_id = pj
    if(cl) payload.patch.cliente_id = cl
    if(ar) payload.patch.area_funcional_id = ar
    if(tp) payload.patch.topico_id = tp
    await fetch(`${API}/itens/batch`,{
      method:'PATCH',
      headers:{'Content-Type':'application/json', ...authHeaders()},
      body: JSON.stringify(payload)
    })
    alert('Aplicado em lote')
  }
  return (
    <div className="curadoria">
      <div className="panel vstack">
        <div className="preview" style={{height:240}}>Preview do conteúdo</div>
        <div className="vstack">
          <div style={{fontWeight:600, marginTop:8}}>Arquivos vinculados</div>
          <div className="list">
            {arquivos.map((ar:any)=>(
              <div key={ar.id} className="row">
                <span style={{flex:1}}>{ar.nome_arquivo}</span>
                <span>{ar.status_sincronizacao}</span>
              </div>
            ))}
            {arquivos.length===0 && <div className="row"><span>Nenhum arquivo</span></div>}
          </div>
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Metadados</div>
        <select value={projeto} onChange={e=>setProjeto(e.target.value)}>
          <option value="">Projeto</option>
          {projetos.map(p=><option key={p.id} value={p.nome}>{p.nome}</option>)}
        </select>
        <select value={cliente} onChange={e=>setCliente(e.target.value)}>
          <option value="">Cliente</option>
          {clientes.map(c=><option key={c.id} value={c.nome}>{c.nome}</option>)}
        </select>
        <select value={area} onChange={e=>setArea(e.target.value)}>
          <option value="">Área</option>
          {areas.map(a=><option key={a.id} value={a.nome}>{a.nome}</option>)}
        </select>
        <select value={topico} onChange={e=>setTopico(e.target.value)}>
          <option value="">Tópico</option>
          {topicos.map(t=><option key={t.id} value={t.nome}>{t.nome}</option>)}
        </select>
        <select value={tipo} onChange={e=>setTipo(e.target.value)}>
          <option>Vídeo</option>
          <option>Imagem</option>
          <option>Documento</option>
          <option>Texto</option>
        </select>
        <input className="input" value={titulo} onChange={e=>setTitulo(e.target.value)} placeholder="Título"/>
        <textarea className="input" rows={6} value={descricao} onChange={e=>setDescricao(e.target.value)} />
        <input className="input" value={tags} onChange={e=>setTags(e.target.value)} placeholder="Tags separadas por vírgula"/>
        <div className="row">
          <button className="btn primary" onClick={aplicarItem}>Aplicar ao item</button>
          <button className="btn" onClick={aplicarLote}>Aplicar em lote</button>
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Sugestões da IA</div>
        <div className="list">
          <div className="row"><span>Título</span><span>Melhor título sugerido</span><button className="btn">Aplicar</button></div>
          <div className="row"><span>Descrição</span><span>Resumo sugerido</span><button className="btn">Aplicar</button></div>
          <div className="row"><span>Tags</span><span>produto, lançamento</span><button className="btn">Aplicar</button></div>
        </div>
        <button className="btn">Reanalisar</button>
      </div>
    </div>
  )
}
