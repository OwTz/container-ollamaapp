#!/bin/bash

# ============================================================================
# OLLAMA cURL Examples
# Exemplos práticos de como usar OLLAMA via cURL
# ============================================================================

BASE_URL="http://localhost:11434"
MODEL="neural-chat"

# Cores
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# ============================================================================
# Função: Testar Conectividade
# ============================================================================
test_connection() {
    echo -e "${BLUE}[1] Testando conexão com OLLAMA...${NC}"
    echo ""
    
    if curl -s "$BASE_URL/api/tags" > /dev/null; then
        echo -e "${GREEN}✓ OLLAMA respondendo em $BASE_URL${NC}"
    else
        echo -e "${RED}✗ Falha ao conectar em $BASE_URL${NC}"
        echo "Inicie com: make start"
        exit 1
    fi
    echo ""
}

# ============================================================================
# Função: Listar Modelos
# ============================================================================
list_models() {
    echo -e "${BLUE}[2] Listando modelos disponíveis...${NC}"
    echo ""
    
    curl -s "$BASE_URL/api/tags" | jq '.models[] | {name: .name, size: .size}' || \
    curl -s "$BASE_URL/api/tags"
    
    echo ""
}

# ============================================================================
# Função: Chat Simples
# ============================================================================
simple_chat() {
    echo -e "${BLUE}[3] Chat simples${NC}"
    echo "Pergunta: O que é Docker?"
    echo ""
    
    curl -s -X POST "$BASE_URL/api/chat" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "messages": [
                {"role": "user", "content": "O que é Docker?"}
            ],
            "stream": false
        }' | jq '.message.content' -r
    
    echo ""
}

# ============================================================================
# Função: Chat com Streaming
# ============================================================================
streaming_chat() {
    echo -e "${BLUE}[4] Chat com Streaming${NC}"
    echo "Pergunta: Explique Kubernetes em 5 linhas"
    echo ""
    echo "Resposta: "
    
    curl -s -X POST "$BASE_URL/api/chat" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "messages": [
                {"role": "user", "content": "Explique Kubernetes em 5 linhas"}
            ],
            "stream": true
        }' | jq '.message.content' -r -s
    
    echo ""
}

# ============================================================================
# Função: Generate (Completion)
# ============================================================================
generate_text() {
    echo -e "${BLUE}[5] Geração de Texto (Completion)${NC}"
    echo "Prompt: A inteligência artificial é"
    echo ""
    
    curl -s -X POST "$BASE_URL/api/generate" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "prompt": "A inteligência artificial é",
            "stream": false
        }' | jq '.response' -r
    
    echo ""
}

# ============================================================================
# Função: Embedding
# ============================================================================
create_embedding() {
    echo -e "${BLUE}[6] Criar Embedding${NC}"
    echo "Texto: 'Docker é um containers technology'"
    echo ""
    
    response=$(curl -s -X POST "$BASE_URL/api/embeddings" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "prompt": "Docker é um containers technology"
        }')
    
    echo $response | jq '.embedding | length' 2>/dev/null && \
        echo "✓ Embedding criado com sucesso ($(echo $response | jq '.embedding | length') dimensões)" || \
        echo "Note: Embedding pode não ser suportado por este modelo"
    
    echo ""
}

# ============================================================================
# Função: Status do Modelo
# ============================================================================
model_status() {
    echo -e "${BLUE}[7] Status do Modelo${NC}"
    echo "Modelo: $MODEL"
    echo ""
    
    curl -s -X POST "$BASE_URL/api/show" \
        -H "Content-Type: application/json" \
        -d '{"name": "'$MODEL'"}' | jq '.' || \
        echo "Modelo não encontrado. Faça download com: make pull model=$MODEL"
    
    echo ""
}

# ============================================================================
# Função: Teste de Velocidade
# ============================================================================
speed_test() {
    echo -e "${BLUE}[8] Teste de Velocidade${NC}"
    echo "Medindo tempo de resposta para: 'Olá'"
    echo ""
    
    start=$(date +%s%N)
    
    curl -s -X POST "$BASE_URL/api/chat" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "messages": [{"role": "user", "content": "Olá"}],
            "stream": false
        }' > /dev/null
    
    end=$(date +%s%N)
    
    elapsed=$((($end - $start) / 1000000))
    
    echo "⏱️  Tempo de resposta: ${elapsed}ms"
    echo ""
}

