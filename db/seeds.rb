# Seeds para demonstrar polimorfismo no Rails
puts "🌱 Starting data creation for polymorphism demonstration..."

# Limpar dados existentes
puts "🧹 Limpando dados existentes..."
Notification.destroy_all
SystemAlert.destroy_all
Message.destroy_all
Order.destroy_all
User.destroy_all

# Criar usuários
puts "👥 Creating users..."
users = [
  { name: "Ana Silva", email: "ana@exemplo.com", role: "admin" },
  { name: "Bruno Santos", email: "bruno@exemplo.com", role: "user" },
  { name: "Carla Oliveira", email: "carla@exemplo.com", role: "user" },
  { name: "Daniel Costa", email: "daniel@exemplo.com", role: "manager" },
  { name: "Elena Rodrigues", email: "elena@exemplo.com", role: "user" },
  { name: "Fernando Lima", email: "fernando@exemplo.com", role: "admin" }
]

created_users = users.map do |user_data|
  User.create!(user_data.merge(active: true))
end

puts "✅ #{created_users.count} users created!"

# Criar pedidos (irão gerar notificações automáticas)
puts "📦 Criando pedidos..."
orders_data = [
  { user: created_users[1], total_amount: 150.00, description: "Electronics order", status: "pending" },
  { user: created_users[2], total_amount: 75.50, description: "Technical books", status: "processing" },
  { user: created_users[4], total_amount: 299.99, description: "Office equipment", status: "shipped" },
  { user: created_users[1], total_amount: 45.20, description: "Home accessories", status: "delivered" },
  { user: created_users[2], total_amount: 189.90, description: "Clothing and shoes", status: "pending" }
]

created_orders = []
orders_data.each do |order_data|
  order = Order.new(order_data.except(:user))
  order.user = order_data[:user]
  order.order_number = "ORD#{Time.current.strftime('%Y%m%d')}#{sprintf('%04d', Order.count + 1)}"
  order.save!
  created_orders << order
end

puts "✅ #{created_orders.count} pedidos criados!"

# Atualizar alguns pedidos para gerar mais notificações
puts "🔄 Atualizando status de pedidos para demonstrar callbacks..."
created_orders[0].update!(status: "processing")
sleep(1) # Para diferentes timestamps
created_orders[0].update!(status: "shipped")
sleep(1)
created_orders[4].update!(status: "processing")

# Criar mensagens (irão gerar notificações automáticas)
puts "💬 Criando mensagens..."
messages_data = [
  {
    sender: created_users[0], # Ana (admin)
    recipient: created_users[1], # Bruno
    subject: "Bem-vindo ao sistema!",
    body: "Hello Bruno, welcome! If you have any questions, I'm here to help.",
    message_type: "system"
  },
  {
    sender: created_users[1], # Bruno
    recipient: created_users[2], # Carla
    subject: "Sobre o projeto",
    body: "Hi Carla, can we talk about the project tomorrow?",
    message_type: "personal"
  },
  {
    sender: created_users[3], # Daniel (manager)
    recipient: created_users[4], # Elena
    subject: "URGENT: Meeting cancelled",
    body: "The 3 PM meeting has been cancelled. We'll reschedule soon.",
    message_type: "urgent"
  },
  {
    sender: created_users[0], # Ana (admin)
    recipient: created_users[2], # Carla
    subject: "System update",
    body: "The system will be updated over the weekend. Details attached.",
    message_type: "announcement"
  },
  {
    sender: created_users[4], # Elena
    recipient: created_users[1], # Bruno
    subject: "Obrigada pela ajuda!",
    body: "Bruno, thank you so much for helping with the report. It turned out perfect!",
    message_type: "personal"
  }
]

created_messages = messages_data.map do |message_data|
  Message.create!(message_data)
end

puts "✅ #{created_messages.count} mensagens criadas!"

# Marcar algumas mensagens como lidas
created_messages[0].mark_as_read!
created_messages[3].mark_as_read!

