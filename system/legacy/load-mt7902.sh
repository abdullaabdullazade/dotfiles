#!/bin/bash
# Köhnə yüklənməyə çalışan modulları təmizlə
rmmod btusb 2>/dev/null
rmmod btmtk 2>/dev/null

# Sənin işləyən fayllarını yüklə
insmod /opt/mt7902_drivers/btmtk.ko
insmod /opt/mt7902_drivers/btusb.ko

# Bluetooth-u canlandır
systemctl restart bluetooth
