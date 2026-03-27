#!/bin/bash

# ============================================================================
# Script de Gerenciamento OLLAMA com Docker Compose
# Desenvolvido para otimizar ambiente de desenvolvimento com OLLAMA + Claude
# ============================================================================

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Diretório do script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKER_DIR="${SCRIPT_DIR}/docker"

# ============================================================================
# Funções Auxiliares
# ============================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# ============================================================================
# Função: Iniciar Serviço
# ============================================================================
start_service() {
    log_info "Iniciando serviço OLLAMA..."
    cd "$DOCKER_DIR"
    
    docker-compose up -d
    
    log_info "Aguardando inicialização do serviço..."
    sleep 5
    
    # Verificar se o serviço está rodando
    if docker-compose ps | grep -q "ollama.*Up"; then
        log_success "Serviço OLLAMA iniciado com sucesso!"
        log_info "API disponível em: http://localhost:11434"
        log_info "Para baixar o modelo Claude Code, execute:"
        log_warning "  docker exec -it ollama-dev-server ollama pull neural-chat"
    else
        log_error "Falha ao iniciar o serviço OLLAMA"
        docker-compose logs
        exit 1
    fi
}

# ============================================================================
# Função: Parar Serviço
# ============================================================================
stop_service() {
    log_info "Parando serviço OLLAMA..."
    cd "$DOCKER_DIR"
    
    docker-compose down
    log_success "Serviço OLLAMA parado com sucesso!"
}

# ============================================================================
# Função: Reiniciar Serviço
# ============================================================================
restart_service() {
    log_info "Reiniciando serviço OLLAMA..."
    stop_service
    sleep 2
    start_service
}

# ============================================================================
# Função: Verificar Status
# ============================================================================
check_status() {
    log_info "Verificando status do serviço..."
    cd "$DOCKER_DIR"
    
    docker-compose ps
    
    if docker-compose ps | grep -q "ollama.*Up"; then
        log_success "Serviço OLLAMA está rodando!"
        
        # Testar API
        log_info "Testando conectividade com API..."
        if curl -s http://localhost:11434/api/tags > /dev/null; then
            log_success "API respondendo normalmente"
            
            # Listar modelos disponíveis
            log_info "Modelos disponíveis:"
            curl -s http://localhost:11434/api/tags | jq '.models[] | .name' 2>/dev/null || log_warning "JQ não instalado. Instale com: sudo apt install jq"
        else
            log_warning "API não respondendo. Aguarde mais um momento..."
        fi
    else
        log_error "Serviço OLLAMA não está rodando"
        exit 1
    fi
}

# ============================================================================
# Função: Baixar Modelo
# ============================================================================
pull_model() {
    local model=$1
    
    if [ -z "$model" ]; then
        log_warning "Nenhum modelo especificado. Usando 'neural-chat' como padrão..."
        model="neural-chat"
    fi
    
    log_info "Baixando modelo: $model"
    docker exec -it ollama-dev-server ollama pull "$model"
    
    log_success "Modelo '$model' baixado com sucesso!"
}

# ============================================================================
# Função: Listar Modelos
# ============================================================================
list_models() {
    log_info "Modelos disponíveis no OLLAMA:"
    docker exec -it ollama-dev-server ollama list
}

# ============================================================================
# Função: Ver Logs
# ============================================================================
view_logs() {
    log_info "Exibindo logs do serviço OLLAMA..."
    cd "$DOCKER_DIR"
    docker-compose logs -f ollama
}

# ============================================================================
# Função: Limpeza Completa
# ============================================================================
cleanup() {
    log_warning "Removendo todos os containers, volumes e networks..."
    cd "$DOCKER_DIR"
    
    read -p "Tem certeza? Isso removerá todos os dados do OLLAMA (s/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        docker-compose down -v
        log_success "Limpeza concluída!"
    else
        log_info "Operação cancelada"
    fi
}

# ============================================================================
# Menu Principal
# ============================================================================
show_menu() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║       OLLAMA - Docker Compose Manager             ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "  1) Iniciar serviço"
    echo "  2) Parar serviço"
    echo "  3) Reiniciar serviço"
    echo "  4) Verificar status"
    echo "  5) Baixar modelo OLLAMA"
    echo "  6) Listar modelos"
    echo "  7) Ver logs"
    echo "  8) Limpeza completa (remove dados)"
    echo "  9) Sair"
    echo ""
}

# ============================================================================
# Main
# ============================================================================
main() {
    case "${1:-}" in
        start)
            start_service
            ;;
        stop)
            stop_service
            ;;
        restart)
            restart_service
            ;;
        status)
            check_status
            ;;
        pull)
            pull_model "${2:-}"
            ;;
        list)
            list_models
            ;;
        logs)
            view_logs
            ;;
        cleanup)
            cleanup
            ;;
        *)
            # Modo interativo
            while true; do
                show_menu
                read -p "Escolha uma opção (1-9): " choice
                echo ""
                
                case $choice in
                    1) start_service ;;
                    2) stop_service ;;
                    3) restart_service ;;
                    4) check_status ;;
                    5) 
                        read -p "Digite o nome do modelo (ex: neural-chat): " model
                        pull_model "$model"
                        ;;
                    6) list_models ;;
                    7) view_logs ;;
                    8) cleanup ;;
                    9) 
                        log_info "Saindo..."
                        exit 0
                        ;;
                    *)
                        log_error "Opção inválida"
                        ;;
                esac
                
                read -p "Pressione ENTER para continuar..."
            done
            ;;
    esac
}

# Executar main
main "$@"
