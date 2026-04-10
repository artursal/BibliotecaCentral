import React, { useEffect, useMemo, useState } from 'react'
import { authHeaders } from '../auth'

export default function Biblioteca() {
  const [view,setView]=useState<'lista'|'grade'>('lista')
  const API='http://127.0.0.1:8001'
  const [itens,setItens]=useState<Array<any>>([])
  const [projeto,setProjeto]=useState<string>('')
  const [cliente,setCliente]=useState<string>('')
  const [area,setArea]=useState<string>('')
  const [topico,setTopico]=useState<string>('')
  const [tipo,setTipo]=useState<string>('Todos')
  const [q,setQ]=useState<string>('')
  const [selected,setSelected]=useState<Set<number>>(new Set())
  const [detailId,setDetailId]=useState<number|undefined>(undefined)
  const [detailItem,setDetailItem]=useState<any|undefined>(undefined)
  const [detailFiles,setDetailFiles]=useState<any[]>([])

  const [projetos,setProjetos]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [clientes,setClientes]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [areas,setAreas]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])
  const [topicos,setTopicos]=useState<Array<{id:string;nome:string;ativo:boolean}>>([])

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
  },[])

  const projetoId = useMemo(()=> projetos.find(p=>p.nome===projeto)?.id, [projetos,projeto])

  useEffect(()=>{
    async function fetchItens(){
      const url = new URL(`${API}/itens`)
      if(projetoId) url.searchParams.set('projeto_id', String(projetoId))
      if(tipo && tipo!=='Todos') url.searchParams.set('tipo', tipo)
      if(q) url.searchParams.set('q', q)
      const res = await fetch(url.toString(),{ headers:{ ...authHeaders() } })
      const data = await res.json()
      setItens(data)
    }
    fetchItens()
  },[API, projetoId, tipo, q])

  function openCuradoria(id:number){
    localStorage.setItem('curItemId', String(id))
    window.location.href = '/curadoria'
  }
  function toggleSel(id:number){
    setSelected(prev=> {
      const n = new Set(prev)
      n.has(id) ? n.delete(id) : n.add(id)
      return n
    })
  }
  function curadoriaLote(){
    if(selected.size===0){ alert('Selecione ao menos um item'); return }
    localStorage.setItem('curBatchIds', JSON.stringify(Array.from(selected)))
    window.location.href = '/curadoria'
  }
  async function openDetail(id:number){
    setDetailId(id)
    const it = await fetch(`${API}/itens/${id}`).then(r=>r.json()).catch(()=>null)
    setDetailItem(it||undefined)
    const fs = await fetch(`${API}/arquivos?item_id=${id}`).then(r=>r.json()).catch(()=>[])
    setDetailFiles(fs)
  }
  function closeDetail(){ setDetailId(undefined); setDetailItem(undefined); setDetailFiles([]) }
  return (
    <>
      <div className={`backdrop ${detailId?'show':''}`} onClick={closeDetail}/>
      <aside className={`rdrawer ${detailId?'open':''}`}>
        <div className="title">Detalhe do item</div>
        {!detailItem ? <span>Carregando…</span> : (
          <div className="vstack">
            <div className="row"><strong>Título</strong><span style={{flex:1}}>{detailItem.titulo}</span></div>
            <div className="row"><strong>Tipo</strong><span>{detailItem.tipo_conteudo}</span></div>
            <div className="row"><strong>Status técnico</strong><span>{detailItem.status_tecnico}</span></div>
            <div className="row"><strong>Status editorial</strong><span>{detailItem.status_editorial}</span></div>
            <div className="row"><strong>Status publicação</strong><span>{detailItem.status_publicacao}</span></div>
            <div className="vstack">
              <div style={{fontWeight:600}}>Arquivos vinculados</div>
              <div className="list">
                {detailFiles.map((f:any)=>(
                  <div key={f.id} className="row">
                    <span style={{flex:1}}>{f.nome_arquivo}</span>
                    <span>{f.status_sincronizacao}</span>
                  </div>
                ))}
                {detailFiles.length===0 && <div className="row"><span>Nenhum arquivo</span></div>}
              </div>
            </div>
            <div className="row">
              <button className="btn" onClick={()=>detailId && openCuradoria(detailId)}>Curadoria</button>
              <button className="btn" onClick={closeDetail}>Fechar</button>
            </div>
          </div>
        )}
      </aside>
      <div className="panel filters">
        <select value={projeto} onChange={e=>setProjeto(e.target.value)}>
          <option value="">Projeto: Todos</option>
          {projetos.map(p=><option key={p.id} value={p.nome}>{p.nome}</option>)}
        </select>
        <select value={cliente} onChange={e=>setCliente(e.target.value)}>
          <option value="">Cliente: Todos</option>
          {clientes.map(c=><option key={c.id} value={c.nome}>{c.nome}</option>)}
        </select>
        <select value={area} onChange={e=>setArea(e.target.value)}>
          <option value="">Área: Todas</option>
          {areas.map(a=><option key={a.id} value={a.nome}>{a.nome}</option>)}
        </select>
        <select value={topico} onChange={e=>setTopico(e.target.value)}>
          <option value="">Tópico: Todos</option>
          {topicos.map(t=><option key={t.id} value={t.nome}>{t.nome}</option>)}
        </select>
        <select value={tipo} onChange={e=>setTipo(e.target.value)}>
          <option>Todos</option>
          <option>video</option>
          <option>imagem</option>
          <option>documento</option>
          <option>texto</option>
        </select>
        <input className="input" placeholder="Buscar por título" value={q} onChange={e=>setQ(e.target.value)} />
        <div className="hstack">
          <button className={`btn ${view==='lista'?'primary':''}`} onClick={()=>setView('lista')}>Lista</button>
          <button className={`btn ${view==='grade'?'primary':''}`} onClick={()=>setView('grade')}>Grade</button>
          <button className="btn" onClick={curadoriaLote}>Curadoria (lote)</button>
        </div>
      </div>
      {view==='lista' ? (
        <div className="panel list">
          {itens.map((i:any,idx:number)=>(
            <div key={idx} className="row">
              <input type="checkbox" onChange={()=>toggleSel(i.id)} checked={selected.has(i.id)} />
              <span style={{width:120}}>{i.tipo_conteudo}</span>
              <span style={{flex:1}}>{i.titulo}</span>
              <button className="btn" onClick={()=>openDetail(i.id)}>Detalhe</button>
              <button className="btn" onClick={()=>openCuradoria(i.id)}>Curadoria</button>
            </div>
          ))}
        </div>
      ) : (
        <div className="cardgrid">
          {itens.map((i:any,idx:number)=>(
            <div key={idx} className="card">
              <div style={{height:90,background:'#e5e7eb',borderRadius:6}}></div>
              <div style={{marginTop:8,fontWeight:600}}>{i.titulo}</div>
              <div>{i.tipo_conteudo}</div>
              <div className="hstack" style={{marginTop:8}}>
                <input type="checkbox" onChange={()=>toggleSel(i.id)} checked={selected.has(i.id)} />
                <button className="btn" onClick={()=>openDetail(i.id)}>Detalhe</button>
                <button className="btn" onClick={()=>openCuradoria(i.id)}>Curadoria</button>
              </div>
            </div>
          ))}
        </div>
      )}
    </>
  )
}
