FROM neo4j:5.18-community

ENV NEO4J_AUTH=neo4j/password123
ENV NEO4J_PLUGINS=["apoc"]
ENV NEO4J_dbms_security_procedures_unrestricted=apoc.*
ENV NEO4J_dbms_security_procedures_allowlist=apoc.*
ENV NEO4J_server_memory_heap_initial__size=512m
ENV NEO4J_server_memory_heap_max__size=1G

COPY seed.cypher /var/lib/neo4j/seed.cypher
COPY docker-entrypoint-seed.sh /startup/docker-entrypoint-seed.sh
RUN chmod +x /startup/docker-entrypoint-seed.sh

EXPOSE 7474 7687

ENTRYPOINT ["/startup/docker-entrypoint-seed.sh"]
