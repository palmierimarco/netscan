#!/bin/bash
#############################################################################
#
# Usage: ./netscan.sh <x.x.x.x/nn> [dns ip to use]
#
#############################################################################

#

SEPARATORE='/'
if [ "$2" == "" ] ; then
#  DNS='8.8.8.8';
 DNS='192.168.178.1';
else
 DNS=$2
fi

echo "DNS = $DNS"

if `echo $1 | grep "${SEPARATORE}" 1>/dev/null 2>1`
  then ISRETE="True"
  else ISRETE="False"
fi

echo -e "\n scan $1 target "
if [ "$ISRETE" = "True" ] ;
  then HOSTS=$( fping -Ag -r 1 $1  | sort -t"." -nk2,2 -nk3,3 -nk4,4 | sed "s/ /_/g" )
  else HOSTS=$( fping -A -r 1 $1 | sed "s/ /_/g" )
fi
echo -e "\n scan end "

echo -e "\n#-#-#-#-# report $1 reachable #-#-#-#-#-#-#-#-#-#-#-#-#-#-# #-#-#-#-#"


for HOST in $HOSTS
do
 let COUNTER=COUNTER+1
 IP=$( echo $HOST | cut -d"_" -f 1)
 ISALIVE=$( echo $HOST | cut -d"_" -f 3 )

 #read pausa
 NAMELOOKUP=$( dig  +noedns +short \@$DNS -x $IP +retry=1 +tries=1  +time=1 | tr "\n" " ");
 if [ ${#NAMELOOKUP} -lt 2 ] ; then
    NAMESNMP=""
        if [ $ISALIVE ]; then
         # echo isalive
     if [ "$ISALIVE" = "alive" ] ; then
                  TTTT=""
                  #NAMESNMP=$( snmptest $IP 2>1 );
                  # echo " nome snmp $NAMESNMP"
                else
       NAMELOOKUP=" $IP nome non rilevato nel dns $DNS"
     fi
        fi
    if [ ${#NAMESNMP} -gt 2 ] ; then
       NAMELOOKUP="$NAMESNMP SNMP"
          else
       NAMELOOKUP=" $IP nome non rilevato nel dns $DNS"
    fi


 fi
 echo -e "$IP $ISALIVE --> $NAMELOOKUP ";

done
# | sort -n -t"." -k 3,4 sorta per ip
