# OLLAMA Docker Compose - Guia de Uso

## 📋 Descrição
Ambiente containerizado otimizado com OLLAMA para desenvolvimento e test de sistemas usando IA com Claude Code.

## 🚀 Requisitos
- Docker Engine 20.10+
- Docker Compose 2.0+
- 8GB de RAM (mínimo), 16GB recomendado
- 5GB de espaço em disco (por modelo)

## 📦 Componentes
- **OLLAMA**: Servidor LLM local
- **Rede**: Bridge network isolada (172.20.0.0/16)
- **Volume**: Persistência de modelos

## 🎯 Configuração Otimizada
```yaml
CPU: 4 cores (limite)
RAM: 16GB (limite)
GPU: Suporte NVIDIA (opcional)
```

## 🔨 Como Usar

### Opção 1: Script Interativo (Recomendado)
```bash
cd docker
chmod +x manage.sh
./manage.sh
```

### Opção 2: Comandos Diretos
```bash
# Iniciar
cd docker
./manage.sh start

# Parar
./manage.sh stop

# Reiniciar
./manage.sh restart

# Ver status
./manage.sh status

# Baixar modelo
./manage.sh pull neural-chat

# Listar modelos
./manage.sh list

# Ver logs
./manage.sh logs
```

### Opção 3: Docker Compose Direto
```bash
cd docker

# Iniciar
docker-compose up -d

# Parar
docker-compose down

# Reiniciar
docker-compose restart

# Ver logs
docker-compose logs -f ollama

# Status
docker-compose ps
```

## 📥 Baixar Modelos

Dentro do container:
```bash
# Claude Code (via neural-chat)
docker exec -it ollama-dev-server ollama pull neural-chat

# Outras opções:
docker exec -it ollama-dev-server ollama pull mistral
docker exec -it ollama-dev-server ollama pull llama2
docker exec -it ollama-dev-server ollama pull dolphin-mixtral
```

## 🔌 API OLLAMA

**URL Base**: `http://localhost:11434`

### Testar Conectividade
```bash
curl http://localhost:11434/api/tags
```

### Listar Modelos
```bash
curl http://localhost:11434/api/tags | jq
```

### Chat Completion (cURL)
```bash
curl -X POST http://localhost:11434/api/chat -d '{
  "model": "neural-chat",
  "messages": [
    {"role": "user", "content": "Olá, como vai?"}
  ]
}'
```

### Chat com Stream
```bash
curl -X POST http://localhost:11434/api/chat -d '{
  "model": "neural-chat",
  "stream": true,
  "messages": [
    {"role": "user", "content": "Explique Docker"}
  ]
}'
```

## 🐍 Usar com Python

```python
import requests
import json

BASE_URL = "http://localhost:11434"

def chat(prompt, model="neural-chat"):
    response = requests.post(
        f"{BASE_URL}/api/chat",
        json={
            "model": model,
            "messages": [{"role": "user", "content": prompt}],
            "stream": False
        }
    )
    return response.json()["message"]["content"]

# Usar
resposta = chat("Explique containers Docker")
print(resposta)
```

## 🔍 Monitoramento

### Ver recursos em tempo real
```bash
docker stats ollama-dev-server
```

### Ver logs detalhados
```bash
docker-compose logs -f --tail=50 ollama
```

## 🛠️ Ajustar Recursos

Editar `docker-compose.yml`:

```yaml
deploy:
  resources:
    limits:
      cpus: '4'           # Aumentar para mais CPUs
      memory: 16G         # Aumentar RAM
    reservations:
      cpus: '2'
      memory: 8G
```

## 🔧 Ativar GPU NVIDIA

Se tem GPU NVIDIA, descomente no `docker-compose.yml`:

```yaml
environment:
  - OLLAMA_NUM_GPU=1

devices:
  - /dev/nvidia0:/dev/nvidia0
  - /dev/nvidiactl:/dev/nvidiactl
  - /dev/nvidia-uvm:/dev/nvidia-uvm
```

E instale `nvidia-docker`:
```bash
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | 
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update && sudo apt-get install -y nvidia-docker2
sudo systemctl restart docker
```

## 🔐 Segurança

Para expor apenas na rede local, altere em `docker-compose.yml`:
```yaml
environment:
  - OLLAMA_HOST=127.0.0.1:11434  # Somente localhost
```

Ou use proxy reverso com nginx.

## 🧹 Limpeza

```bash
# Remover container
docker-compose down

# Remover container + volumes (REMOVE MODELOS)
docker-compose down -v

# Remover imagem
docker rmi ollama/ollama:latest
```

## 📊 Troubleshooting

### Porta 11434 já em uso
```bash
# Encontrar processo usando a porta
lsof -i :11434

# Mudar porta no docker-compose.yml
ports:
  - "11435:11434"
```

### Serviço não inicia
```bash
# Ver logs
docker-compose logs ollama

# Verificar espaço em disco
df -h

# Verificar permissões
ls -la
```

### CPU/RAM máximo
Reduzir limites em `docker-compose.yml`:
```yaml
limits:
  cpus: '2'
  memory: 8G
```

## 📚 Modelos Recomendados

| Modelo | Tamanho | Uso |
|--------|---------|-----|
| neural-chat | 4GB | Chat geral, desenvolvimento |
| mistral | 4GB | Performance, instruções |
| dolphin-mixtral | 26GB | Complexos, análise código |
| llama2 | 3.5GB | Leve, rápido |
| orca2 | 6GB | Raciocínio, código |

## 📞 Suporte

Para problemas:
1. Verificar logs: `docker-compose logs -f`
2. Testar API: `curl http://localhost:11434/api/tags`
3. Verificar recursos: `docker stats`

---
**Desenvolvido para otimização máxima de desenvolvimento com IA**
