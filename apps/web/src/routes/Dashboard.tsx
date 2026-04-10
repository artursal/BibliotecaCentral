import React from 'react'
import { useOutletContext } from 'react-router-dom'

export default function Dashboard() {
  const { projeto } = useOutletContext() as { projeto: string }
  const kpis = [
    { t: 'Volume do acervo', v: '1.248' },
    { t: 'Lotes pendentes', v: '7' },
    { t: 'Vídeos prontos', v: '14' },
    { t: 'Publicações recentes', v: '9' },
    { t: 'Pendências', v: '5' },
    { t: 'Projetos ativos', v: '3' }
  ]
  return (
    <>
      <div className="panel">
        <div className="row"><strong>Projeto</strong><span>{projeto}</span></div>
      </div>
      <div className="kpi">
        {kpis.map((k,i)=>(
          <div key={i} className="card">
            <div>{k.t}</div>
            <div style={{fontSize:28,fontWeight:700}}>{k.v}</div>
          </div>
        ))}
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Visão por projeto</div>
        <div className="list">
          <div className="row"><span>Galatea</span><span>724 itens</span></div>
          <div className="row"><span>Atlas</span><span>321 itens</span></div>
          <div className="row"><span>Hermes</span><span>203 itens</span></div>
        </div>
      </div>
    </>
  )
}
