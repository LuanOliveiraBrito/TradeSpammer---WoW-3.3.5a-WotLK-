# 📢 TradeSpammer - WoW 3.3.5a (WotLK)

Addon para World of Warcraft 3.3.5a que automatiza o envio de mensagens no Trade Chat com alertas de whisper em tempo real — inclusive **notificações do Windows** quando você está em outra janela.

![Interface: 30300](https://img.shields.io/badge/Interface-30300-blue)
![WoW Version](https://img.shields.io/badge/WoW-3.3.5a%20(WotLK)-orange)
![Version](https://img.shields.io/badge/Version-2.0-green)

---

## ✨ Funcionalidades

### Addon (In-Game)
- **Auto-spam no Trade Chat** com intervalo configurável (mínimo 5s)
- **Interface gráfica completa** — janela arrastável com todas as opções
- **Botão no minimap** — clique esquerdo abre a GUI, clique direito liga/desliga o spam
- **Detecção de whispers** — quando alguém responde à sua mensagem
- **Alertas visuais** — popup com nome do jogador, flash na tela
- **Alertas sonoros** — toca sons de aviso ao receber whisper
- **Histórico de whispers** — lista rolável dentro da GUI
- **Botão de reply rápido** — abre `/w Jogador` direto do popup de alerta
- **Contador de mensagens** e tempo desde o início
- **Configurações salvas** — tudo persiste entre sessões (SavedVariables)
- **Suporte a múltiplos canais** — Trade, General, Say, Yell, Guild

### Script Python (Notificação Windows)
- **Notificação toast do Windows** quando recebe whisper (mesmo fora do jogo)
- **Alerta sonoro** via beep do sistema
- Funciona monitorando a pasta `Screenshots/` — o addon tira um screenshot como sinal
- Compatível com **Windows 10/11**

---

## 📁 Estrutura de Arquivos

```
TradeSpammer/
├── TradeSpammer.toc          # Arquivo de definição do addon
├── TradeSpammer.lua          # Core - engine de spam, detecção de whisper, config
├── TradeSpammerGUI.lua       # Interface gráfica completa
├── TradeSpammerMinimap.lua   # Botão arrastável no minimap
├── TradeSpamNotifier.py      # Script Python - notificação Windows
└── README.md
```

---

## 🚀 Instalação

### Addon
1. Copie a pasta `TradeSpammer/` para:
   ```
   World of Warcraft 3.3.5a/Interface/AddOns/TradeSpammer/
   ```
2. Reinicie o WoW (ou faça `/reload`)
3. O botão aparecerá no minimap automaticamente

### Script de Notificação (opcional)
1. Instale Python 3.8+
2. Instale a dependência:
   ```bash
   pip install winotify
   ```
3. Rode o script em um terminal separado:
   ```bash
   python TradeSpamNotifier.py
   ```

---

## 🎮 Como Usar

### Interface Gráfica
- **Clique esquerdo no minimap** → Abre/fecha a janela
- **Clique direito no minimap** → Liga/desliga o spam rapidamente
- Na janela, configure a mensagem, canal, intervalo e alertas
- Clique em **INICIAR** para começar

### Comandos de Chat
| Comando | Descrição |
|---|---|
| `/spam` | Abre/fecha a janela |
| `/spam start` | Inicia o spam |
| `/spam stop` | Para o spam |
| `/spam msg <texto>` | Define a mensagem |
| `/spam interval <seg>` | Define o intervalo (mín. 5s) |
| `/spam channel <canal>` | Define o canal (trade/general/say/yell/guild) |
| `/spam test` | Simula um whisper para testar alertas |
| `/spam minimap` | Mostra/esconde o botão do minimap |
| `/spam help` | Lista todos os comandos |
| `/ts` | Atalho para `/spam` |

### Exemplos
```
/spam msg WTS Nexus Crystal 2g cada - PST!
/spam interval 45
/spam channel trade
/spam start
```

---

## ⚙️ Configurações

| Opção | Padrão | Descrição |
|---|---|---|
| Mensagem | `WTS [Item] - PST!` | Texto enviado no chat |
| Intervalo | `30s` | Tempo entre mensagens (mín. 5s) |
| Canal | `trade` | Canal de envio |
| Popup de alerta | ✅ | Popup in-game ao receber whisper |
| Som no whisper | ✅ | Toca som de alerta |
| Screenshot (Python) | ✅ | Tira screenshot como sinal para o notificador |

> **Nota:** Os alertas de whisper **só funcionam quando o spam está ativo**. Com o spam parado, whispers são ignorados pelo addon.

---

## 🖥️ Script Python — TradeSpamNotifier.py

O script monitora a pasta `Screenshots/` do WoW. Quando o addon recebe um whisper e tira um screenshot, o script detecta o novo arquivo e envia uma notificação do Windows.

### Uso
```bash
# Básico (detecta o caminho do WoW automaticamente)
python TradeSpamNotifier.py

# Com MessageBox ao invés de toast
python TradeSpamNotifier.py --messagebox

# Sem som
python TradeSpamNotifier.py --no-sound

# Intervalo de checagem customizado (padrão: 2s)
python TradeSpamNotifier.py --interval 1
```

### Como funciona
```
[Whisper recebido no WoW]
        ↓
[Addon tira Screenshot()]
        ↓
[Novo arquivo em Screenshots/]
        ↓
[Python detecta o arquivo]
        ↓
[Notificação Toast do Windows + Beep]
```

---

## 📸 Preview

### Janela Principal
- Barra de título verde com indicador de status
- Campo de mensagem, seletor de canal, intervalo
- Checkboxes de alertas
- Botões Iniciar / Parar / Testar
- Contador regressivo até o próximo envio
- Histórico de whispers rolável

### Minimap
- Ícone de moeda dourada
- Fica verde quando o spam está ativo
- Arrastável ao redor do minimap
- Tooltip com informações de status

---

## ⚠️ Avisos

- **Use com responsabilidade.** Spam excessivo pode resultar em mute/ban dependendo do servidor.
- O intervalo mínimo é **5 segundos** para evitar flood.
- O addon foi feito para **WoW 3.3.5a (build 12340)** — pode não funcionar em outras versões.
- O script Python requer **Windows 10/11** para as notificações toast.

---

## 📝 Changelog

### v2.0
- Interface gráfica completa (janela arrastável)
- Botão no minimap (arrastável, com tooltip)
- Dropdown de seleção de canal
- Histórico de whispers com scroll
- Popup de alerta com botão de reply
- Contagem regressiva para próximo envio
- Alertas só ativam com spam ligado
- Checkboxes para configurar alertas individualmente

### v1.0
- Versão inicial (comandos de chat apenas)
- Spam automático no Trade Chat
- Detecção de whispers
- Notificação Windows via Screenshot + Python

---

## 📄 Licença

Este projeto é de uso livre. Faça o que quiser com ele. 🍺
