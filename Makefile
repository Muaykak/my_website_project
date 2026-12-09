
########################################################################
########################################################################
########################################################################



# all the project required directories
SRC_DIR = ./src
TEMP_DIR = ./temp

BACKUP_DIR = ./backup
DATABASE_BACKUP_DIR = ${BACKUP_DIR}/postgresql
DATABASE_BACKUP_FILEPATH = ${DATABASE_BACKUP_DIR}/backup.dump
STORAGE_BACKUP_DIR = ${BACKUP_DIR}/storage
STORAGE_VOLUME_NAME = src_shared_storage
STORAGE_VOLUME_KEY = shared_storage
REDIS_BACKUP_DIR = ${BACKUP_DIR}/redis

# docker containers
CONTAINERS_DIR = ${SRC_DIR}/containers

FRONTEND_DIR = ${CONTAINERS_DIR}/frontend
FRONTEND_DATA_DIR = ${FRONTEND_DIR}/data
FRONTEND_SAVES_DIR = ${FRONTEND_DIR}/saves

BACKEND_DIR = ${CONTAINERS_DIR}/backend
BACKEND_DATA_DIR = ${BACKEND_DIR}/data
BACKEND_SAVES_DIR = ${BACKEND_DIR}/saves

DATABASE_DIR = ${CONTAINERS_DIR}/database
DATABASE_DATA_DIR = ${DATABASE_DIR}/data

NGINX_DIR = ${CONTAINERS_DIR}/nginx
NGINX_SERVER_KEY = ${NGINX_DIR}/server.key
NGINX_SERVER_CRT = ${NGINX_DIR}/server.crt

ADMINER_DIR = ${CONTAINERS_DIR}/adminer

REDIS_DIR = ${CONTAINERS_DIR}/redis
REDIS_DATA_DIR = ${REDIS_DIR}/data

# the name of this project
PROJECT_NAME = suttawit-site
NAME = suttawit-site
ENV_FILE = ${SRC_DIR}/.env
SECRETS_DIR = ${SRC_DIR}/secrets
ENV_EXAMPLE_FILE = ${SRC_DIR}/.env.example

DOCKER_COMPOSE_YAML_FILE = ${SRC_DIR}/docker-compose.yml

TOOLS_DIR = ${SRC_DIR}/tools
CHECK_ENV_SECRETS_SCRIPT = ${TOOLS_DIR}/check_environment_and_secrets.sh
CHECK_PREREQUISITE_SCRIPT = ${TOOLS_DIR}/check_prerequisite.sh
CHECK_NGINX_SSL_SCRIPT = ${TOOLS_DIR}/check_nginx_ssl.sh
BACKUP_STORAGE_SCRIPT = ${TOOLS_DIR}/backup_storage.sh
RESTORE_STORAGE_SCRIPT = ${TOOLS_DIR}/restore_storage.sh

# stamp files - convention to let makefile know
#									by creating stamp file for each operation

#################
DIR_EXIST_STAMP_FILE = ${TEMP_DIR}/.makefile_dir_exist_stamp_file
DOCKER_COMPOSE_BUILD_STAMPFILE = ${TEMP_DIR}/.makefile_stamp_docker_compose_build
DOCKER_COMPOSE_START_STAMPFILE = ${TEMP_DIR}/.makefile_stamp_docker_compose_start
####################
CHECK_PREREQUISITE_STAMPFILE= ${TEMP_DIR}/.makefile_check_preq_stamp

CHECK_NGINX_SSL_KEY_CRT_STAMPFILE = ${TEMP_DIR}/.makefile_check_nginx_ssl_key_crt_stampfile

CHMOD_TOOLS_STAMPFILE= ${TEMP_DIR}/.makefile_chmod_script

CHECK_ENV_SECRETS_STAMPFILE=${TEMP_DIR}/.makefile_check_env_secrets_stamp



all: ${NAME}

${NAME}: ${DOCKER_COMPOSE_START_STAMPFILE}

