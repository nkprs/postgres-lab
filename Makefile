PSQL = docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U student -d practice
.PHONY: help up down status logs psql reset seed-small seed-medium seed-large verify stats analyze check
help:
	@echo "up down status logs psql reset seed-small seed-medium seed-large verify stats analyze check TASK=SQL-01-001"
up:
	docker compose up -d --wait
down:
	docker compose down
status:
	docker compose ps
logs:
	docker compose logs --tail=80
psql:
	docker compose exec db psql -U student -d practice
reset seed-small seed-medium seed-large:
	$(PSQL) -v n=$(if $(filter seed-large,$@),100000,$(if $(filter seed-medium,$@),10000,100)) -f /practice/seed/store.sql
verify:
	$(PSQL) -f /practice/checks/verify.sql
stats:
	$(PSQL) -c 'SELECT calls,total_exec_time,left(query,100) FROM pg_stat_statements ORDER BY total_exec_time DESC LIMIT 10'
analyze:
	$(PSQL) -c 'ANALYZE'
export TASK
check:
	python3 checks/check.py
