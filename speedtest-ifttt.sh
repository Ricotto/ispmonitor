#!/usr/bin/env bash
# speedtest-ifttt.sh
###########################################################################
# Originally written by: Henrik Bengtsson, 2014
# https://github.com/HenrikBengtsson/speedtest-cli-extras
# Modified to use IFTTT by: Alasdair Allan, 2015
# License: GPL (>= 2.1) [http://www.gnu.org/licenses/gpl.html]
###########################################################################

# Character for separating values
# (commas are not safe, because some servers return speeds with commas)
sep=";"


# Temporary file holding speedtest-cli output
user=$USER
if test -z $user; then
  user=$USERNAME
fi
log=/tmp/$user/speedtest-csv.log

 1>&2 echo "Log path: $log"

# Local functions

function str_extract() {
 pattern=$1

 # Extract
 res=`grep "$pattern" $log | sed "s/$pattern//g"`
 # Drop trailing ...
 res=`echo $res | sed 's/[.][.][.]//g'`
 # Trim
 res=`echo $res | sed 's/^ *//g' | sed 's/ *$//g'`
# Remove carrage return -rnepil
 res=`echo $res | sed 's/\r//'`
 echo $res

# Debug display function pattern and output - rnepil
# 1>&2 echo "pattern: $pattern > res: $res"
}

# Display header?
if test "$1" = "--header"; then
  start="start"
  stop="stop"
  from="from"
  from_ip="from_ip"
  server="server"
  server_dist="server_dist"
  server_ping="server_ping"
  download="download"
  upload="upload"
  share_url="share_url"
else
  mkdir -p `dirname $log`
  start=`date +"%Y-%m-%d %H:%M:%S"`

  if test -n "$SPEEDTEST_CSV_SKIP" && test -f "$log"; then
    # Reuse existing results (useful for debugging)
    # export SPEEDTEST_CSV_SKIP='true' / unset SPEEDTEST_CSV_SKIP
    1>&2 echo "** Reusing existing results: $log"
  else
    # Query Speedtest
    # speedtest v1.2.0 aarch64 - rnepil
    1>&2 echo "Writing to log: $log"
   /usr/local/bin/speedtest > $log
  fi

  stop=`date +"%Y-%m-%d %H:%M:%S"`

  # Parse
# from=`str_extract "Testing from "`
  from=`str_extract "ISP: "`
  from_ip=`echo $from | sed 's/.*(//g' | sed 's/).*//g'`
  from=`echo $from | sed 's/ (.*//g'`

# server=`str_extract "Hosted by "`
  server=`str_extract "Server: "`
  server_ping=`echo $server | sed 's/.*: //g'`
  server=`echo $server | sed 's/: .*//g'`
  server_dist=`echo $server | sed 's/.*\\[//g' | sed 's/\\].*//g'`
  server=`echo $server | sed 's/ \\[.*//g'`

  download=`str_extract "Download: "`
  upload=`str_extract "Upload: "`
# Replace server_ping with loss (Packet Loss) - rnepil
  loss=`str_extract "Packet Loss: "`
# share_url=`str_extract "Share results: "`
  share_url=`str_extract "Result URL: "`
fi

# Uncomment for debugging - rnepil
# 1>&2 echo "----------------- Variable output ------------------------"
# 1>&2 echo "pattern= $pattern"
# 1>&2 echo "from_ip= $from_ip"
 1>&2 echo "from= $from"
 1>&2 echo "server= $server"
# 1>&2 echo "server_ping= $server_ping"
# 1>&2 echo "server_dist= $server_dist"
 1>&2 echo "download= $download"
 1>&2 echo "upload= $upload"
 1>&2 echo "loss= $loss"
# 1>&2 echo "share_url= $share_url"


# Standardize units?
if test "$1" = "--standardize"; then
  download=`echo $download | sed 's/Mbits/Mbit/'`
  upload=`echo $upload | sed 's/Mbits/Mbit/'`
fi

# Send to IFTTT
secret_key="mGIGiuklg-nuT9Q1NJK3wxe1HGToBVwIpvYD01aTn0k"
value1=`echo $server_ping | cut -d" " -f1`
value1=`echo $loss | cut -d" " -f1`
value2=`echo $download | cut -d" " -f1`
value3=`echo $upload | cut -d" " -f1`
json="{\"value1\":\"${value1}\",\"value2\":\"${value2}\",\"value3\":\"${value3}\"}"
# Debug - rnepil
# 1>&2 echo " json: $json"
curl -X POST -H "Content-Type: application/json" -d "${json}" https://maker.ifttt.com/trigger/speedtest/with/key/${secret_key}
