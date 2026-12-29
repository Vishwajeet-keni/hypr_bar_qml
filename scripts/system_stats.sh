#!/bin/bash

# Read coretemp "Package id 0" directly from sysfs instead of spawning `sensors`
temp_raw=0
for h in /sys/class/hwmon/hwmon*; do
    [ -r "$h/name" ] || continue
    IFS= read -r name < "$h/name"
    [ "$name" = "coretemp" ] || continue
    for lbl in "$h"/temp*_label; do
        [ -r "$lbl" ] || continue
        IFS= read -r label < "$lbl"
        if [ "$label" = "Package id 0" ]; then
            input="${lbl%_label}_input"
            [ -r "$input" ] && IFS= read -r temp_raw < "$input"
            break 2
        fi
    done
    if [ "$temp_raw" -eq 0 ] && [ -r "$h/temp1_input" ]; then
        IFS= read -r temp_raw < "$h/temp1_input"
    fi
    break
done

# Read CPU jiffies from /proc/stat and compute delta from previous poll (tmpfs)
state_file="${XDG_RUNTIME_DIR:-/tmp}/hyprbar_cpu_stat"
prev_total=0
prev_idle=0
if [ -r "$state_file" ]; then
    read -r prev_total prev_idle < "$state_file"
    prev_total=${prev_total:-0}
    prev_idle=${prev_idle:-0}
fi

read -r _ user nice sys idle iowait irq softirq steal _ < /proc/stat
idle_total=$((idle + iowait))
total=$((user + nice + sys + idle_total + irq + softirq + steal))
printf '%d %d\n' "$total" "$idle_total" > "$state_file"

dt=$((total - prev_total))
di=$((idle_total - prev_idle))
if [ "$prev_total" -gt 0 ] && [ "$dt" -gt 0 ]; then
    cpu_tenths=$(( ((dt - di) * 1000 + dt / 2) / dt ))
elif [ "$total" -gt 0 ]; then
    cpu_tenths=$(( ((total - idle_total) * 1000 + total / 2) / total ))
else
    cpu_tenths=0
fi

# Read MemTotal and MemAvailable from /proc/meminfo (matches `free` used/total)
total_mem=0
avail_mem=0
while read -r key val _; do
    case "$key" in
        MemTotal:)     total_mem=$val ;;
        MemAvailable:) avail_mem=$val ;;
    esac
    [ "$total_mem" -gt 0 ] && [ "$avail_mem" -gt 0 ] && break
done < /proc/meminfo

if [ "$total_mem" -gt 0 ]; then
    mem_tenths=$(( ((total_mem - avail_mem) * 1000 + total_mem / 2) / total_mem ))
else
    mem_tenths=0
fi

temp_tenths=$(( (temp_raw + 50) / 100 ))

# Map tenths values to states (exact match to <30/<50/<70/<90 etc.)
if   [ "$cpu_tenths" -lt 300 ]; then cpu_state="cpu-idle"
elif [ "$cpu_tenths" -lt 500 ]; then cpu_state="cpu-low"
elif [ "$cpu_tenths" -lt 700 ]; then cpu_state="cpu-moderate"
elif [ "$cpu_tenths" -lt 900 ]; then cpu_state="cpu-high"
else                                 cpu_state="cpu-critical"
fi

if   [ "$mem_tenths" -lt 400 ]; then memory_state="mem-normal"
elif [ "$mem_tenths" -lt 600 ]; then memory_state="mem-moderate"
elif [ "$mem_tenths" -lt 800 ]; then memory_state="mem-high"
else                                 memory_state="mem-critical"
fi

if   [ "$temp_tenths" -lt 400 ]; then temp_state="temp-cool"
elif [ "$temp_tenths" -lt 500 ]; then temp_state="temp-normal"
elif [ "$temp_tenths" -lt 600 ]; then temp_state="temp-warm"
elif [ "$temp_tenths" -lt 700 ]; then temp_state="temp-hot"
else                                  temp_state="temp-crit"
fi

cpu_usage="$((cpu_tenths / 10)).$((cpu_tenths % 10))"
memory_usage="$((mem_tenths / 10)).$((mem_tenths % 10))"
temp_lvl="$((temp_tenths / 10)).$((temp_tenths % 10))"

# Output valid JSON (dont question the arrangement, it MCSS, m for manual, trust me on this it look good in terminal ;)
printf '{ "cpu_usage"   :"%s",    "cpu_state"   :"%s",\n        "memory_usage":"%s",   "memory_state":"%s",\n        "temp_lvl"    :"%s",   "temp_state"  :"%s"}\n' \
    "$cpu_usage" "$cpu_state" "$memory_usage" "$memory_state" "$temp_lvl" "$temp_state"
