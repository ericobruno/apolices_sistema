require "test_helper"

class PolicyTest < ActiveSupport::TestCase
  def setup
    @cliente = User.create!(
      nome: "João Silva",
      email: "joao@test.com",
      cpf: "12345678909",
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )

    @valid_policy = Policy.new(
      numero: "202412011234",
      cliente_id: @cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
  end

  test "should be valid with valid attributes" do
    assert @valid_policy.valid?
  end

  test "should require numero" do
    @valid_policy.numero = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:numero], "can't be blank"
  end

  test "should require numero to be unique" do
    @valid_policy.save!
    duplicate_policy = Policy.new(
      numero: "202412011234",
      cliente_id: @cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    assert_not duplicate_policy.valid?
    assert_includes duplicate_policy.errors[:numero], "has already been taken"
  end

  test "should require numero to have 12 digits" do
    @valid_policy.numero = "123456789"
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:numero], "deve ter 12 dígitos"
  end

  test "should require cliente_id" do
    @valid_policy.cliente_id = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:cliente_id], "can't be blank"
  end

  test "should require inicio_vigencia" do
    @valid_policy.inicio_vigencia = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:inicio_vigencia], "can't be blank"
  end

  test "should require fim_vigencia" do
    @valid_policy.fim_vigencia = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:fim_vigencia], "can't be blank"
  end

  test "should require status" do
    @valid_policy.status = nil
    @valid_policy.save
    assert_equal "ativa", @valid_policy.status
  end

  test "should require valor" do
    @valid_policy.valor = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:valor], "can't be blank"
  end

  test "should require valor to be greater than 0" do
    @valid_policy.valor = 0
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:valor], "must be greater than 0"
  end

  test "should require premio" do
    @valid_policy.premio = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:premio], "can't be blank"
  end

  test "should require premio to be greater than 0" do
    @valid_policy.premio = 0
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:premio], "must be greater than 0"
  end

  test "should require tipo_cobertura" do
    @valid_policy.tipo_cobertura = nil
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:tipo_cobertura], "can't be blank"
  end

  test "should belong to cliente" do
    @valid_policy.save!
    assert_equal @cliente, @valid_policy.cliente
  end

  test "should set default status to ativa on create" do
    policy = Policy.new(
      numero: "202412011235",
      cliente_id: @cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    policy.save!
    assert_equal "ativa", policy.status
  end

  test "should have correct status enum values" do
    assert_equal "ativa", Policy.statuses["ativa"]
    assert_equal "cancelada", Policy.statuses["cancelada"]
    assert_equal "vencida", Policy.statuses["vencida"]
    assert_equal "suspensa", Policy.statuses["suspensa"]
  end

  test "should have ativas scope" do
    @valid_policy.save!
    policy_cancelada = Policy.create!(
      numero: "202412011236",
      cliente_id: @cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "cancelada",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    
    ativas = Policy.ativas
    assert_includes ativas, @valid_policy
    assert_not_includes ativas, policy_cancelada
  end

  test "should have por_cliente scope" do
    @valid_policy.save!
    outro_cliente = User.create!(
      nome: "Maria Silva",
      email: "maria@test.com",
      cpf: "98765432100",
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
    policy_outro_cliente = Policy.create!(
      numero: "202412011237",
      cliente_id: outro_cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    
    policies_cliente = Policy.por_cliente(@cliente.id)
    assert_includes policies_cliente, @valid_policy
    assert_not_includes policies_cliente, policy_outro_cliente
  end

  test "should soft delete policy" do
    @valid_policy.save!
    assert @valid_policy.soft_delete
    assert @valid_policy.deleted?
    assert_equal "cancelada", @valid_policy.status
  end

  test "should restore soft deleted policy" do
    @valid_policy.save!
    @valid_policy.soft_delete
    assert @valid_policy.restore
    assert_not @valid_policy.deleted?
    assert_equal "ativa", @valid_policy.status
  end

  test "should not include soft deleted policies in default scope" do
    @valid_policy.save!
    @valid_policy.soft_delete
    
    assert_not_includes Policy.all, @valid_policy
    assert_includes Policy.with_deleted, @valid_policy
  end

  test "should validate fim_vigencia is after inicio_vigencia" do
    @valid_policy.fim_vigencia = @valid_policy.inicio_vigencia - 1.day
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:fim_vigencia], "must be after inicio_vigencia"
  end

  test "should validate fim_vigencia is not equal to inicio_vigencia" do
    @valid_policy.fim_vigencia = @valid_policy.inicio_vigencia
    assert_not @valid_policy.valid?
    assert_includes @valid_policy.errors[:fim_vigencia], "must be after inicio_vigencia"
  end
end
