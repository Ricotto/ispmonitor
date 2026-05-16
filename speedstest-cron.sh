#!/bin/bash
# speedstest-cron.sh
date >> /home/mumbo/speedtest.log
/home/pi/ispmonitor/speedtest-ifttt.sh >> /home/mumbo/speedtest.log
echo "" >> /home/pi/ipsmonitor/speedtest.log
