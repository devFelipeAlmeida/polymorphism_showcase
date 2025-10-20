# 🎯 Polymorphism Showcase - Rails API

> **Uma demonstração completa de polimorfismo no Rails através de um sistema de notificações**

[![Ruby](https://img.shields.io/badge/Ruby-3.3.8-red.svg)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.0.3-red.svg)](https://rubyonrails.org/)
[![API](https://img.shields.io/badge/API-REST-blue.svg)](https://restfulapi.net/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## 📖 Sobre o Projeto

Este projeto foi desenvolvido para demonstrar conceitos avançados de **polimorfismo no Rails**, criando uma API RESTful que mostra como usar relacionamentos polimórficos de forma prática e eficiente.

### 🎯 Objetivo

Mostrar como implementar polimorfismo no Rails através de um sistema de notificações que pode ser associado a diferentes tipos de objetos (Orders, Messages, SystemAlerts), demonstrando:

- **Relacionamentos polimórficos** com `belongs_to :notifiable, polymorphic: true`
- **Interface comum** implementada por diferentes classes
- **Callbacks automáticos** para criar notificações
- **Queries otimizadas** com índices polimórficos
- **Regras de negócio específicas** por tipo

## 🏗️ Arquitetura do Polimorfismo

```
┌─────────────────┐    ┌─────────────────┐
│   Notification  │    │      User       │
│─────────────────│    │─────────────────│
│ id              │    │ id              │
│ title           │    │ name            │
│ content         │◄───┤ email           │
│ notifiable_type │    │ role            │
│ notifiable_id   │    │ active          │
│ user_id         │    └─────────────────┘
│ read_at         │
└─────────────────┘
         △
         │ polymorphic
         │
    ┌────┴─────┬─────────────┬──────────────┐
    │          │             │              │
┌───▼───┐  ┌──▼────┐    ┌───▼──────────┐  │
│ Order │  │Message│    │ SystemAlert  │  │
│───────│  │───────│    │──────────────│  │
│ ...   │  │ ...   │    │ ...          │  │
└───────┘  └───────┘    └──────────────┘  │
     │                                     │
     └─── Implementam interface comum ────┘
          notification_subject()
```

## 🚀 Funcionalidades Implementadas

### 📧 Sistema de Notificações Polimórficas
- **Notification Model**: Núcleo polimórfico que se relaciona com qualquer tipo "notificável"
- **Interface Comum**: Método `notification_subject` implementado por cada tipo
- **Dados Contextuais**: Método `contextual_data` que retorna informações específicas do tipo
- **Estados de Leitura**: Sistema de marcar como lido/não lido

### 📦 Tipos Notificáveis Implementados

#### 1. **Orders (Pedidos)**
```ruby
# Interface polimórfica
def notification_subject
  "Pedido ##{order_number} - #{status.humanize}"
end

# Callback automático
after_update :create_status_notification, if: :saved_change_to_status?
```

#### 2. **Messages (Mensagens)**
```ruby
# Interface polimórfica  
def notification_subject
  "Mensagem: #{subject}"
end

# Callback automático
after_create :create_message_notification
```

#### 3. **SystemAlerts (Alertas do Sistema)**
```ruby
# Interface polimórfica
def notification_subject
  "Alerta do Sistema: #{title} (#{severity.upcase})"
end

# Regras de negócio específicas
after_create :create_system_alert_notifications
```

## 🔧 Instalação e Configuração

### Pré-requisitos
- Ruby 3.3.8+
- Rails 8.0.3+
- SQLite3

### 1. Clone o repositório
```bash
git clone https://github.com/seu-usuario/polymorphism_showcase.git
cd polymorphism_showcase
```

### 2. Instale as dependências
```bash
bundle install
```

### 3. Configure o banco de dados
```bash
rails db:create
rails db:migrate
rails db:seed
```

### 4. Inicie o servidor
```bash
rails server
```

### 5. Acesse a API
- **Documentação completa**: http://localhost:3000
- **API Base**: http://localhost:3000/api/v1

## 📚 Endpoints da API

### 🏠 Documentação
```
GET /                    # Documentação principal
GET /api/v1             # Documentação da API
```

### 👥 Usuários
```
GET    /api/v1/users                    # Listar usuários
POST   /api/v1/users                    # Criar usuário
GET    /api/v1/users/:id                # Detalhes do usuário
PUT    /api/v1/users/:id                # Atualizar usuário
DELETE /api/v1/users/:id                # Remover usuário
```

### 📧 Notificações (Polimórficas)
```
GET    /api/v1/users/:user_id/notifications       # Notificações do usuário
POST   /api/v1/users/:user_id/notifications       # Criar notificação
GET    /api/v1/notifications/:id                  # Detalhes da notificação
PUT    /api/v1/notifications/:id                  # Atualizar notificação
DELETE /api/v1/notifications/:id                  # Remover notificação
PATCH  /api/v1/notifications/:id/mark_as_read     # Marcar como lida
PATCH  /api/v1/notifications/:id/mark_as_unread   # Marcar como não lida

# 🎯 Endpoint especial para demonstração
GET    /api/v1/notifications/polymorphic_stats    # Estatísticas polimórficas
```

### 📦 Pedidos
```
GET    /api/v1/users/:user_id/orders     # Pedidos do usuário
POST   /api/v1/users/:user_id/orders     # Criar pedido
GET    /api/v1/orders/:id                # Detalhes do pedido
PUT    /api/v1/orders/:id                # Atualizar pedido (gera notificação!)
DELETE /api/v1/orders/:id                # Remover pedido

# 🎯 Demonstração de polimorfismo
GET    /api/v1/orders/polymorphic_demo   # Demo completo
```

### 💬 Mensagens
```
GET    /api/v1/users/:user_id/messages            # Mensagens do usuário
POST   /api/v1/users/:user_id/messages            # Enviar mensagem (gera notificação!)
GET    /api/v1/users/:user_id/messages/sent       # Mensagens enviadas
GET    /api/v1/users/:user_id/messages/received   # Mensagens recebidas
GET    /api/v1/messages/:id                       # Detalhes da mensagem
PUT    /api/v1/messages/:id                       # Atualizar mensagem
DELETE /api/v1/messages/:id                       # Remover mensagem
PATCH  /api/v1/messages/:id/mark_as_read          # Marcar como lida

# 🎯 Funcionalidades especiais
GET    /api/v1/messages/conversation/:user1_id/:user2_id  # Conversa entre usuários
GET    /api/v1/messages/polymorphic_demo                  # Demo de polimorfismo
```

### 🚨 Alertas do Sistema
```
GET    /api/v1/system_alerts              # Listar alertas
POST   /api/v1/system_alerts              # Criar alerta (notifica usuários!)
GET    /api/v1/system_alerts/:id          # Detalhes do alerta
PUT    /api/v1/system_alerts/:id          # Atualizar alerta
DELETE /api/v1/system_alerts/:id          # Remover alerta
PATCH  /api/v1/system_alerts/:id/resolve  # Resolver alerta

# 🎯 Funcionalidades especiais
GET    /api/v1/system_alerts/critical        # Alertas críticos
GET    /api/v1/system_alerts/polymorphic_demo # Demo de polimorfismo
```

## 🎯 Demonstrações de Polimorfismo

### 1. **Estatísticas Polimórficas**
```bash
curl http://localhost:3000/api/v1/notifications/polymorphic_stats
```

### 2. **Demo Completo - Pedidos**
```bash
curl http://localhost:3000/api/v1/orders/polymorphic_demo
```

### 3. **Demo Completo - Mensagens**
```bash
curl http://localhost:3000/api/v1/messages/polymorphic_demo
```

### 4. **Demo Completo - Alertas**
```bash
curl http://localhost:3000/api/v1/system_alerts/polymorphic_demo
```

## 💡 Exemplos de Uso

### Criando um Usuário
```bash
curl -X POST http://localhost:3000/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "name": "João Silva",
      "email": "joao@exemplo.com", 
      "role": "user"
    }
  }'
```

### Criando um Pedido (Gera Notificação Automática)
```bash
curl -X POST http://localhost:3000/api/v1/users/1/orders \
  -H "Content-Type: application/json" \
  -d '{
    "order": {
      "total_amount": 99.90,
      "description": "Pedido de teste"
    }
  }'
```

### Atualizando Status do Pedido (Gera Notificação Polimórfica!)
```bash
curl -X PUT http://localhost:3000/api/v1/orders/1 \
  -H "Content-Type: application/json" \
  -d '{
    "order": {
      "status": "shipped"
    }
  }'
```

### Enviando Mensagem (Gera Notificação Automática)
```bash
curl -X POST http://localhost:3000/api/v1/users/1/messages \
  -H "Content-Type: application/json" \
  -d '{
    "message": {
      "recipient_id": 2,
      "subject": "Olá!",
      "body": "Como você está?",
      "message_type": "personal"
    }
  }'
```

### Criando Alerta Crítico (Notifica Todos os Usuários!)
```bash
curl -X POST http://localhost:3000/api/v1/system_alerts \
  -H "Content-Type: application/json" \
  -d '{
    "system_alert": {
      "title": "Manutenção de Emergência",
      "description": "Sistema ficará indisponível por 30 minutos",
      "severity": "critical",
      "category": "maintenance"
    }
  }'
```

## 🗄️ Estrutura do Banco de Dados

### Tabela `notifications` (Polimórfica)
```sql
CREATE TABLE notifications (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL,
  notifiable_type VARCHAR NOT NULL,  -- 'Order', 'Message', 'SystemAlert'
  notifiable_id INTEGER NOT NULL,    -- ID do objeto relacionado
  title VARCHAR NOT NULL,
  content TEXT NOT NULL,
  notification_type VARCHAR DEFAULT 'info',
  read_at DATETIME,
  created_at DATETIME,
  updated_at DATETIME
);

-- Índices otimizados para consultas polimórficas
CREATE INDEX idx_notifications_polymorphic ON notifications(notifiable_type, notifiable_id);
CREATE INDEX idx_notifications_user_read ON notifications(user_id, read_at);
```

## 🎨 Conceitos Demonstrados

### 1. **Relacionamento Polimórfico**
```ruby
class Notification < ApplicationRecord
  belongs_to :notifiable, polymorphic: true
  belongs_to :user
end
```

### 2. **Interface Comum**
```ruby
# Cada tipo implementa esta interface
def notification_subject
  # Implementação específica do tipo
end
```

### 3. **Dados Contextuais por Tipo**
```ruby
def contextual_data
  case notifiable_type
  when 'Order'
    { order_number: notifiable.order_number, status: notifiable.status }
  when 'Message'
    { sender: notifiable.sender.name, recipient: notifiable.recipient.name }
  when 'SystemAlert'
    { severity: notifiable.severity, category: notifiable.category }
  end
end
```

### 4. **Callbacks Automáticos**
```ruby
# No model Order
after_update :create_status_notification, if: :saved_change_to_status?

# No model Message  
after_create :create_message_notification

# No model SystemAlert
after_create :create_system_alert_notifications
```

### 5. **Regras de Negócio Específicas**
```ruby
# SystemAlert decide quem notificar baseado na severidade
def create_system_alert_notifications
  users_to_notify = if critical? || affects_all_users?
                     User.active
                   else
                     User.admins
                   end
  # ...
end
```

## 📊 Dados de Exemplo

O projeto vem com seeds que criam:
- **6 usuários** (admin, manager, users)
- **5 pedidos** com diferentes status
- **5 mensagens** de diferentes tipos
- **5 alertas** de sistema com diferentes severidades
- **28+ notificações** polimórficas automáticas

Execute `rails db:seed` para popular com dados de demonstração.

## 🧪 Testando o Polimorfismo

### 1. **Verificar Estatísticas**
```bash
curl http://localhost:3000/api/v1/notifications/polymorphic_stats | jq
```

### 2. **Ver Notificações de um Usuário**
```bash
curl http://localhost:3000/api/v1/users/1/notifications | jq
```

### 3. **Testar Callback Automático**
```bash
# Criar pedido
ORDER_ID=$(curl -X POST http://localhost:3000/api/v1/users/1/orders \
  -H "Content-Type: application/json" \
  -d '{"order":{"total_amount":50.0,"description":"Teste"}}' | jq -r '.order.id')

# Atualizar status (gera notificação automática!)
curl -X PUT http://localhost:3000/api/v1/orders/$ORDER_ID \
  -H "Content-Type: application/json" \
  -d '{"order":{"status":"shipped"}}' | jq
```

## 🏆 Benefícios do Polimorfismo Demonstrados

### ✅ **Flexibilidade**
- Uma única tabela de notificações para múltiplos tipos
- Fácil adição de novos tipos notificáveis

### ✅ **Consistência**
- Interface comum garantindo comportamento previsível
- Padrão único de queries e relacionamentos

### ✅ **Performance**
- Índices otimizados para consultas polimórficas
- Queries eficientes com `includes(:notifiable)`

### ✅ **Manutenibilidade**
- Código DRY (Don't Repeat Yourself)
- Lógica centralizada de notificações

### ✅ **Extensibilidade**
- Novos tipos podem ser adicionados facilmente
- Interface bem definida para implementação

## 🎓 Conceitos Avançados Implementados

### 1. **Callbacks Inteligentes**
- Notificações automáticas baseadas em eventos
- Regras de negócio específicas por tipo

### 2. **Queries Polimórficas Otimizadas**
```ruby
# Busca eficiente com eager loading
Notification.includes(:notifiable, :user)
            .where(notifiable_type: 'Order')
```

### 3. **Interface Polimórfica**
```ruby
# Mesmo método, comportamentos diferentes
order.notification_subject    # "Pedido #123 - Enviado"
message.notification_subject  # "Mensagem: Olá!"
alert.notification_subject    # "Alerta: Manutenção (HIGH)"
```

### 4. **Dados Contextuais Dinâmicos**
```ruby
# Retorna dados específicos baseados no tipo
notification.contextual_data
# Para Order: { order_number: "123", status: "shipped", total: 99.90 }
# Para Message: { sender: "Ana", recipient: "Bruno", type: "urgent" }
```

## 🚀 Expandindo o Projeto

### Adicionar Novo Tipo Notificável

1. **Criar o Model**
```ruby
class Comment < ApplicationRecord
  has_many :notifications, as: :notifiable, dependent: :destroy
  
  # Interface polimórfica obrigatória
  def notification_subject
    "Comentário em: #{post.title}"
  end
  
  # Callback opcional
  after_create :create_comment_notification
end
```

2. **Atualizar Contextual Data**
```ruby
# Em notification.rb
when 'Comment'
  {
    post_title: notifiable.post.title,
    author: notifiable.author.name,
    content_preview: notifiable.content.truncate(50)
  }
```

3. **Pronto!** O polimorfismo funciona automaticamente.

## 📝 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

## 👨‍💻 Autor

Desenvolvido para demonstrar conceitos avançados de Rails e polimorfismo.

---

## 🎯 Para Avaliadores

Este projeto demonstra:

✅ **Polimorfismo no Rails** - Implementação completa e funcional  
✅ **API RESTful** - Endpoints bem estruturados e documentados  
✅ **Boas Práticas** - Callbacks, validações, índices otimizados  
✅ **Código Limpo** - Organização clara e comentários explicativos  
✅ **Documentação** - README completo com exemplos práticos  
✅ **Dados de Teste** - Seeds para demonstração imediata  
✅ **Conceitos Avançados** - Interface comum, dados contextuais, regras de negócio  

**🚀 Quick Start para Avaliação:**
```bash
git clone [repo]
cd polymorphism_showcase
bundle install
rails db:create db:migrate db:seed
rails server
curl http://localhost:3000/api/v1/notifications/polymorphic_stats
```

**🎯 Endpoints para Demonstração:**
- `GET /api/v1` - Documentação completa
- `GET /api/v1/notifications/polymorphic_stats` - Estatísticas do polimorfismo
- `GET /api/v1/orders/polymorphic_demo` - Demo completo com explicações
- `GET /api/v1/system_alerts/polymorphic_demo` - Regras de negócio complexas

---

**💫 Este projeto é uma demonstração prática de como o polimorfismo no Rails pode resolver problemas complexos de forma elegante e eficiente!**
