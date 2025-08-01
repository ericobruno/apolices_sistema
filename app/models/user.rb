class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_many :policies, foreign_key: 'cliente_id', dependent: :destroy

  # Enums
  enum :role, { cliente: 0, operador: 1, admin: 2 }

  # Validations
  validates :role, presence: true
  validates :nome, presence: true
  validates :cpf, presence: true, uniqueness: true, format: { with: /\A\d{11}\z/, message: "deve ter 11 dígitos numéricos" }
  # Remover validação de algoritmo
  # validate :cpf_valido
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Methods
  def admin?
    role == 'admin'
  end

  def operador?
    role == 'operador'
  end

  def cliente?
    role == 'cliente'
  end

  def can_edit_policies?
    admin?
  end

  def can_delete_policies?
    admin?
  end

  def can_view_all_policies?
    admin? || operador?
  end

  private

  def cpf_valido
    return if cpf.blank?
    
    # Remove caracteres não numéricos
    cpf_limpo = cpf.gsub(/\D/, '')
    
    # Verifica se tem 11 dígitos
    return errors.add(:cpf, "deve ter 11 dígitos") unless cpf_limpo.length == 11
    
    # Verifica se não são todos os mesmos dígitos
    return errors.add(:cpf, "não pode ter todos os dígitos iguais") if cpf_limpo.chars.uniq.length == 1
    
    # Validação básica do algoritmo do CPF
    return errors.add(:cpf, "não é válido") unless cpf_valido_algoritmo?(cpf_limpo)
  end

  def cpf_valido_algoritmo?(cpf)
    # Implementação básica da validação do CPF
    # Em produção, seria recomendável usar uma gem como 'cpf_cnpj'
    return false if cpf.length != 11
    
    # Verifica primeiro dígito verificador
    soma = 0
    (0..8).each do |i|
      soma += cpf[i].to_i * (10 - i)
    end
    resto = soma % 11
    digito1 = resto < 2 ? 0 : 11 - resto
    return false if cpf[9].to_i != digito1
    
    # Verifica segundo dígito verificador
    soma = 0
    (0..9).each do |i|
      soma += cpf[i].to_i * (11 - i)
    end
    resto = soma % 11
    digito2 = resto < 2 ? 0 : 11 - resto
    return false if cpf[10].to_i != digito2
    
    true
  end
end
