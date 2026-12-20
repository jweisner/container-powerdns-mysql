INSERT INTO domains (id, name, type) VALUES (1, 'example.test', 'NATIVE');
INSERT INTO records (domain_id, name, type, content, ttl) VALUES
  (1, 'example.test', 'SOA', 'ns.example.test. admin.example.test. 1 1200 180 1209600 600', 600),
  (1, 'example.test', 'NS', 'ns.example.test', 600),
  (1, 'www.example.test', 'A', '192.0.2.10', 600);