# ============================================================================
# Função: Chat Multi-turno
# ============================================================================
multi_turn_chat() {
    echo -e "${BLUE}[9] Chat Multi-turno${NC}"
    echo ""
    
    echo "Turno 1: Usuário pergunta sobre Docker"
    curl -s -X POST "$BASE_URL/api/chat" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "messages": [
                {"role": "user", "content": "O que é Docker?"}
            ],
            "stream": false
        }' | jq '.message.content' -r | head -c 150
    
    echo ""
    echo "..."
    echo ""
    
    echo "Turno 2: Seguimento da conversa"
    curl -s -X POST "$BASE_URL/api/chat" \
        -H "Content-Type: application/json" \
        -d '{
            "model": "'$MODEL'",
            "messages": [
                {"role": "user", "content": "O que é Docker?"},
                {"role": "assistant", "content": "Docker é uma plataforma de containerização..."},
                {"role": "user", "content": "Como utilizar Docker?"}
            ],
            "stream": false
        }' | jq '.message.content' -r | head -c 150
    
    echo ""
    echo "..."
    echo ""
}

# ============================================================================
# Função: Baixar Modelo
# ============================================================================
pull_model() {
    local model_name=${1:-$MODEL}
    
    echo -e "${BLUE}[10] Baixando Modelo${NC}"
    echo "Modelo: $model_name"
    echo ""
    
    curl -X POST "$BASE_URL/api/pull" \
        -H "Content-Type: application/json" \
        -d '{"name": "'$model_name'"}' -N || \
        echo "Erro ao baixar modelo"
    
    echo ""
}

# ============================================================================
# Menu Principal
# ============================================================================
show_menu() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║     OLLAMA cURL Examples Menu             ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""
    echo "  1) Testar conexão"
    echo "  2) Listar modelos"
    echo "  3) Chat simples"
    echo "  4) Chat com streaming"
    echo "  5) Geração de texto"
    echo "  6) Criar embedding"
    echo "  7) Status do modelo"
    echo "  8) Teste de velocidade"
    echo "  9) Chat multi-turno"
    echo "  10) Baixar modelo"
    echo "  11) ALL (executar todos)"
    echo "  0) Sair"
    echo ""
}

# ============================================================================
# Main
# ============================================================================
main() {
    case "${1:-0}" in
        1) test_connection ;;
        2) test_connection && list_models ;;
        3) test_connection && simple_chat ;;
        4) test_connection && streaming_chat ;;
        5) test_connection && generate_text ;;
        6) test_connection && create_embedding ;;
        7) test_connection && model_status ;;
        8) test_connection && speed_test ;;
        9) test_connection && multi_turn_chat ;;
        10) 
            test_connection
            read -p "Digite o nome do modelo (Default: $MODEL): " model
            pull_model "${model:-$MODEL}"
            ;;
        all)
            test_connection
            list_models
            simple_chat
            streaming_chat
            generate_text
            create_embedding
            model_status
            speed_test
            multi_turn_chat
            ;;
        0) exit 0 ;;
        *)
            # Modo interativo
            while true; do
                show_menu
                read -p "Escolha uma opção (0-11): " choice
                echo ""
                
                case $choice in
                    1) test_connection ;;
                    2) test_connection && list_models ;;
                    3) test_connection && simple_chat ;;
                    4) test_connection && streaming_chat ;;
                    5) test_connection && generate_text ;;
                    6) test_connection && create_embedding ;;
                    7) test_connection && model_status ;;
                    8) test_connection && speed_test ;;
                    9) test_connection && multi_turn_chat ;;
                    10)
                        read -p "Digite o nome do modelo (Default: $MODEL): " model
                        pull_model "${model:-$MODEL}"
                        ;;
                    11)
                        test_connection
                        list_models
                        simple_chat
                        streaming_chat
                        generate_text
                        create_embedding
                        model_status
                        speed_test
                        multi_turn_chat
                        ;;
                    0)
                        echo -e "${GREEN}Até logo!${NC}"
                        exit 0
                        ;;
                    *)
                        echo -e "${RED}Opção inválida${NC}"
                        ;;
                esac
                
                read -p "Pressione ENTER para continuar..."
            done
            ;;
    esac
}

main "$@"
