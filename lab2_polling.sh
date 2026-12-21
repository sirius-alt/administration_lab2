cat << 'EOF' > ~/lab2_polling.sh

DURATION=${1:-10}
INTERVAL=0.5
TMPFILE=$(mktemp)

echo "Polling-мониторинг запущен на ${DURATION} секунд"
echo "Интервал опроса: ${INTERVAL} сек"
echo "Фильтр: kernel threads исключены"

START_TIME=$(date +%s)

while true; do
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    if (( ELAPSED >= DURATION )); then
        break
    fi
    ps -e -o pid=,comm= | grep -v '\[' | awk '{print $1}' >> "$TMPFILE"
    sleep "$INTERVAL"
done

UNIQUE_COUNT=$(sort -u "$TMPFILE" | wc -l)
rm -f "$TMPFILE"

echo "Polling зафиксировал уникальных процессов: $UNIQUE_COUNT"
echo "$UNIQUE_COUNT" > /tmp/lab2_polling_result.txt
EOF
