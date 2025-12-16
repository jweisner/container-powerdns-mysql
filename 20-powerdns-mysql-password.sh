[ -z $MYSQL_PASSFILE ] && return
[ -r /run/secrets/powerdns-mysql-password ] && MYSQL_PASSWORD=`cat $MYSQL_PASSFILE`

export MYSQL_PASSWORD
