export function getToken(): string | null {
  return localStorage.getItem('authToken')
}
export function setToken(t: string) {
  localStorage.setItem('authToken', t)
}
export function clearToken() {
  localStorage.removeItem('authToken')
}
export function authHeaders(): HeadersInit {
  const t = getToken()
  return t ? { 'Authorization': `Bearer ${t}` } : {}
}
