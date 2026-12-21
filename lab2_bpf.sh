cat << 'EOF' > ~/lab2_bpf.sh

DURATION=${1:-10}

echo "eBPF-мониторинг запущен на ${DURATION} секунд"

sudo bpftrace -e "
tracepoint:syscalls:sys_enter_clone,
tracepoint:syscalls:sys_enter_clone3,
tracepoint:syscalls:sys_enter_fork,
tracepoint:syscalls:sys_enter_vfork,
tracepoint:syscalls:sys_enter_execve
/comm != \"bpftrace\"/
{
    @total = count();
}

interval:s:${DURATION}
{
    exit();
}
" 2>&1 | tee /tmp/lab2_bpf_output.txt

TOTAL=$(grep -E '@total:' /tmp/lab2_bpf_output.txt | grep -oE '[0-9]+' | tail -1)

if [ -z "$TOTAL" ]; then
    echo "Не удалось извлечь число. Содержимое файла:"
    cat /tmp/lab2_bpf_output.txt
    exit 1
fi

echo "$TOTAL" > /tmp/lab2_bpf_result.txt
echo "eBPF зафиксировал событий: $TOTAL"
EOF
