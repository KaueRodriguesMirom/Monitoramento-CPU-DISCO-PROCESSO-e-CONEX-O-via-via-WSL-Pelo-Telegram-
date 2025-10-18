#!/bin/bash

# Dados do Telegram
BOT_TOKEN="8350392748:AAGevoj4xEdGj1SerE4gvzpShZ_qRCDz908"
CHAT_ID="5372755390"

# Limites
CPU_LIMIT=80
MEM_LIMIT=80
DISK_LIMIT=80

# Processo crítico a monitorar
PROCESSO="bash"  # troque pelo nome do processo que você quer monitorar

# Arquivo de log
LOG_FILE="$HOME/monitoramento_sistema.log"

# Data e hora
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Uso de CPU
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
CPU_USAGE_INT=${CPU_USAGE%.*}

# Uso de memória
MEM_USAGE=$(free | grep Mem | awk '{printf("%.0f", $3/$2 * 100.0)}')

# Uso de disco
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')

# Conectividade com a internet
ping -c 1 google.com > /dev/null 2>&1
INTERNET_OK=$?

# Verificação de processo
pgrep -x "$PROCESSO" > /dev/null
PROCESS_OK=$?

# Grava no log
echo "$TIMESTAMP | CPU: ${CPU_USAGE_INT}% | MEM: ${MEM_USAGE}% | DISK: ${DISK_USAGE}%" >> "$LOG_FILE"

# Alertas
if [ "$CPU_USAGE_INT" -gt "$CPU_LIMIT" ]; then
    ALERT="⚠️ ALERTA: CPU acima de ${CPU_LIMIT}% (${CPU_USAGE_INT}%)"
    echo "$TIMESTAMP | $ALERT" >> "$LOG_FILE"
    curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d chat_id="$CHAT_ID" \
        -d text="$ALERT"
fi

if [ "$MEM_USAGE" -gt "$MEM_LIMIT" ]; then
    ALERT="⚠️ ALERTA: MEMÓRIA acima de ${MEM_LIMIT}% (${MEM_USAGE}%)"
    echo "$TIMESTAMP | $ALERT" >> "$LOG_FILE"
    curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d chat_id="$CHAT_ID" \
        -d text="$ALERT"
fi

if [ "$DISK_USAGE" -gt "$DISK_LIMIT" ]; then
    ALERT="⚠️ ALERTA: DISCO acima de ${DISK_LIMIT}% (${DISK_USAGE}%)"
    echo "$TIMESTAMP | $ALERT" >> "$LOG_FILE"
    curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d chat_id="$CHAT_ID" \
        -d text="$ALERT"
fi

if [ "$INTERNET_OK" -ne 0 ]; then
    ALERT="⚠️ ALERTA: Sem conexão com a internet"
    echo "$TIMESTAMP | $ALERT" >> "$LOG_FILE"
    curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d chat_id="$CHAT_ID" \
        -d text="$ALERT"
fi

if [ "$PROCESS_OK" -ne 0 ]; then
    ALERT="⚠️ ALERTA: Processo '$PROCESSO' não está rodando"
    echo "$TIMESTAMP | $ALERT" >> "$LOG_FILE"
    curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d chat_id="$CHAT_ID" \
        -d text="$ALERT"
fi
