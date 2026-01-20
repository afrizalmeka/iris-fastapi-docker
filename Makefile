DOCKER_COMPOSE ?= docker compose

.PHONY: build run up stop logs ps

build:
	$(DOCKER_COMPOSE) build

run: up

up:
	$(DOCKER_COMPOSE) up --build

stop:
	$(DOCKER_COMPOSE) down

logs:
	$(DOCKER_COMPOSE) logs -f

ps:
	$(DOCKER_COMPOSE) ps
