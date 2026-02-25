FROM docker.io/library/alpine:3.23

# Add Tini
RUN apk add --no-cache tini pdns-backend-mariadb

# Add docker-entrypoint script base
ADD https://github.com/itsbcit/docker-entrypoint/releases/download/v1.6/docker-entrypoint.tar.gz /docker-entrypoint.tar.gz
RUN tar zxvf docker-entrypoint.tar.gz && rm -f docker-entrypoint.tar.gz \
 && chmod -R 555 /docker-entrypoint.* \
 && chmod 664 /etc/passwd \
              /etc/group \
              /etc/shadow \
 && chown 0:0 /etc/shadow \
 && chmod 775 /etc \
 && rm -f /docker-entrypoint.d/10-timezone.sh

ADD 20-powerdns-mysql-password.sh /docker-entrypoint.d/20-powerdns-mysql-password.sh
ADD run-powerdns.sh /run-powerdns.sh
RUN chmod +x /run-powerdns.sh

RUN mkdir -p /var/run/pdns && chown pdns:pdns /var/run/pdns

RUN mkdir -p /etc/pdns/conf.d 
ADD pdns.conf /etc/pdns/pdns.conf
ADD pdns-mysql.conf /etc/pdns/conf.d/pdns-mysql.conf

USER pdns
EXPOSE 53/udp
EXPOSE 53/tcp
EXPOSE 8081/tcp

ENV MYSQL_HOST=mysql
ENV MYSQL_PORT=3306
ENV MYSQL_DBNAME=pdns
ENV MYSQL_USER=pdns
ENV MYSQL_GROUP=pdns
ENV MYSQL_PASSFILE=/run/secrets/powerdns-mysql-password

HEALTHCHECK --interval=10s --timeout=10s --retries=3 --start-period=2s CMD ["pdns_control", "rping"]
ENTRYPOINT ["/sbin/tini", "--", "/docker-entrypoint.sh"]
CMD ["/run-powerdns.sh"]
