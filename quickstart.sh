#!/bin/bash

# ============================================================================
# Quick Start - OLLAMA Docker Compose
# Inicializa o ambiente de desenvolvimento com um único comando
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

clear

cat << "EOF"
╔════════════════════════════════════════════════════════════╗
║          OLLAMA + Claude - Quick Start                     ║
║     Ambiente otimizado para desenvolvimento com IA         ║
╚════════════════════════════════════════════════════════════╝
EOF

echo ""
echo -e "${BLUE}Verificando pré-requisitos...${NC}"
echo ""

# Verificar Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker não está instalado${NC}"
    echo "Instale em: https://docs.docker.com/install/"
    exit 1
fi
echo -e "${GREEN}✓ Docker instalado${NC}"

# Verificar Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}✗ Docker Compose não está instalado${NC}"
    echo "Instale em: https://docs.docker.com/compose/install/"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose instalado${NC}"

# Verificar espaço em disco
available_space=$(df "$SCRIPT_DIR" | awk 'NR==2 {print $4}')
required_space=$((5 * 1024 * 1024)) # 5GB em KB

if [ "$available_space" -lt "$required_space" ]; then
    echo -e "${YELLOW}⚠ Aviso: Apenas $(($available_space / 1024 / 1024))GB disponível (recomendado 5GB+)${NC}"
fi
echo -e "${GREEN}✓ Espaço em disco verificado${NC}"

echo ""
echo -e "${BLUE}Configurando ambiente...${NC}"
echo ""

# Criar diretórios necessários
mkdir -p "$SCRIPT_DIR/docker/ollama_data"
mkdir -p "$SCRIPT_DIR/docker/config"
mkdir -p "$SCRIPT_DIR/docker/models"

echo -e "${GREEN}✓ Diretórios criados${NC}"

# Copiar .env.example se não existir .env
if [ ! -f "$SCRIPT_DIR/docker/.env" ]; then
    if [ -f "$SCRIPT_DIR/docker/.env.example" ]; then
        cp "$SCRIPT_DIR/docker/.env.example" "$SCRIPT_DIR/docker/.env"
        echo -e "${GREEN}✓ .env criado de .env.example${NC}"
    fi
fi

# Tornar manage.sh executável
if [ -f "$SCRIPT_DIR/docker/manage.sh" ]; then
    chmod +x "$SCRIPT_DIR/docker/manage.sh"
    echo -e "${GREEN}✓ Script manage.sh ativado${NC}"
fi

echo ""
echo -e "${BLUE}Iniciando serviços...${NC}"
echo ""

cd "$SCRIPT_DIR/docker"

# Iniciar containers
docker-compose up -d

echo ""
echo -e "${GREEN}✓ OLLAMA iniciado com sucesso!${NC}"
echo ""

# Aguardar inicialização
echo -e "${BLUE}Aguardando inicialização (15s)...${NC}"
sleep 15

# Testar conectividade
echo ""
echo -e "${BLUE}Testando conectividade...${NC}"

if curl -s http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo -e "${GREEN}✓ API respondendo normalmente${NC}"
else
    echo -e "${YELLOW}⚠ API pode estar iniciando, aguarde mais um momento${NC}"
fi

echo ""
echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${GREEN}🎉 AMBIENTE PRONTO PARA USO!${NC}"
echo ""
echo -e "📍 ${BLUE}API OLLAMA:${NC} http://localhost:11434"
echo ""
echo -e "${YELLOW}Próximos passos:${NC}"
echo ""
echo "1) Baixar um modelo:"
echo -e "   ${GREEN}cd docker && ./manage.sh pull neural-chat${NC}"
echo "   ou"
echo -e "   ${GREEN}make -C docker pull model=neural-chat${NC}"
echo ""
echo "2) Verificar modelos instalados:"
echo -e "   ${GREEN}make -C docker list${NC}"
echo ""
echo "3) Ver status:"
echo -e "   ${GREEN}make -C docker status${NC}"
echo ""
echo "4) Ver logs:"
echo -e "   ${GREEN}make -C docker logs${NC}"
echo ""
echo "5) Usar interface interativa:"
echo -e "   ${GREEN}cd docker && ./manage.sh${NC}"
echo ""
echo -e "${BLUE}════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "📚 Para mais informações, leia: ${BLUE}docker/README.md${NC}"
echo ""
