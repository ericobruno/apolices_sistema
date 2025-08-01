class CpfGenerator
  def self.generate
    # Gera 9 dígitos aleatórios
    digits = Array.new(9) { rand(10) }
    
    # Calcula primeiro dígito verificador
    sum = digits.each_with_index.sum { |digit, index| digit * (10 - index) }
    remainder = sum % 11
    first_digit = remainder < 2 ? 0 : 11 - remainder
    digits << first_digit
    
    # Calcula segundo dígito verificador
    sum = digits.each_with_index.sum { |digit, index| digit * (11 - index) }
    remainder = sum % 11
    second_digit = remainder < 2 ? 0 : 11 - remainder
    digits << second_digit
    
    # Retorna CPF como string
    digits.join
  end
  
  def self.valid?(cpf)
    return false if cpf.nil? || cpf.length != 11
    
    # Remove caracteres não numéricos
    cpf_limpo = cpf.gsub(/\D/, '')
    return false if cpf_limpo.length != 11
    
    # Verifica se não são todos os mesmos dígitos
    return false if cpf_limpo.chars.uniq.length == 1
    
    # Validação do algoritmo
    digits = cpf_limpo.chars.map(&:to_i)
    
    # Verifica primeiro dígito verificador
    sum = digits[0..8].each_with_index.sum { |digit, index| digit * (10 - index) }
    remainder = sum % 11
    first_digit = remainder < 2 ? 0 : 11 - remainder
    return false if digits[9] != first_digit
    
    # Verifica segundo dígito verificador
    sum = digits[0..9].each_with_index.sum { |digit, index| digit * (11 - index) }
    remainder = sum % 11
    second_digit = remainder < 2 ? 0 : 11 - remainder
    return false if digits[10] != second_digit
    
    true
  end
end 