# container-powerdns-mysql

PowerDNS Authoritative Server with the MariaDB/MySQL backend, on Alpine.
Published as `docker.io/jwei/powerdns-mariadb`.

Built with [crucible](https://github.com/itsbcit/crucible) (Ruby, rake, Podman).

## Build

```bash
rake install    # first time only: downloads lib/
rake            # template, build, test, tag
rake scan       # optional, needs trivy
rake push       # needs: podman login docker.io
```

Every `rake` run installs the current Alpine packages. The base image is only
pulled when it is missing, so refresh it first with
`podman pull docker.io/library/alpine:<version>`. `rake clean` also runs
`podman system prune`, which affects other images and containers.

- Edit `Containerfile.erb` and `metadata.yaml`; `Containerfile` is generated.
- `local/tasks/test.rake` runs the image against a throwaway MariaDB and checks
  a DNS answer. `local/image_format.rb` keeps the `HEALTHCHECK`.

## Configuration

| Variable | Default |
|---|---|
| `MYSQL_HOST` | `mysql` |
| `MYSQL_PORT` | `3306` |
| `MYSQL_DBNAME` | `pdns` |
| `MYSQL_USER` | `pdns` |
| `MYSQL_GROUP` | `pdns` |
| `MYSQL_PASSFILE` | `/run/secrets/powerdns-mysql-password` |

The MariaDB client library requires TLS with a certificate it can verify
(valid, trusted, matching `MYSQL_HOST`); PowerDNS exits if it cannot connect.
MariaDB 11.4 and later handle this without certificates.

The container needs `NET_BIND_SERVICE` to listen on port 53. See
`powerdns.service` for an example unit.
