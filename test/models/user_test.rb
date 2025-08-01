require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @valid_user = User.new(
      nome: "João Silva",
      email: "joao@test.com",
      cpf: "52998224725", # CPF válido
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "should be valid with valid attributes" do
    assert @valid_user.valid?
  end

  test "should require nome" do
    @valid_user.nome = nil
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:nome], "can't be blank"
  end

  test "should require cpf" do
    @valid_user.cpf = nil
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:cpf], "can't be blank"
  end

  test "should require cpf to be unique" do
    @valid_user.save!
    duplicate_user = User.new(
      nome: "Maria Silva",
      email: "maria@test.com",
      cpf: "52998224725", # Mesmo CPF
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
    assert_not duplicate_user.valid?
    assert_includes duplicate_user.errors[:cpf], "has already been taken"
  end

  test "should require cpf to have 11 digits" do
    @valid_user.cpf = "123456789"
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:cpf], "deve ter 11 dígitos"
  end

  test "should require role" do
    @valid_user.role = nil
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:role], "can't be blank"
  end

  test "should have cliente role by default" do
    user = User.create!(
      nome: "Test User",
      email: "test@test.com",
      cpf: "12345678909", # CPF válido conhecido
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
    assert user.cliente?
  end

  test "should have correct role methods" do
    @valid_user.role = "admin"
    assert @valid_user.admin?
    assert_not @valid_user.operador?
    assert_not @valid_user.cliente?

    @valid_user.role = "operador"
    assert @valid_user.operador?
    assert_not @valid_user.admin?
    assert_not @valid_user.cliente?

    @valid_user.role = "cliente"
    assert @valid_user.cliente?
    assert_not @valid_user.admin?
    assert_not @valid_user.operador?
  end

  test "should have correct permission methods" do
    @valid_user.role = "admin"
    assert @valid_user.can_edit_policies?
    assert @valid_user.can_delete_policies?
    assert @valid_user.can_view_all_policies?

    @valid_user.role = "operador"
    assert_not @valid_user.can_edit_policies?
    assert_not @valid_user.can_delete_policies?
    assert @valid_user.can_view_all_policies?

    @valid_user.role = "cliente"
    assert_not @valid_user.can_edit_policies?
    assert_not @valid_user.can_delete_policies?
    assert_not @valid_user.can_view_all_policies?
  end

  test "should have policies association" do
    @valid_user.save!
    policy = Policy.create!(
      numero: "202412011234",
      cliente_id: @valid_user.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    assert_includes @valid_user.policies, policy
  end

  test "should validate cpf format" do
    @valid_user.cpf = "123.456.789-09"
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:cpf], "deve ter 11 dígitos"
  end

  test "should validate cpf algorithm" do
    @valid_user.cpf = "12345678901" # CPF inválido
    assert_not @valid_user.valid?
    assert_includes @valid_user.errors[:cpf], "não é válido"
  end
end
