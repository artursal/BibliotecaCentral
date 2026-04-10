import React, { useEffect, useState } from 'react'
import { NavLink, Routes, Route, Outlet, useNavigate, Navigate } from 'react-router-dom'
import Dashboard from './routes/Dashboard'
import Ingestao from './routes/Ingestao'
import Biblioteca from './routes/Biblioteca'
import Curadoria from './routes/Curadoria'
import Publicacao from './routes/Publicacao'
import Projetos from './routes/cadastros/Projetos'
import Clientes from './routes/cadastros/Clientes'
import Areas from './routes/cadastros/Areas'
import Topicos from './routes/cadastros/Topicos'
import Aparencia from './routes/config/Aparencia'
import Login from './routes/Login'
import { clearToken, getToken } from './auth'

function Icon({name}:{name:string}) {
  if (name==='dashboard') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M3 3h8v8H3V3zm10 0h8v5h-8V3zM3 13h8v8H3v-8zm10 3h8v5h-8v-5z"/></svg>
  )
  if (name==='ingestao') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M4 4h9l5 5v11a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zm9 0v5h5"/><path d="M12 12v5m0 0l-2-2m2 2l2-2"/></svg>
  )
  if (name==='biblioteca') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M4 3h6v18H4zM14 3h6v18h-6z"/></svg>
  )
  if (name==='curadoria') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M4 4h16v16H4z"/><path d="M8 16l8-8"/></svg>
  )
  if (name==='publicacao') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M4 4h16v12H4z"/><path d="M10 9l6 3-6 3V9z"/><path d="M4 20h16"/></svg>
  )
  if (name==='sun') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M2 12h2M20 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/></svg>
  )
  if (name==='moon') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>
  )
  if (name==='settings') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M12 8a4 4 0 1 1 0 8 4 4 0 0 1 0-8zm8.94 4a7 7 0 0 0-.12-1l2.06-1.59-2-3.46-2.45.5a7 7 0 0 0-1.73-1l-.37-2.48H8.67l-.37 2.48a7 7 0 0 0-1.73 1l-2.45-.5-2 3.46L4.18 11a7 7 0 0 0 0 2l-2.06 1.59 2 3.46 2.45-.5a7 7 0 0 0 1.73 1l.37 2.48h6.66l.37-2.48a7 7 0 0 0 1.73-1l2.45.5 2-3.46L20.82 13c.08-.33.12-.66.12-1z"/></svg>
  )
  if (name==='cadastros') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M3 4h18v4H3zM3 10h18v4H3zM3 16h18v4H3z"/></svg>
  )
  if (name==='projetos' || name==='clientes' || name==='areas' || name==='topicos') return (
    <svg className="icon" viewBox="0 0 24 24" fill="currentColor"><path d="M4 4h16v4H4zM4 10h10v4H4zM4 16h7v4H4z"/></svg>
  )
  return null
}

