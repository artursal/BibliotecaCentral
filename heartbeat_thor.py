import requests
import sys
import os
from datetime import datetime

# =============================================================================
# heartbeat_thor.py
# Monitoramento de Backups via Telegram
# =============================================================================

TOKEN = "8543771695:AAGyVg44E7rQIORst9wcSpFom9AHJqMqJ5M"
CHAT_ID = "7564952411"
LOG_FILE = "/srv/sdb/backup/backup_history.log"

def send_telegram(message):
    url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
    payload = {
        "chat_id": CHAT_ID,
        "text": message,
        "parse_mode": "Markdown"
    }
    try:
        response = requests.post(url, json=payload, timeout=10)
        print(f"TELEGRAM STATUS: {response.status_code}")
        print(f"TELEGRAM RESPONSE: {response.text}")
        return response.status_code == 200
    except Exception as e:
        print(f"Erro ao enviar Telegram: {e}")
        return False

def parse_logs():
    if not os.path.exists(LOG_FILE):
        return "⚠️ Erro: Arquivo de log não encontrado."

    with open(LOG_FILE, "r") as f:
        lines = f.readlines()

    # Procurar pela última execução (último bloco de ===============)
    # Mas como queremos um resumo, vamos pegar o que aconteceu "hoje"
    today_str = datetime.now().strftime("%d/%m/%Y")
    
    backups_ok = 0
    backups_err = 0
    success_list = []
    failed_dbs = []
    
    current_db = "Desconhecido"
    current_size = "?"
    is_today = False
    
    for line in lines:
        if "DATA:" in line:
            is_today = today_str in line
            
        if is_today:
            if "BANCO:" in line:
                current_db = line.split("BANCO:")[1].strip()
            if "Upload S3" in line:
                if "SUCESSO" in line:
                    backups_ok += 1
                    # Capturar o tamanho do upload ex: Upload S3 (96M): SUCESSO
                    try:
                        current_size = line.split("(")[1].split(")")[0]
                    except:
                        current_size = "?"
                else:
                    backups_err += 1
                    failed_dbs.append(current_db)
            if "Duração:" in line:
                duration = line.split("Duração:")[1].strip()
                success_list.append(f"{current_db} ({current_size}) | Tempo: {duration}")
            if "ERRO: pg_dump" in line:
                backups_err += 1
                failed_dbs.append(current_db + " (Dump)")

    # Status Final
    if backups_err == 0 and backups_ok > 0:
        status_emoji = "✅"
        resumo = f"Todos os {backups_ok} backups foram concluídos com sucesso."
    elif backups_ok == 0 and backups_err == 0:
        status_emoji = "⚪"
        resumo = "Nenhum backup processado no período."
    else:
        status_emoji = "⚠️"
        resumo = f"Problemas detectados! {backups_ok} OK, {backups_err} FALHAS."

    msg = f"{status_emoji} *Heartbeat Thor: Relatório de Backup*\n"
    msg += f"📅 Data: {datetime.now().strftime('%d/%m/%Y %H:%M')}\n"
    msg += f"📊 Resumo: {resumo}\n"
    
    if success_list:
        msg += f"\n✅ *Sucessos:*\n"
        for item in success_list:
            msg += f"- {item}\n"
    
    if failed_dbs:
        msg += f"\n❌ *Falhas:*\n"
        for db in list(set(failed_dbs)):
            msg += f"- {db}\n"

    return msg

if __name__ == "__main__":
    report = parse_logs()
    print(report)
    send_telegram(report)
