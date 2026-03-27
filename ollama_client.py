#!/usr/bin/env python3

"""
OLLAMA Client - Exemplo de integração com Python
Comunica com OLLAMA rodando em Docker
"""

import requests
import json
from typing import Optional, Iterator

class OLLAMAClient:
    """Cliente para interagir com OLLAMA local"""
    
    def __init__(self, base_url: str = "http://localhost:11434"):
        """
        Inicializa cliente OLLAMA
        
        Args:
            base_url: URL do servidor OLLAMA
        """
        self.base_url = base_url
        self.timeout = 300  # 5 minutos
    
    def check_health(self) -> bool:
        """Verifica se OLLAMA está acessível"""
        try:
            response = requests.get(
                f"{self.base_url}/api/tags",
                timeout=5
            )
            return response.status_code == 200
        except Exception as e:
            print(f"❌ OLLAMA não acessível: {e}")
            return False
    
    def list_models(self) -> list:
        """Lista modelos disponíveis"""
        try:
            response = requests.get(
                f"{self.base_url}/api/tags",
                timeout=self.timeout
            )
            response.raise_for_status()
            data = response.json()
            
            models = []
            if 'models' in data:
                models = [m['name'] for m in data['models']]
            
            return models
        except Exception as e:
            print(f"❌ Erro ao listar modelos: {e}")
            return []
    
    def chat(
        self,
        message: str,
        model: str = "neural-chat",
        temperature: float = 0.7,
        stream: bool = False
    ) -> Optional[str]:
        """
        Realiza chat com modelo OLLAMA
        
        Args:
            message: Mensagem do usuário
            model: Modelo a usar
            temperature: Criatividade (0-1)
            stream: Se True, retorna generator com streaming
        
        Returns:
            Resposta do modelo
        """
        try:
            payload = {
                "model": model,
                "messages": [
                    {"role": "user", "content": message}
                ],
                "stream": stream,
                "temperature": temperature
            }
            
            if stream:
                return self._chat_stream(payload)
            else:
                response = requests.post(
                    f"{self.base_url}/api/chat",
                    json=payload,
                    timeout=self.timeout
                )
                response.raise_for_status()
                
                data = response.json()
                return data.get('message', {}).get('content', '')
        
        except Exception as e:
            print(f"❌ Erro no chat: {e}")
            return None
    
    def _chat_stream(self, payload: dict) -> Iterator[str]:
        """Streaming de resposta"""
        try:
            response = requests.post(
                f"{self.base_url}/api/chat",
                json=payload,
                timeout=self.timeout,
                stream=True
            )
            response.raise_for_status()
            
            for line in response.iter_lines():
                if line:
                    data = json.loads(line)
                    if 'message' in data and 'content' in data['message']:
                        yield data['message']['content']
        
        except Exception as e:
            print(f"❌ Erro no streaming: {e}")
    
    def generate(
        self,
        prompt: str,
        model: str = "neural-chat",
        stream: bool = False
    ) -> Optional[str]:
        """
        Geração de texto (completion)
        
        Args:
            prompt: Prompt para o modelo
            model: Modelo a usar
            stream: Se True, retorna generator
        
        Returns:
            Texto gerado
        """
        try:
            if stream:
                return self._generate_stream(prompt, model)
            
            response = requests.post(
                f"{self.base_url}/api/generate",
                json={
                    "model": model,
                    "prompt": prompt,
                    "stream": False
                },
                timeout=self.timeout
            )
            response.raise_for_status()
            
            data = response.json()
            return data.get('response', '')
        
        except Exception as e:
            print(f"❌ Erro na geração: {e}")
            return None
    
    def _generate_stream(self, prompt: str, model: str) -> Iterator[str]:
        """Streaming de geração"""
        try:
            response = requests.post(
                f"{self.base_url}/api/generate",
                json={
                    "model": model,
                    "prompt": prompt,
                    "stream": True
                },
                timeout=self.timeout,
                stream=True
            )
            response.raise_for_status()
            
            for line in response.iter_lines():
                if line:
                    data = json.loads(line)
                    if 'response' in data:
                        yield data['response']
        
        except Exception as e:
            print(f"❌ Erro no streaming: {e}")
    
    def pull_model(self, model: str) -> bool:
        """Baixa um modelo"""
        try:
            print(f"⏳ Baixando modelo '{model}'...")
            
            response = requests.post(
                f"{self.base_url}/api/pull",
                json={"name": model},
                timeout=self.timeout
            )
            response.raise_for_status()
            
            print(f"✅ Modelo '{model}' baixado com sucesso!")
            return True
        
        except Exception as e:
            print(f"❌ Erro ao baixar modelo: {e}")
            return False


# ============================================================================
# Exemplos de Uso
# ============================================================================

def main():
    """Demonstração de uso"""
    
    print("╔════════════════════════════════════════════╗")
    print("║      OLLAMA Python Client Demo            ║")
    print("╚════════════════════════════════════════════╝")
    print()
    
    # Inicializar client
    client = OLLAMAClient()
    
    # 1. Verificar saúde
    print("1️⃣ Verificando saúde do servidor...")
    if not client.check_health():
        print("❌ OLLAMA não está acessível!")
        print("   Execute: make start  (na pasta docker/)")
        return
    print("✅ OLLAMA está respondendo!")
    print()
    
    # 2. Listar modelos
    print("2️⃣ Modelos disponíveis:")
    models = client.list_models()
    if models:
        for model in models:
            print(f"   • {model}")
    else:
        print("   Nenhum modelo instalado")
        print("   Execute: make -C docker pull model=neural-chat")
        return
    print()
    
    # 3. Usar modelo padrão
    model = models[0] if models else "neural-chat"
    print(f"3️⃣ Chat com modelo '{model}' (sem streaming):")
    print("   Pergunta: 'O que é Docker?'")
    
    resposta = client.chat("O que é Docker?", model=model)
    if resposta:
        print(f"   Resposta: {resposta[:200]}...")
    print()
    
    # 4. Streaming
    print(f"4️⃣ Chat com streaming:")
    print("   Pergunta: 'Explique containers em 3 linhas'")
    print("   Resposta: ", end="", flush=True)
    
    for chunk in client.chat(
        "Explique containers em 3 linhas",
        model=model,
        stream=True
    ):
        print(chunk, end="", flush=True)
    print("\n")
    
    # 5. Generate (completion)
    print(f"5️⃣ Geração de texto:")
    print("   Prompt: 'Python é uma linguagem de programação...'")
    
    generated = client.generate(
        "Python é uma linguagem de programação",
        model=model
    )
    if generated:
        print(f"   Completado: ...{generated[:150]}")
    print()
    
    print("✅ Exemplo concluído!")


if __name__ == "__main__":
    main()
