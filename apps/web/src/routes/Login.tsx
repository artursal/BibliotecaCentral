import React, { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { getToken, setToken } from '../auth'

export default function Login() {
  const [usuario,setUsuario]=useState('thor')
  const [senha,setSenha]=useState('')
  const [erro,setErro]=useState('')
  const navigate = useNavigate()
  useEffect(()=>{
    if(getToken()) navigate('/')
  },[])
  async function entrar(e:React.FormEvent){
    e.preventDefault()
    setErro('')
    try{
      const res = await fetch('http://127.0.0.1:8001/auth/login',{
        method:'POST',
        headers:{'Content-Type':'application/json'},
        body: JSON.stringify({usuario, senha})
      })
      if(!res.ok){
        setErro('Credenciais inválidas')
        return
      }
      const data = await res.json()
      setToken(data.access_token)
      navigate('/')
    }catch{
      setErro('Falha de conexão')
    }
  }
  return (
    <div className="content" style={{alignItems:'center',justifyContent:'center'}}>
      <form className="panel vstack" onSubmit={entrar} style={{width:340}}>
        <div style={{fontWeight:700,fontSize:18}}>Acesso interno</div>
        <input className="input" placeholder="Usuário" value={usuario} onChange={e=>setUsuario(e.target.value)} />
        <input className="input" placeholder="Senha" type="password" value={senha} onChange={e=>setSenha(e.target.value)} />
        {erro && <div style={{color:'crimson'}}>{erro}</div>}
        <button className="btn primary" type="submit">Entrar</button>
      </form>
    </div>
  )
}
