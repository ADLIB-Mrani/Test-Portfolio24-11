PSQL ?= psql
.PHONY: installer verifier
installer:
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/01_structure.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/02_vues.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/03_supabase.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/04_demarrage.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/06_application_v2.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f database/07_projet_v2.sql
verifier:
	$(PSQL) -X -v ON_ERROR_STOP=1 -f tests/database/contrats.sql
	$(PSQL) -X -v ON_ERROR_STOP=1 -f tests/database/v2_contrats.sql
