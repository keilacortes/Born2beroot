#!/bin/bash

arch=$(uname -a)
physical_cpu=$(grep "physical id" /proc/cpuinfo | wc -l)
virtual_cpu=$(grep processor /proc/cpuinfo | wc -l)
ram_total=$(free --mega | awk '$1 == "Mem:" {print $3}')
ram_use=$(free --mega | awk '$1 == "Mem:" {print $2}')
ram_percent=$(free --mega | awk '$1 == "Mem:" {printf("(%.2f%%)\n", $3/$2*100)}')
disk_total=$(df -m | grep "/dev/" | grep -v "/boot" | awk '{disk_t += $2} END {printf ("%.1fGb\n"), disk_t/1024}')
disk_use=$(df -m | grep "/dev/" | grep -v "/boot" | awk '{disk_u += $3} END {print disk_u}')
disk_percent=$(df -m | grep "/dev/" | grep -v "/boot" | awk '{disk_u += $3} {disk_t+= $2} END {printf("%d"), disk_u/disk_t*100}')
cpul=$(vmstat 1 2 | tail -1 | awk '{printf $15}')
cpu_op=$(expr 100 - $cpul)
cpu_fin=$(printf "%.1f" $cpu_op)
last_boot=$(who -b | awk '$1 == "system" {print $3 " " $4}')
lvm_use=$(if [ $(lsblk | grep "lvm" | wc -l) -gt 0 ]; then echo yes; else echo no; fi)
tcp_c=$(ss -ta | grep ESTAB | wc -l)
u_log=$(users | wc -w)
ip=$(hostname -I)
mac=$(ip link | grep "link/ether" | awk '{print $2}')
cmd=$(journalctl _COMM=sudo | grep COMMAND | wc -l)

msg="
	#Architecture: $arch
	#CPU physical: $physical_cpu
	#vCPU: $virtual_cpu
	#Memory Usage: $ram_use/${ram_total} ($ram_percent%)
	#Disk Usage: $disk_use/${disk_total} ($disk_percent%)
	#CPU load: $cpu_fin%
	#Last boot: $last_boot
	#LVM use: $lvm_use
	#Connections TCP: $tcp_c
	#User log: $u_log
	# Network: IP $ip ($mac)
	#Sudo: $cmd cmd"

if [ ! -f /tmp/startup-message-displayed ]; then

                echo "$msg" | sudo tee /etc/issue > /dev/null
                touch /tmp/startup-message-displayed
fi

ls /dev/pts/* /dev/tty[1-6] | while read -r TTY; do
        if [ -w "$TTY" ]; then
                printf "%s\n" "$msg" > "$TTY"
        fi
done
