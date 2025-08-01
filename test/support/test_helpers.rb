module TestHelpers
  def generate_unique_cpf
    loop do
      cpf = CpfGenerator.generate
      break cpf unless User.exists?(cpf: cpf)
    end
  end
  
  def create_test_user(attributes = {})
    # Criar usuário através do sistema de registro do Devise
    # Isso garante que o usuário seja criado corretamente pelo Devise
    user_data = {
      nome: "Test User #{SecureRandom.hex(4)}",
      email: "test#{SecureRandom.hex(4)}@example.com",
      cpf: generate_unique_cpf,
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    }.merge(attributes)
    
    # Criar usuário usando o método do Devise
    user = User.new(user_data)
    user.save!
    user
  end
  
  # Método para simular login em testes de integração
  def login_as(user, password: 'password123')
    post user_session_path, params: {
      user: {
        email: user.email,
        password: password
      }
    }
    follow_redirect! if response.redirect?
  end
end 