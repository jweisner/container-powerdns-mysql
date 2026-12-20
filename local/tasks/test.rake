# frozen_string_literal: true

# Overrides crucible's test task: run the image against a throwaway MariaDB
# and check that PowerDNS answers from the database.

# The MariaDB client library requires verified TLS by default. MariaDB 11.4 and
# later set that up without certificates; 10.11 would need a trusted one.
TEST_DB_IMAGE = 'docker.io/library/mariadb:11.4'

def retry_until(what, timeout: 40)
  printf "Waiting for #{what}"
  timeout.times do
    if yield
      puts
      return
    end
    printf '.'
    sleep 1
  end
  puts
  abort "Timed out waiting for #{what}.".red
end

desc 'Test container images'
task :test do
  check_podman!

  puts '*** Testing images ***'.green
  $images.each do |image|
    next unless image.test_image?

    puts "Image: #{image.build_name_tag}".pink
    image_id = image.image_id
    abort "Image #{image.build_name_tag} has not been built.".red if image_id.nil?

    name = "pdns-test-#{Process.pid}"
    password = 'test-only'
    begin
      sh "podman network create #{name}", verbose: false
      sh "printf %s #{password} | podman secret create #{name} -", verbose: false

      db_opts = "--network #{name} --network-alias mysql -e MARIADB_ROOT_PASSWORD=#{password} " \
                "-e MARIADB_DATABASE=pdns -e MARIADB_USER=pdns -e MARIADB_PASSWORD=#{password}"
      with_container(TEST_DB_IMAGE, db_opts) do |db|
        client = "podman exec -i #{db} mariadb -h 127.0.0.1 -updns -p#{password} pdns"
        retry_until('MariaDB') { system("#{client} -e 'select 1' >/dev/null 2>&1") }
        sh "cat test/schema.mysql.sql test/records.sql | #{client}", verbose: false

        pdns_opts = "--network #{name} --cap-add NET_BIND_SERVICE " \
                    "--secret #{name},target=powerdns-mysql-password"
        with_container(image_id, pdns_opts) do |pdns|
          wait_for_running(pdns)
          abort 'Image has no health check.'.red if wait_for_healthy(pdns).nil?

          answer = `podman exec #{pdns} nslookup -type=a www.example.test 127.0.0.1 2>&1`
          unless answer.include?('192.0.2.10')
            puts answer, `podman logs #{pdns} 2>&1`
            abort 'PowerDNS did not answer from the database.'.red
          end
          puts 'www.example.test answered from MariaDB.'.green
        end
      end
    ensure
      system("podman secret rm #{name} >/dev/null 2>&1")
      system("podman network rm -f #{name} >/dev/null 2>&1")
    end

    puts "Testing image #{image.build_tag} successful.".green
  end
end
