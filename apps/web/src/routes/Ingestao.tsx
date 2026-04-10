import React, { useState } from 'react'

export default function Ingestao() {
  const [origens, setOrigens] = useState<string[]>(['gdrive'])
  const [lote, setLote] = useState('Lote Abril')
  const [arquivos] = useState([{n:'video1.mp4',t:'video'},{n:'imagem1.jpg',t:'imagem'},{n:'doc1.pdf',t:'documento'}])
  const toggle = (v:string)=> setOrigens(o=> o.includes(v) ? o.filter(x=>x!==v) : [...o,v])
  return (
    <>
      <div className="panel vstack">
        <div className="hstack">
          <div className="hstack">
            <button className={`btn ${origens.includes('gdrive')?'primary':''}`} onClick={()=>toggle('gdrive')}>Google Drive</button>
            <button className={`btn ${origens.includes('filesystem')?'primary':''}`} onClick={()=>toggle('filesystem')}>Sistema de Arquivos</button>
            <button className={`btn ${origens.includes('onedrive')?'primary':''}`} onClick={()=>toggle('onedrive')}>OneDrive</button>
          </div>
          <input className="input" value={lote} onChange={e=>setLote(e.target.value)} placeholder="Nome do lote"/>
          <button className="btn primary">Importar pasta/lote</button>
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Arquivos detectados</div>
        <div className="list">
          {arquivos.map((a,i)=>(
            <div key={i} className="row">
              <span style={{width:160}}>{a.t}</span>
              <span>{a.n}</span>
            </div>
          ))}
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Progresso de consolidação</div>
        <div className="row"><div style={{flex:1,height:10,background:'#e5e7eb',borderRadius:6}}><div style={{width:'64%',height:10,background:'#111827',borderRadius:6}}/></div><span>64%</span></div>
        <div className="row"><span>Sugestão inicial de classificação</span><button className="btn">Aplicar ao lote</button></div>
        <div className="list">
          <div className="row"><span>Projeto</span><span>Galatea</span></div>
          <div className="row"><span>Cliente</span><span>Interno</span></div>
          <div className="row"><span>Área</span><span>Produto</span></div>
          <div className="row"><span>Tópico</span><span>Lançamento</span></div>
        </div>
      </div>
    </>
  )
}