# Criar alertas do sistema (irão gerar notificações automáticas baseadas em regras)
puts "🚨 Criando alertas do sistema..."
system_alerts_data = [
  {
    title: "Scheduled Maintenance",
    description: "The system will be unavailable for maintenance on Saturday from 2 AM to 6 AM.",
    severity: "medium",
    category: "maintenance",
    auto_resolve: true
  },
  {
    title: "Critical Security Update",
    description: "A critical vulnerability was discovered and fixed. Please update immediately.",
    severity: "critical",
    category: "security",
    auto_resolve: false
  },
  {
    title: "Performance Degradada",
    description: "We detected system slowness. Our team is investigating.",
    severity: "high",
    category: "performance",
    auto_resolve: true
  },
  {
    title: "New Feature Available",
    description: "We implemented advanced reports. Check the reports section.",
    severity: "low",
    category: "update",
    auto_resolve: false
  },
  {
    title: "Backup Completado",
    description: "Automatic backup completed successfully at 03:00.",
    severity: "low",
    category: "system",
    auto_resolve: true
  }
]

created_alerts = system_alerts_data.map do |alert_data|
  SystemAlert.create!(alert_data)
end

puts "✅ #{created_alerts.count} alertas do sistema criados!"

# Resolver alguns alertas
created_alerts[0].resolve! # Manutenção
created_alerts[4].resolve! # Backup

# Criar algumas notificações manuais para demonstração adicional
puts "📧 Creating manual notifications for demonstration..."
manual_notifications = [
  {
    user: created_users[1],
    notifiable: created_orders[0],
    title: "Manual Order Notification",
    content: "This is a manually created notification to demonstrate polymorphism.",
    notification_type: "info"
  },
  {
    user: created_users[2],
    notifiable: created_messages[1],
    title: "Manual Message Notification",
    content: "Demonstrates how we can create polymorphic notifications programmatically.",
    notification_type: "success"
  }
]

manual_notifications.each do |notification_data|
  Notification.create!(notification_data)
end

# Marcar algumas notificações como lidas para variedade
puts "📖 Marking some notifications as read..."
Notification.limit(5).each(&:mark_as_read!)

# Estatísticas finais
puts "\n📊 Created data statistics:"
puts "👥 Users: #{User.count}"
puts "📦 Pedidos: #{Order.count}"
puts "💬 Mensagens: #{Message.count}"
puts "🚨 Alertas do Sistema: #{SystemAlert.count}"
puts "📧 Notifications: #{Notification.count}"

puts "\n🎯 Polymorphism Statistics:"
puts "📧 Notifications by polymorphic type:"
Notification.group(:notifiable_type).count.each do |type, count|
  puts "   - #{type}: #{count}"
end

puts "\n📖 Notification status:"
puts "   - Lidas: #{Notification.read.count}"
puts "   - Unread: #{Notification.unread.count}"

puts "\n📈 Notification types:"
Notification.group(:notification_type).count.each do |type, count|
  puts "   - #{type}: #{count}"
end

puts "\n🎉 Seeds criados com sucesso!"
puts "🔗 Acesse a API em: http://localhost:3000/api/v1"
puts "📚 Complete documentation at: http://localhost:3000"

# Criar um arquivo de exemplo para testar a API
puts "\n📝 Gerando arquivo de exemplo para testes..."
api_examples = {
  "Polymorphism Showcase API - Exemplos de Uso" => {
    base_url: "http://localhost:3000",
    documentation: "http://localhost:3000/api/v1",
    examples: {
      "1. View polymorphic statistics" => "GET /api/v1/notifications/polymorphic_stats",
      "2. Demo completo de pedidos" => "GET /api/v1/orders/polymorphic_demo",
      "3. Demo completo de mensagens" => "GET /api/v1/messages/polymorphic_demo",
      "4. Demo completo de alertas" => "GET /api/v1/system_alerts/polymorphic_demo",
      "5. View user notifications" => "GET /api/v1/users/1/notifications",
      "6. Criar novo pedido" => "POST /api/v1/users/2/orders",
      "7. Atualizar status do pedido" => "PUT /api/v1/orders/1",
      "8. View critical alerts" => "GET /api/v1/system_alerts/critical"
    },
    sample_users: User.limit(3).map { |u| { id: u.id, name: u.name, email: u.email, role: u.role } }
  }
}

File.write(Rails.root.join('API_EXAMPLES.json'), JSON.pretty_generate(api_examples))
puts "✅ Arquivo API_EXAMPLES.json criado na raiz do projeto!"
