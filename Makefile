.PHONY: help start stop restart status pull list logs cleanup clean build rebuild

# Cores
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

help:
	@echo "$(BLUE)╔═══════════════════════════════════════════════════╗$(NC)"
	@echo "$(BLUE)║     OLLAMA - Docker Compose Makefile              ║$(NC)"
	@echo "$(BLUE)╚═══════════════════════════════════════════════════╝$(NC)"
	@echo ""
	@echo "$(GREEN)Comandos Disponíveis:$(NC)"
	@echo ""
	@echo "  $(YELLOW)make start$(NC)          - Iniciar serviço OLLAMA"
	@echo "  $(YELLOW)make stop$(NC)           - Parar serviço OLLAMA"
	@echo "  $(YELLOW)make restart$(NC)        - Reiniciar serviço"
	@echo "  $(YELLOW)make status$(NC)         - Ver status do serviço"
	@echo "  $(YELLOW)make logs$(NC)           - Ver logs em tempo real"
	@echo "  $(YELLOW)make pull$(NC)           - Baixar modelo (use: make pull model=neural-chat)"
	@echo "  $(YELLOW)make list$(NC)           - Listar modelos disponíveis"
	@echo "  $(YELLOW)make stats$(NC)          - Ver recursos em tempo real"
	@echo "  $(YELLOW)make test$(NC)           - Testar conectividade com API"
	@echo "  $(YELLOW)make build$(NC)          - Build custom (use docker-compose)"
	@echo "  $(YELLOW)make rebuild$(NC)        - Rebuild completo"
	@echo "  $(YELLOW)make cleanup$(NC)        - Remover containers, networks"
	@echo "  $(YELLOW)make clean$(NC)          - Limpeza profunda (remove volumes)"
	@echo "  $(YELLOW)make help$(NC)           - Exibir esta ajuda"
	@echo ""

start:
	@echo "$(BLUE)[INICIANDO]$(NC) Serviço OLLAMA..."
	@cd docker && docker-compose up -d
	@echo "$(GREEN)[SUCESSO]$(NC) OLLAMA iniciado!"
	@echo "$(BLUE)API disponível em:$(NC) http://localhost:11434"
	@sleep 2
	@$(MAKE) status

stop:
	@echo "$(BLUE)[PARANDO]$(NC) Serviço OLLAMA..."
	@cd docker && docker-compose down
	@echo "$(GREEN)[SUCESSO]$(NC) OLLAMA parado!"

restart:
	@echo "$(BLUE)[REINICIANDO]$(NC) Serviço OLLAMA..."
	@$(MAKE) stop
	@sleep 2
	@$(MAKE) start

status:
	@echo "$(BLUE)[STATUS]$(NC)"
	@echo ""
	@cd docker && docker-compose ps
	@echo ""
	@if cd docker && docker-compose ps | grep -q "ollama.*Up"; then \
		echo "$(GREEN)✓ Serviço OLLAMA está RODANDO$(NC)"; \
		if command -v curl &> /dev/null; then \
			if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then \
				echo "$(GREEN)✓ API respondendo normalmente$(NC)"; \
			else \
				echo "$(RED)✗ API não respondendo$(NC)"; \
			fi; \
		fi; \
	else \
		echo "$(RED)✗ Serviço OLLAMA está PARADO$(NC)"; \
	fi
	@echo ""

logs:
	@echo "$(BLUE)[LOGS]$(NC) Exibindo logs do OLLAMA (use Ctrl+C para sair)..."
	@cd docker && docker-compose logs -f ollama

logs-all:
	@echo "$(BLUE)[LOGS]$(NC) Exibindo todos os logs..."
	@cd docker && docker-compose logs -f

stats:
	@echo "$(BLUE)[STATS]$(NC) Recursos em tempo real (use Ctrl+C para sair)..."
	@docker stats ollama-dev-server

test:
	@echo "$(BLUE)[TESTANDO]$(NC) Conectividade com OLLAMA..."
	@if command -v curl &> /dev/null; then \
		if curl -s http://localhost:11434/api/tags > /dev/null; then \
			echo "$(GREEN)✓ OLLAMA respondendo!$(NC)"; \
			curl -s http://localhost:11434/api/tags | jq '.models[] | .name' 2>/dev/null || curl -s http://localhost:11434/api/tags; \
		else \
			echo "$(RED)✗ OLLAMA não está respondendo$(NC)"; \
			exit 1; \
		fi; \
	else \
		echo "$(YELLOW)! curl não está instalado$(NC)"; \
	fi

pull:
ifndef model
	@echo "$(YELLOW)[WARNING]$(NC) Modelo não especificado!"
	@echo "Uso: make pull model=neural-chat"
	@echo ""
	@echo "Modelos disponíveis:"
	@echo "  - neural-chat (recomendado para desenvolvimento)"
	@echo "  - mistral"
	@echo "  - llama2"
	@echo "  - dolphin-mixtral"
	@echo "  - orca2"
else
	@echo "$(BLUE)[DOWNLOAD]$(NC) Baixando modelo: $(model)..."
	@docker exec -it ollama-dev-server ollama pull $(model)
	@echo "$(GREEN)[SUCESSO]$(NC) Modelo '$(model)' baixado!"
endif

list:
	@echo "$(BLUE)[MODELOS]$(NC) Modelos instalados:"
	@docker exec -it ollama-dev-server ollama list || echo "$(RED)Nenhum modelo instalado$(NC)"

build:
	@echo "$(BLUE)[BUILD]$(NC) Construindo imagem..."
	@cd docker && docker-compose build --no-cache

rebuild: clean build
	@echo "$(GREEN)[SUCESSO]$(NC) Rebuild concluído!"

cleanup:
	@echo "$(YELLOW)[LIMPEZA]$(NC) Removendo containers e networks..."
	@cd docker && docker-compose down
	@echo "$(GREEN)[SUCESSO]$(NC) Limpeza concluída!"

clean:
	@echo "$(RED)[LIMPEZA PROFUNDA]$(NC) Removendo containers, networks e volumes..."
	@echo "$(YELLOW)[WARNING]$(NC) Isso removerá TODOS os modelos baixados!"
	@read -p "Tem certeza? (s/n): " -n 1 -r; \
	echo ""; \
	if [[ $$REPLY =~ ^[Ss]$$ ]]; then \
		cd docker && docker-compose down -v; \
		echo "$(GREEN)[SUCESSO]$(NC) Limpeza profunda concluída!"; \
	else \
		echo "$(BLUE)[CANCELADO]$(NC) Operação cancelada"; \
	fi

shell:
	@echo "$(BLUE)[SHELL]$(NC) Abrindo shell no container OLLAMA..."
	@docker exec -it ollama-dev-server /bin/bash

pause:
	@echo "$(BLUE)[PAUSANDO]$(NC) Serviço OLLAMA..."
	@cd docker && docker-compose pause
	@echo "$(GREEN)[SUCESSO]$(NC) OLLAMA pausado!"

unpause:
	@echo "$(BLUE)[RESUMINDO]$(NC) Serviço OLLAMA..."
	@cd docker && docker-compose unpause
	@echo "$(GREEN)[SUCESSO]$(NC) OLLAMA resumido!"

exec:
	@echo "$(BLUE)[EXEC]$(NC) Digite o comando para executar no container:"
	@read -p "> " cmd; \
	docker exec -it ollama-dev-server $$cmd

.DEFAULT_GOAL := help
