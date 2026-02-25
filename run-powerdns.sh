#!/bin/ash

/usr/sbin/pdns_server \
    --disable-syslog \
    --load-modules=gmysql \
    --launch=gmysql \
    --gmysql-host=$MYSQL_HOST \
    --gmysql-port=$MYSQL_PORT \
    --gmysql-dbname=$MYSQL_DBNAME \
    --gmysql-user=$MYSQL_USER \
    --gmysql-password=$MYSQL_PASSWORD \
    --gmysql-group=${MYSQL_GROUP} \
    --gmysql-innodb-read-committed=no
