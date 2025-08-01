# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Criando usuários..."

# Criar usuários de teste
admin = User.create!(
  email: 'admin@sistema.com',
  password: '123456',
  password_confirmation: '123456',
  nome: 'Administrador Sistema',
  cpf: '12345678901',
  role: 'admin'
)

operador = User.create!(
  email: 'operador@sistema.com',
  password: '123456',
  password_confirmation: '123456',
  nome: 'Operador Sistema',
  cpf: '12345678902',
  role: 'operador'
)

cliente1 = User.create!(
  email: 'cliente1@sistema.com',
  password: '123456',
  password_confirmation: '123456',
  nome: 'João Silva',
  cpf: '12345678903',
  role: 'cliente'
)

cliente2 = User.create!(
  email: 'cliente2@sistema.com',
  password: '123456',
  password_confirmation: '123456',
  nome: 'Maria Santos',
  cpf: '12345678904',
  role: 'cliente'
)

cliente3 = User.create!(
  email: 'cliente3@sistema.com',
  password: '123456',
  password_confirmation: '123456',
  nome: 'Pedro Oliveira',
  cpf: '12345678905',
  role: 'cliente'
)

puts "Criando apólices..."

# Criar apólices de teste
Policy.create!(
  numero: '123456789012',
  cliente_id: cliente1.id,
  inicio_vigencia: Date.current,
  fim_vigencia: Date.current + 1.year,
  status: 'ativa',
  valor: 50000.00,
  premio: 2500.00,
  tipo_cobertura: 'Seguro Auto'
)

Policy.create!(
  numero: '123456789013',
  cliente_id: cliente1.id,
  inicio_vigencia: Date.current - 6.months,
  fim_vigencia: Date.current + 6.months,
  status: 'ativa',
  valor: 100000.00,
  premio: 3000.00,
  tipo_cobertura: 'Seguro Residencial'
)

Policy.create!(
  numero: '123456789014',
  cliente_id: cliente2.id,
  inicio_vigencia: Date.current - 1.month,
  fim_vigencia: Date.current + 11.months,
  status: 'ativa',
  valor: 75000.00,
  premio: 1800.00,
  tipo_cobertura: 'Seguro Auto'
)

Policy.create!(
  numero: '123456789015',
  cliente_id: cliente2.id,
  inicio_vigencia: Date.current - 1.year,
  fim_vigencia: Date.current - 1.month,
  status: 'vencida',
  valor: 30000.00,
  premio: 1200.00,
  tipo_cobertura: 'Seguro Vida'
)

Policy.create!(
  numero: '123456789016',
  cliente_id: cliente3.id,
  inicio_vigencia: Date.current,
  fim_vigencia: Date.current + 2.years,
  status: 'ativa',
  valor: 200000.00,
  premio: 5000.00,
  tipo_cobertura: 'Seguro Empresarial'
)

Policy.create!(
  numero: '123456789017',
  cliente_id: cliente3.id,
  inicio_vigencia: Date.current - 2.months,
  fim_vigencia: Date.current + 10.months,
  status: 'suspensa',
  valor: 150000.00,
  premio: 4000.00,
  tipo_cobertura: 'Seguro Residencial'
)

puts "Dados de seed criados com sucesso!"
puts ""
puts "Usuários criados:"
puts "Admin: admin@sistema.com / 123456"
puts "Operador: operador@sistema.com / 123456"
puts "Cliente 1: cliente1@sistema.com / 123456"
puts "Cliente 2: cliente2@sistema.com / 123456"
puts "Cliente 3: cliente3@sistema.com / 123456"
puts ""
puts "Apólices criadas: 6 apólices distribuídas entre os clientes"
