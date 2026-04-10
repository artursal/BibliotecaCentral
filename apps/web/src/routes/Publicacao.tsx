import React, { useState } from 'react'

export default function Publicacao() {
  const [privacidade,setPrivacidade]=useState('unlisted')
  const [status,setStatus]=useState({editorial:'aprovado',tecnico:'concluido',publicacao:'nao_enviado'})
  return (
    <>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Preparar vídeo para YouTube</div>
        <div className="row">
          <label>Privacidade</label>
          <select value={privacidade} onChange={e=>setPrivacidade(e.target.value)}>
            <option value="public">Público</option>
            <option value="unlisted">Não listado</option>
            <option value="private">Privado</option>
          </select>
          <button className="btn primary">Publicar</button>
          <button className="btn">Reagendar</button>
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Status</div>
        <div className="row"><span>Editorial</span><span>{status.editorial}</span></div>
        <div className="row"><span>Técnico</span><span>{status.tecnico}</span></div>
        <div className="row"><span>Publicação</span><span>{status.publicacao}</span></div>
        <div className="row"><span>Link</span><span>-</span></div>
        <div className="row"><span>ID</span><span>-</span></div>
        <div className="row"><button className="btn">Reenviar</button></div>
      </div>
    </>
  )
}
