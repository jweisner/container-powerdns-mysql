FROM docker.io/library/alpine:3.24

LABEL maintainer="github.com/jweisner"
LABEL build_id="1797783309"

RUN apk upgrade --no-cache \
 && apk add --no-cache pdns-backend-mariadb

# Add Tini
ADD https://github.com/krallin/tini/releases/download/v0.19.0/tini-static-amd64 /tini
RUN chmod +x /tini \
 && ln -s /tini /sbin/tini 

# Add container-entrypoint script base
ADD https://github.com/itsbcit/container-entrypoint/releases/download/v1.0.0/container-entrypoint.tar.gz /tmp/container-entrypoint.tar.gz
RUN tar zxv -f /tmp/container-entrypoint.tar.gz \
 && rm /tmp/container-entrypoint.tar.gz \
 && chmod 0555 /container-entrypoint.sh

ADD 20-powerdns-mysql-password.sh /container-entrypoint.d/20-powerdns-mysql-password.sh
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
ENTRYPOINT ["/tini", "--", "/container-entrypoint.sh"]
CMD ["/run-powerdns.sh"]
