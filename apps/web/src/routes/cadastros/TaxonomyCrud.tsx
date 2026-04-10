import React, { useEffect, useMemo, useState } from 'react'
import { authHeaders } from '../../auth'

type Item = { id: number; nome: string; slug: string; ativo: boolean }

const API_BASE = (import.meta as any).env?.VITE_API_BASE || 'http://127.0.0.1:8001'

export default function TaxonomyCrud({storageKey, singular, plural}:{storageKey:string; singular:string; plural:string}) {
  const [items,setItems]=useState<Item[]>([])
  const [query,setQuery]=useState('')
  const [nome,setNome]=useState('')
  const [editId,setEditId]=useState<number|undefined>(undefined)
  const [editNome,setEditNome]=useState('')
  const [loading,setLoading]=useState(false)
  const [error,setError]=useState<string|undefined>(undefined)

  const kind = storageKey.split('.').pop() // 'projetos' | 'clientes' | 'areas' | 'topicos'

  async function fetchList(q?:string){
    setLoading(true); setError(undefined)
    try{
      const url = new URL(`${API_BASE}/${kind}`)
      if(q) url.searchParams.set('q', q)
      const res = await fetch(url.toString(),{ headers: { ...authHeaders() } })
      if(!res.ok) throw new Error(`GET ${res.status}`)
      const data = await res.json() as Item[]
      setItems(data)
    }catch(e:any){
      setError('Falha ao carregar dados')
      // fallback ao localStorage apenas para visual
      try{
        const raw=localStorage.getItem(storageKey)
        if(raw){ setItems(JSON.parse(raw) as Item[]) }
      }catch{}
    }finally{
      setLoading(false)
    }
  }

  useEffect(()=>{ fetchList() },[]) // eslint-disable-line

  const filtered = useMemo(()=>{
    const q=query.trim().toLowerCase()
    if(!q) return items
    return items.filter(i=> i.nome.toLowerCase().includes(q) || i.slug.includes(q))
  },[items,query])

  async function add() {
    const n = nome.trim()
    if(!n) return
    const res = await fetch(`${API_BASE}/${kind}`,{
      method:'POST',
      headers:{'Content-Type':'application/json', ...authHeaders()},
      body: JSON.stringify({nome:n, ativo:true})
    })
    if(!res.ok) { setError('Erro ao adicionar'); return }
    setNome('')
    fetchList(query)
  }

  function startEdit(id:number) {
    const it = items.find(x=>x.id===id)
    if(!it) return
    setEditId(id)
    setEditNome(it.nome)
  }

  async function saveEdit() {
    if(!editId) return
    const n = editNome.trim()
    if(!n) { setEditId(undefined); return }
    const res = await fetch(`${API_BASE}/${kind}/${editId}`,{
      method:'PATCH',
      headers:{'Content-Type':'application/json', ...authHeaders()},
      body: JSON.stringify({nome:n})
    })
    if(!res.ok) { setError('Erro ao salvar'); return }
    setEditId(undefined)
    setEditNome('')
    fetchList(query)
  }

  async function toggleAtivo(id:number) {
    const current = items.find(i=>i.id===id)
    if(!current) return
    const res = await fetch(`${API_BASE}/${kind}/${id}`,{
      method:'PATCH',
      headers:{'Content-Type':'application/json', ...authHeaders()},
      body: JSON.stringify({ativo: !current.ativo})
    })
    if(!res.ok) { setError('Erro ao atualizar'); return }
    fetchList(query)
  }

  async function remove(id:number) {
    const res = await fetch(`${API_BASE}/${kind}/${id}`,{method:'DELETE', headers:{ ...authHeaders() }})
    if(!res.ok && res.status!==204) { setError('Erro ao excluir'); return }
    fetchList(query)
  }

  return (
    <div className="vstack">
      <div className="panel vstack">
        <div style={{fontWeight:600}}>{plural}</div>
        <div className="hstack">
          <input className="input" placeholder={`Buscar ${plural.toLowerCase()}`} value={query} onChange={e=>{setQuery(e.target.value); fetchList(e.target.value)}} />
          <input className="input" placeholder={`Novo ${singular.toLowerCase()}`} value={nome} onChange={e=>setNome(e.target.value)} />
          <button className="btn primary" onClick={add}>Adicionar</button>
          {loading && <span>Carregando…</span>}
          {error && <span style={{color:'crimson'}}>{error}</span>}
        </div>
      </div>
      <div className="panel list">
        {filtered.map(i=>(
          <div key={i.id} className="row" style={{gap:12}}>
            {editId===i.id ? (
              <>
                <input className="input" value={editNome} onChange={e=>setEditNome(e.target.value)} />
                <button className="btn primary" onClick={saveEdit}>Salvar</button>
                <button className="btn" onClick={()=>{setEditId(undefined); setEditNome('')}}>Cancelar</button>
              </>
            ) : (
              <>
                <span style={{flex:1, fontWeight:600}}>{i.nome}</span>
                <span style={{width:100, opacity:.7}}>{i.ativo?'Ativo':'Inativo'}</span>
                <button className="btn" onClick={()=>toggleAtivo(i.id)}>{i.ativo?'Desativar':'Ativar'}</button>
                <button className="btn" onClick={()=>startEdit(i.id)}>Editar</button>
                <button className="btn" onClick={()=>remove(i.id)}>Excluir</button>
              </>
            )}
          </div>
        ))}
        {filtered.length===0 && !loading && (
          <div className="row"><span>Nenhum registro</span></div>
        )}
      </div>
    </div>
  )
}
