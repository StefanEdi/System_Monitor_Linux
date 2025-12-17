#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'
get_cpu_usage() {
    top -bn1 | grep "Cpu(s)" | awk '{printf "%.1f", $2 + $4 + $6}'

}
get_ram_usage() {
    free -m | awk '/Mem:/ {printf "%.1f", $3*100/$2}'
}
get_disk_usage() {
    df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}'
}
get_cpu_temp() {
    sensors | awk '/Package id 0:/ {x=$4; gsub(/[+°C]/,"",x); print x; exit}'
}
get_gpu_temp() {
    sensors | awk '/^GPU:/ {x=$2; gsub(/[+°C]/,"",x); print x; exit}'
}
timestamp=$(date +"%F %T")
cpu=$(get_cpu_usage)
ram=$(get_ram_usage)
disk=$(get_disk_usage)
cpu_t=$(get_cpu_temp)
gpu_t=$(get_gpu_temp)

log_file="logs/sysmon.csv"

if [[ ! -f "$log_file" ]]; then
    echo "timestamp,cpu,ram,disk,cpu_temp,gpu_temp" > "$log_file"
fi

echo "$timestamp,$cpu,$ram,$disk,$cpu_t,$gpu_t" >> "$log_file"

