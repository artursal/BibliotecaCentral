import psycopg2
import time
from datetime import datetime

HOST     = "thor.aas.eti.br"
USER     = "thor"
PASSWORD = "260918"
PORT     = 5433

# Lista de bases identificadas com pendências (Ordenada por Volume DESC)
# Dados obtidos na auditoria prévia
pending_bases = [
    ("comfitasdb", 42263),
    ("ecotechdb", 31769),
    ("suldistdb", 26883),
    ("sulcompdb", 19409),
    ("juncaodb", 16837),
    ("multinstdb", 16418),
    ("instrudb", 14137),
    ("eletrocampdb", 7635),
    ("solutionsp", 3422),
    ("solutiontestedb", 2529),
    ("arbeitdb", 1661),
    ("bluemgcadb", 1676),
    ("jmglobosdb", 929),
    ("asapdb", 583),
    ("brlightgeral", 489),
    ("brlightspspdb", 550),
    ("tecfluxdb", 309),
    ("aragondb", 339),
    ("solutionce", 238),
    ("eragondb", 196),
    ("tecfluxtestedb", 190),
    ("atibaia", 142),
    ("gesso", 141),
    ("dragondb", 158),
    ("bluespspdb", 84),
    ("ccidb", 44),
    ("pbkdb", 35),
    ("arbeitesdb", 5),
    ("rogeriodb", 1)
]

# Carregar o script SQL de purga
with open("purga_brutal_universal.sql", "r") as f:
    sql_purge = f.read()

log_file = "reports/purga_massiva_log.txt"

print(f">>> INICIANDO PURGA MASSIVA EM {len(pending_bases)} BANCOS <<<")
print(f"Log: {log_file}")

with open(log_file, "a") as log:
    log.write(f"\n--- SESSÃO DE PURGA MASSIVA: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')} ---\n")

    for db, expected_count in pending_bases:
        start_time = time.time()
        print(f"[{db:<15}] Pendentes: {expected_count:<7} | Iniciando...", end=" ", flush=True)
        
        try:
            # Conectar ao banco
            conn = psycopg2.connect(
                host=HOST, port=PORT, dbname=db,
                user=USER, password=PASSWORD,
                sslmode="disable",
                connect_timeout=15
            )
            conn.autocommit = True
            cur = conn.cursor()
            
            # Executar script de purga
            cur.execute(sql_purge)
            
            # Capturar logs do Postgres (NOTICES)
            notices = conn.notices
            duration = time.time() - start_time
            
            print(f"✅ OK ({duration:.1f}s)")
            log.write(f"[{datetime.now().strftime('%H:%M:%S')}] {db}: SUCESSO. Pendência inicial: {expected_count}. Duração: {duration:.1f}s\n")
            for n in notices:
                log.write(f"  {n.strip()}\n")
            
            conn.close()
            
            # Pequeno intervalo entre bancos para respiro do servidor
            time.sleep(1)
            
        except Exception as e:
            print(f"❌ ERRO")
            error_msg = str(e).splitlines()[0]
            log.write(f"[{datetime.now().strftime('%H:%M:%S')}] {db}: ERRO -> {error_msg}\n")
            # Conforme instrução do usuário: registrar erro e pular para o próximo

print("\n>>> PURGA MASSIVA CONCLUÍDA <<<")
log.write(f"--- FIM DA SESSÃO ---\n")
