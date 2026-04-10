import React, { useEffect, useState } from 'react'

export default function Aparencia(){
  const [theme,setTheme]=useState<'light'|'dark'>('light')
  const [primary,setPrimary]=useState('#111827')
  const palettes = [
    {name:'Slate', hex:'#111827'},
    {name:'Indigo', hex:'#4f46e5'},
    {name:'Violet', hex:'#7c3aed'},
    {name:'Rose', hex:'#e11d48'},
    {name:'Emerald', hex:'#059669'},
    {name:'Amber', hex:'#d97706'}
  ]
  useEffect(()=>{
    const t = (localStorage.getItem('ui-theme') as 'light'|'dark') || 'light'
    const p = localStorage.getItem('ui-primary') || '#111827'
    setTheme(t)
    setPrimary(p)
  },[])
  function applyTheme(t:'light'|'dark'){
    setTheme(t)
    document.documentElement.setAttribute('data-theme', t)
    localStorage.setItem('ui-theme', t)
  }
  function applyPrimary(hex:string){
    setPrimary(hex)
    document.documentElement.style.setProperty('--primary', hex)
    localStorage.setItem('ui-primary', hex)
  }
  function reset(){
    applyTheme('light')
    applyPrimary('#111827')
  }
  return (
    <div className="vstack">
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Aparência</div>
        <div className="hstack">
          <button className={`btn ${theme==='light'?'primary':''}`} onClick={()=>applyTheme('light')}>Claro</button>
          <button className={`btn ${theme==='dark'?'primary':''}`} onClick={()=>applyTheme('dark')}>Escuro</button>
        </div>
      </div>
      <div className="panel vstack">
        <div style={{fontWeight:600}}>Paleta de cores</div>
        <div className="palette">
          {palettes.map(p=>(
            <div key={p.name} className={`swatch ${primary===p.hex?'active':''}`} style={{background:p.hex}} onClick={()=>applyPrimary(p.hex)} title={p.name}/>
          ))}
        </div>
        <div className="hstack">
          <label>Cor personalizada</label>
          <input type="color" value={primary} onChange={e=>applyPrimary(e.target.value)} />
          <button className="btn" onClick={reset}>Restaurar padrão</button>
        </div>
      </div>
      <div className="panel">
        <div style={{fontWeight:600, marginBottom:8}}>Prévia</div>
        <div className="hstack">
          <button className="btn">Ação</button>
          <button className="btn primary">Ação primária</button>
        </div>
      </div>
    </div>
  )
}