${DOCKER_COMPOSE_START_STAMPFILE}: ${DOCKER_COMPOSE_BUILD_STAMPFILE} | ${TEMP_DIR}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" up -d && touch $@

${DOCKER_COMPOSE_BUILD_STAMPFILE}: ${DOCKER_COMPOSE_YAML_FILE} ${DIR_EXIST_STAMP_FILE} ${CHECK_ENV_SECRETS_STAMPFILE} ${CHECK_NGINX_SSL_KEY_CRT_STAMPFILE} | ${TEMP_DIR}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" build && touch $@

${TEMP_DIR}:
	mkdir -p $@

${FRONTEND_DATA_DIR}: | ${FRONTEND_DIR}
	mkdir -p $@

${FRONTEND_SAVES_DIR}: | ${FRONTEND_DIR}
	mkdir -p $@

${BACKEND_DATA_DIR}: | ${BACKEND_DIR}
	mkdir -p $@

${BACKEND_SAVES_DIR}: | ${BACKEND_DIR}
	mkdir -p $@

${REDIS_DATA_DIR}: | ${REDIS_DIR}
	mkdir -p $@

${SECRETS_DIR}:
	mkdir -p $@

${CHECK_ENV_SECRETS_STAMPFILE}: ${CHECK_ENV_SECRETS_SCRIPT} ${ENV_EXAMPLE_FILE} ${DOCKER_COMPOSE_YAML_FILE} | ${CHECK_PREREQUISITE_STAMPFILE} ${CHMOD_TOOLS_STAMPFILE} ${SECRETS_DIR}
	${CHECK_ENV_SECRETS_SCRIPT} ${SRC_DIR} ${ENV_EXAMPLE_FILE} ${SECRETS_DIR} && touch $@

${CHECK_PREREQUISITE_STAMPFILE}: ${CHECK_PREREQUISITE_SCRIPT} | ${CHMOD_TOOLS_STAMPFILE}
	${CHECK_PREREQUISITE_SCRIPT} && touch $@

${CHECK_NGINX_SSL_KEY_CRT_STAMPFILE}: ${CHECK_NGINX_SSL_SCRIPT} | ${CHMOD_TOOLS_STAMPFILE}
	${CHECK_NGINX_SSL_SCRIPT} ${NGINX_SERVER_KEY} ${NGINX_SERVER_CRT} && touch $@

