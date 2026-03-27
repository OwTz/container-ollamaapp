/**
 * OLLAMA Client - Exemplo de integração com Node.js/JavaScript
 * Comunica com OLLAMA rodando em Docker
 */

class OLLAMAClient {
  /**
   * Inicializa cliente OLLAMA
   * @param {string} baseUrl - URL do servidor OLLAMA
   */
  constructor(baseUrl = "http://localhost:11434") {
    this.baseUrl = baseUrl;
    this.timeout = 300000; // 5 minutos
  }

  /**
   * Verifica se OLLAMA está acessível
   */
  async checkHealth() {
    try {
      const response = await fetch(`${this.baseUrl}/api/tags`, {
        timeout: 5000,
      });
      return response.ok;
    } catch (error) {
      console.error(`❌ OLLAMA não acessível: ${error.message}`);
      return false;
    }
  }

  /**
   * Lista modelos disponíveis
   */
  async listModels() {
    try {
      const response = await fetch(`${this.baseUrl}/api/tags`);
      const data = await response.json();

      return data.models ? data.models.map((m) => m.name) : [];
    } catch (error) {
      console.error(`❌ Erro ao listar modelos: ${error.message}`);
      return [];
    }
  }

  /**
   * Realiza chat com modelo OLLAMA
   * @param {string} message - Mensagem do usuário
   * @param {string} model - Modelo a usar
   * @param {number} temperature - Criatividade (0-1)
   * @param {boolean} stream - Se true, retorna stream
   */
  async chat(message, model = "neural-chat", temperature = 0.7, stream = false) {
    try {
      const payload = {
        model,
        messages: [{ role: "user", content: message }],
        stream,
        temperature,
      };

      if (stream) {
        return this._chatStream(payload);
      } else {
        const response = await fetch(`${this.baseUrl}/api/chat`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(payload),
          timeout: this.timeout,
        });

        const data = await response.json();
        return data.message?.content || "";
      }
    } catch (error) {
      console.error(`❌ Erro no chat: ${error.message}`);
      return null;
    }
  }

  /**
   * Streaming de chat
   */
  async *_chatStream(payload) {
    try {
      const response = await fetch(`${this.baseUrl}/api/chat`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
        timeout: this.timeout,
      });

      const reader = response.body.getReader();
      const decoder = new TextDecoder();

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        const text = decoder.decode(value);
        const lines = text.split("\n").filter((l) => l);

        for (const line of lines) {
          try {
            const data = JSON.parse(line);
            if (data.message?.content) {
              yield data.message.content;
            }
          } catch (e) {
            // Ignorar linhas que não são JSON válido
          }
        }
      }
    } catch (error) {
      console.error(`❌ Erro no streaming: ${error.message}`);
    }
  }

  /**
   * Geração de texto (completion)
   */
  async generate(prompt, model = "neural-chat", stream = false) {
    try {
      if (stream) {
        return this._generateStream(prompt, model);
      }

      const response = await fetch(`${this.baseUrl}/api/generate`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          model,
          prompt,
          stream: false,
        }),
        timeout: this.timeout,
      });

      const data = await response.json();
      return data.response || "";
    } catch (error) {
      console.error(`❌ Erro na geração: ${error.message}`);
      return null;
    }
  }

  /**
   * Streaming de geração
   */
  async *_generateStream(prompt, model) {
    try {
      const response = await fetch(`${this.baseUrl}/api/generate`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          model,
          prompt,
          stream: true,
        }),
        timeout: this.timeout,
      });

      const reader = response.body.getReader();
      const decoder = new TextDecoder();

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;

        const text = decoder.decode(value);
        const lines = text.split("\n").filter((l) => l);

        for (const line of lines) {
          try {
            const data = JSON.parse(line);
            if (data.response) {
              yield data.response;
            }
          } catch (e) {
            // Ignorar linhas que não são JSON válido
          }
        }
      }
    } catch (error) {
      console.error(`❌ Erro no streaming: ${error.message}`);
    }
  }

  /**
   * Baixa um modelo
   */
  async pullModel(model) {
    try {
      console.log(`⏳ Baixando modelo '${model}'...`);

      const response = await fetch(`${this.baseUrl}/api/pull`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ name: model }),
        timeout: this.timeout,
      });

      if (response.ok) {
        console.log(`✅ Modelo '${model}' baixado com sucesso!`);
        return true;
      } else {
        console.error(`❌ Erro ao baixar modelo`);
        return false;
      }
    } catch (error) {
      console.error(`❌ Erro ao baixar modelo: ${error.message}`);
      return false;
    }
  }
}

// ============================================================================
// Exemplo de Uso
// ============================================================================

async function main() {
  console.log("╔════════════════════════════════════════════╗");
  console.log("║      OLLAMA JavaScript Client Demo        ║");
  console.log("╚════════════════════════════════════════════╝");
  console.log();

  const client = new OLLAMAClient();

  // 1. Verificar saúde
  console.log("1️⃣ Verificando saúde do servidor...");
  const healthy = await client.checkHealth();
  if (!healthy) {
    console.log("❌ OLLAMA não está acessível!");
    console.log("   Execute: make start  (na pasta docker/)");
    return;
  }
  console.log("✅ OLLAMA está respondendo!");
  console.log();

  // 2. Listar modelos
  console.log("2️⃣ Modelos disponíveis:");
  const models = await client.listModels();
  if (models.length > 0) {
    models.forEach((model) => console.log(`   • ${model}`));
  } else {
    console.log("   Nenhum modelo instalado");
    console.log("   Execute: make -C docker pull model=neural-chat");
    return;
  }
  console.log();

  // 3. Usar modelo padrão
  const model = models[0] || "neural-chat";
  console.log(`3️⃣ Chat com modelo '${model}' (sem streaming):`);
  console.log("   Pergunta: 'O que é Docker?'");

  const resposta = await client.chat("O que é Docker?", model);
  if (resposta) {
    console.log(`   Resposta: ${resposta.substring(0, 200)}...`);
  }
  console.log();

  // 4. Streaming
  console.log(`4️⃣ Chat com streaming:`);
  console.log("   Pergunta: 'Explique containers em 3 linhas'");
  console.log("   Resposta: ", "");

  const streamGenerator = await client.chat(
    "Explique containers em 3 linhas",
    model,
    0.7,
    true
  );

  if (streamGenerator) {
    for await (const chunk of streamGenerator) {
      process.stdout.write(chunk);
    }
  }
  console.log("\n");

  // 5. Generate (completion)
  console.log(`5️⃣ Geração de texto:`);
  console.log("   Prompt: 'Python é uma linguagem de programação...'");

  const generated = await client.generate(
    "Python é uma linguagem de programação",
    model
  );
  if (generated) {
    console.log(`   Completado: ...${generated.substring(0, 150)}`);
  }
  console.log();

  console.log("✅ Exemplo concluído!");
}

// Executar se for o arquivo principal
if (require.main === module) {
  main().catch(console.error);
}

// Exportar para uso em outros arquivos
module.exports = OLLAMAClient;
