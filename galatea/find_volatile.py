import sys
import re
from galatea.connector import GalateaConnector

def main():
    c = GalateaConnector('../config/connection.ini')
    c.connect()

    query = """
        SELECT
            p.proname as name,
            pg_get_function_identity_arguments(p.oid) as args,
            p.prosrc as src
        FROM pg_proc p
        JOIN pg_namespace n ON n.oid = p.pronamespace
        WHERE n.nspname = 'public'
          AND p.prokind = 'f'
          AND p.provolatile = 'v'
        ORDER BY p.proname;
    """
    rows = c.execute(query)
    
    keywords = ('saldo', 'estoque', 'total', 'calcula', 'soma', 'qtd', 'valor', 'get')
    
    found = []
    for r in rows:
        name = r['name'].lower()
        src = r['src'] or ''
        
        # Is it a balance/get function?
        if any(kw in name for kw in keywords):
            # Does it have DML?
            if not re.search(r'\b(INSERT|UPDATE|DELETE|TRUNCATE)\b', src, re.IGNORECASE):
                found.append(f"{r['name']}({r['args']})")
                
    print("\n--- Funcoes Encontradas ---")
    for f in found:
        print(f)
        
    c.close()

if __name__ == '__main__':
    main()
