#!/usr/bin/env bash
 
# 1. Display hostname
#hostname
# 2. Display operating system
#. /etc/os-release && echo $NAME
# 3. Display kernel version
#uname -r
# 4. Display uptime
#uptime -p
# 5. Display currenttime
#date
#
#
#
# Server Information
#
HOSTNAME=$(hostname)
OS_NAME=$(. /etc/os-release && echo "$NAME")
KERNEL=$(uname -r)
UPTIME=$(uptime -p)
CURRENT_DATE=$(date)

echo "============================"
echo "     SERVER INFORMATION     "
echo "============================"

echo "Hostname:    $HOSTNAME"
echo "OS:          $OS_NAME"
echo "Kernel:      $KERNEL"
echo "Uptime:      $UPTIME"
echo "Date:        $CURRENT_DATE"

echo "============================"