${CHMOD_TOOLS_STAMPFILE}: | ${TEMP_DIR} ${TOOLS_DIR}
	chmod +x ${TOOLS_DIR}/* && touch $@

#####################################################

env: ${CHECK_ENV_SECRETS_STAMPFILE}

start: ${DOCKER_COMPOSE_START_STAMPFILE}

stop: ${DOCKER_COMPOSE_YAML_FILE}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" stop || true
	rm -f ${DOCKER_COMPOSE_START_STAMPFILE} || true


build: ${DOCKER_COMPOSE_YAML_FILE} ${DIR_EXIST_STAMP_FILE} ${CHECK_ENV_SECRETS_STAMPFILE} | ${TEMP_DIR}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" build --no-cache || true
	touch ${DOCKER_COMPOSE_BUILD_STAMPFILE}

down: stop
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" down  || true
	rm -f ${DOCKER_COMPOSE_BUILD_STAMPFILE} || true

purge: down 
	docker volume rm $$(docker volume ls -q) || true
	docker system prune --volumes --force
	rm -rf ${FRONTEND_DATA_DIR} ${BACKEND_DATA_DIR} ${DATABASE_DATA_DIR} ${REDIS_DATA_DIR}
	rm -rf ${DIR_EXIST_STAMP_FILE}
	rm -rf ${CHECK_ENV_SECRETS_STAMPFILE}
	rm -rf ${SECRETS_DIR}

re:
	$(MAKE) down
	$(MAKE) all

nuke: purge
	docker rmi $$(docker image ls -qa) || true
	docker volume rm $$(docker volume ls -q) || true
	docker system prune --volumes --force
	rm -rf ${ENV_FILE}
	rm -rf ${NGINX_SERVER_CRT} ${NGINX_SERVER_KEY}
	rm -rf ${TEMP_DIR}

save-frontend: | ${FRONTEND_SAVES_DIR} ${FRONTEND_DATA_DIR}/src # ${FRONTEND_DATA_DIR}/public
	rm -rf ${FRONTEND_SAVES_DIR}/* || true
	cp -r ${FRONTEND_DATA_DIR}/public ${FRONTEND_SAVES_DIR} || true
	cp -r ${FRONTEND_DATA_DIR}/src ${FRONTEND_SAVES_DIR} || true

save-backend: | ${BACKEND_SAVES_DIR} ${BACKEND_DATA_DIR}/src
	rm -rf ${BACKEND_SAVES_DIR}/* || true
	cp -r ${BACKEND_DATA_DIR}/src ${BACKEND_SAVES_DIR} || true
	cp -r ${BACKEND_DATA_DIR}/migrations ${BACKEND_SAVES_DIR} || true
	cp -r ${BACKEND_DATA_DIR}/Cargo.toml ${BACKEND_SAVES_DIR} || true
	cp -r ${BACKEND_DATA_DIR}/Cargo.lock ${BACKEND_SAVES_DIR} || true


save: save-frontend save-backend

go-database: ${DOCKER_COMPOSE_START_STAMPFILE}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" exec database /bin/sh

go-backend: ${DOCKER_COMPOSE_START_STAMPFILE}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" exec backend ./entrypoint.sh /bin/sh

go-frontend: ${DOCKER_COMPOSE_START_STAMPFILE}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" exec frontend ./entrypoint.sh /bin/sh

db-backup: ${DOCKER_COMPOSE_START_STAMPFILE} | ${DATABASE_BACKUP_DIR}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" exec -T database sh -c 'PGPASSWORD=$$(cat $$POSTGRES_PASSWORD_FILE) pg_dump -Fc -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"' > "${POSTGRESQL_BACKUP_FILEPATH}"

db-restore: ${DOCKER_COMPOSE_START_STAMPFILE} ${DATABASE_BACKUP_FILEPATH}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" stop database
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" exec -T database sh -c 'PGPASSWORD=$$(cat $$DATABASE_PASSWORD_FILE) pg_restore --clean --if-exists --no-owner -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"' < "${DATABASE_BACKUP_FILEPATH}"
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" start database

storage-backup: ${DOCKER_COMPOSE_START_STAMPFILE} | ${STORAGE_BACKUP_DIR} ${CHMOD_TOOLS_STAMPFILE}
	${BACKUP_STORAGE_SCRIPT} ${PROJECT_NAME} ${STORAGE_VOLUME_KEY} ${DOCKER_COMPOSE_YAML_FILE} ${STORAGE_BACKUP_DIR}

storage-restore: ${DOCKER_COMPOSE_START_STAMPFILE} | ${CHMOD_TOOLS_STAMPFILE}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" stop backend
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" stop redis
	${RESTORE_STORAGE_SCRIPT} ${PROJECT_NAME} ${STORAGE_VOLUME_KEY} ${DOCKER_COMPOSE_YAML_FILE} ${STORAGE_BACKUP_DIR}
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" start redis
	docker compose -f "${DOCKER_COMPOSE_YAML_FILE}" start backend

all-backup: db-backup storage-backup

all-restore: db-restore storage-restore

${BACKUP_DIR}:
	mkdir -p $@

${DATABASE_BACKUP_DIR}: | ${BACKUP_DIR}
	mkdir -p $@

${STORAGE_BACKUP_DIR}: | ${BACKUP_DIR}
	mkdir -p $@

${DIR_EXIST_STAMP_FILE}: | ${TEMP_DIR} ${BACKEND_DATA_DIR} ${FRONTEND_DATA_DIR} ${REDIS_DATA_DIR} ${DATABASE_BACKUP_DIR} ${STORAGE_BACKUP_DIR}
	touch $@


.PHONY: all start stop build down re purge nuke save-frontend save-backend save ${NAME} go-database go-backend go-frontend env db-backup db-restore storage-backup storage-restore all-backup all-restore