function Layout() {
  const navigate = useNavigate()
  const [projeto, setProjeto] = useState('Galatea')
  const [menuOpen, setMenuOpen] = useState(false)
  const [theme, setTheme] = useState<'light'|'dark'>('light')
  const [primary, setPrimary] = useState<string>('#111827')
  const links = [
    {to:'/', label:'Dashboard', icon:'dashboard', end:true},
    {to:'/ingestao', label:'Ingestão', icon:'ingestao'},
    {to:'/biblioteca', label:'Biblioteca', icon:'biblioteca'},
    {to:'/curadoria', label:'Curadoria', icon:'curadoria'},
    {to:'/publicacao', label:'Publicação', icon:'publicacao'}
  ]
  const cadastroLinks = [
    {to:'/cadastros/projetos', label:'Projetos', icon:'projetos'},
    {to:'/cadastros/clientes', label:'Clientes', icon:'clientes'},
    {to:'/cadastros/areas', label:'Áreas', icon:'areas'},
    {to:'/cadastros/topicos', label:'Tópicos', icon:'topicos'}
  ]

  useEffect(()=>{
    const saved = localStorage.getItem('ui-theme') as 'light'|'dark'|null
    const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches
    const t = saved || (prefersDark ? 'dark' : 'light')
    setTheme(t)
    document.documentElement.setAttribute('data-theme', t)
    const p = localStorage.getItem('ui-primary') || '#111827'
    setPrimary(p)
    document.documentElement.style.setProperty('--primary', p)
  },[])

  function toggleTheme(){
    const t = theme==='light' ? 'dark' : 'light'
    setTheme(t)
    document.documentElement.setAttribute('data-theme', t)
    localStorage.setItem('ui-theme', t)
  }
  function setPrimaryColor(hex:string){
    setPrimary(hex)
    document.documentElement.style.setProperty('--primary', hex)
    localStorage.setItem('ui-primary', hex)
  }
  const palettes = [
    {name:'Slate', hex:'#111827'},
    {name:'Indigo', hex:'#4f46e5'},
    {name:'Violet', hex:'#7c3aed'},
    {name:'Rose', hex:'#e11d48'},
    {name:'Emerald', hex:'#059669'},
    {name:'Amber', hex:'#d97706'}
  ]
  useEffect(()=>{
    const t = getToken()
    if(!t){
      navigate('/login')
    }
  },[])
  return (
    <div className="app">
      <div className={`backdrop ${menuOpen?'show':''}`} onClick={()=>setMenuOpen(false)} />
      <aside className={`drawer ${menuOpen?'open':''}`}>
        <div className="title">Biblioteca Central</div>
        <nav className="nav">
          {links.map(l=>(
            <NavLink
              key={l.to}
              to={l.to}
              end={Boolean(l.end)}
              className={({isActive})=> isActive ? 'active' : undefined}
              onClick={()=>setMenuOpen(false)}
            >
              <Icon name={l.icon} />
              <span>{l.label}</span>
            </NavLink>
          ))}
        </nav>
        <div className="title">Cadastros</div>
        <nav className="nav">
          {cadastroLinks.map(l=>(
            <NavLink
              key={l.to}
              to={l.to}
              className={({isActive})=> isActive ? 'active' : undefined}
              onClick={()=>setMenuOpen(false)}
            >
              <Icon name={l.icon} />
              <span>{l.label}</span>
            </NavLink>
          ))}
        </nav>
        <div className="title">Configurações</div>
        <nav className="nav">
          <NavLink to="/config/aparencia" className={({isActive})=> isActive ? 'active' : undefined} onClick={()=>setMenuOpen(false)}>
            <Icon name="settings" />
            <span>Aparência</span>
          </NavLink>
        </nav>
        <div className="section">Tema</div>
        <div className="hstack">
          <button className="themebtn" aria-label="Tema" onClick={toggleTheme}>
            <Icon name={theme==='light'?'moon':'sun'} />
          </button>
          <span>{theme==='light'?'Claro':'Escuro'}</span>
        </div>
        <div className="section">Cores</div>
        <div className="palette">
          {palettes.map(p=>(
            <div
              key={p.name}
              className={`swatch ${primary===p.hex?'active':''}`}
              style={{background:p.hex}}
              onClick={()=>setPrimaryColor(p.hex)}
              title={p.name}
            />
          ))}
        </div>
      </aside>
      <header className="header">
        <div className="hstack">
          <button className="burger" aria-label="Menu" onClick={()=>setMenuOpen(true)}>
            <span className="bar" />
          </button>
          <span>Menu</span>
        </div>
        <div className="hstack">
          <button className="btn" onClick={()=>{ clearToken(); navigate('/login') }}>Sair</button>
          <label>Projeto</label>
          <select value={projeto} onChange={e=>setProjeto(e.target.value)}>
            <option>Galatea</option>
            <option>Atlas</option>
            <option>Hermes</option>
          </select>
        </div>
      </header>
      <main className="content">
        <Outlet context={{projeto}} />
      </main>
    </div>
  )
}

export default function App() {
  return (
    <Routes>
      <Route path="login" element={<Login />} />
      <Route element={<Layout />}>
        <Route index element={<Dashboard />} />
        <Route path="ingestao" element={<Ingestao />} />
        <Route path="biblioteca" element={<Biblioteca />} />
        <Route path="curadoria" element={<Curadoria />} />
        <Route path="publicacao" element={<Publicacao />} />
        <Route path="cadastros">
          <Route path="projetos" element={<Projetos />} />
          <Route path="clientes" element={<Clientes />} />
          <Route path="areas" element={<Areas />} />
          <Route path="topicos" element={<Topicos />} />
        </Route>
        <Route path="config">
          <Route path="aparencia" element={<Aparencia />} />
        </Route>
      </Route>
    </Routes>
  )
}
