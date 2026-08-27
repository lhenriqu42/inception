include ./srcs/.env
export $(grep -v '^#' ./srcs/.env | cut -d= -f1)
# ===========================================================================
# ================================ CONTROL ==================================
# ===========================================================================

UP = \033[A
CUT = \033[K
RESET = \033[0m
RED = \033[31;1m
GREEN = \033[32;1m
YELLOW = \033[33;3m
CYAN = \033[36;1;3;208m
WHITE = \033[37;1;4m

# ==========================================================================
# ================================ MAIN ====================================
# ==========================================================================

LOGIN := lhenriqu

DOCKER_COMPOSE_FILE := srcs/docker-compose.yml

VOLUME_MARIADB := /home/$(LOGIN)/data/mariadb
VOLUME_WORDPRESS := /home/$(LOGIN)/data/wordpress
VOLUME_REDIS := /home/$(LOGIN)/data/redis
VOLUME_PORTAINER := /home/$(LOGIN)/data/portainer


all: up

volumes:
	@printf "$(YELLOW) [Makefile]$(CYAN) Creating volumes...$(RESET)\n"
	@sudo mkdir -p $(VOLUME_MARIADB)
	@sudo mkdir -p $(VOLUME_WORDPRESS)
	@sudo mkdir -p $(VOLUME_REDIS)
	@sudo mkdir -p $(VOLUME_PORTAINER)
	@printf "$(YELLOW) [Makefile]$(GREEN) Volumes created successfully!$(RESET)\n"

build: volumes
	@printf "$(YELLOW) [Makefile]$(CYAN) Building containers...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) build

up: volumes
	@printf "$(YELLOW) [Makefile]$(CYAN) Starting containers...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) up

down:
	@printf "$(YELLOW) [Makefile]$(CYAN) Stopping containers...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) down

clean:
	@printf "$(YELLOW) [Makefile]$(CYAN) Cleaning containers...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) down --volumes --remove-orphans

fclean:
	@printf "$(YELLOW) [Makefile]$(CYAN) Cleaning containers and volumes...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) down --volumes --remove-orphans --rmi all
	@printf "$(YELLOW) [Makefile]$(CYAN) Removing volumes...$(RESET)\n"
	@sudo rm -rf $(VOLUME_MARIADB)
	@sudo rm -rf $(VOLUME_WORDPRESS)
	@sudo rm -rf $(VOLUME_REDIS)
	@sudo rm -rf $(VOLUME_PORTAINER)

re: fclean up
	@printf "$(YELLOW) [Makefile]$(CYAN) Rebuilding and starting containers...$(RESET)\n"

logs:
	@printf "$(YELLOW) [Makefile]$(CYAN) Showing logs...$(RESET)\n"
	@docker compose -f $(DOCKER_COMPOSE_FILE) logs -f

.PHONY: all volumes build up down clean fclean re logs
