require "application_system_test_case"

class PoliciesTest < ApplicationSystemTestCase
  def login_as_ui(user, password: 'password123')
    visit new_user_session_path
    fill_in 'Email', with: user.email
    fill_in 'Senha', with: password
    click_button 'Entrar'
  end

  def setup
    @admin = User.create!(
      nome: "Admin User",
      email: "admin@test.com",
      cpf: "12345678909",
      role: "admin",
      password: "password123",
      password_confirmation: "password123"
    )
    
    @operador = User.create!(
      nome: "Operador User",
      email: "operador@test.com",
      cpf: "98765432100",
      role: "operador",
      password: "password123",
      password_confirmation: "password123"
    )
    
    @cliente = User.create!(
      nome: "Cliente User",
      email: "cliente@test.com",
      cpf: "11122233344",
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )

    @policy = Policy.create!(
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

  test "admin can view all policies" do
    login_as_ui @admin
    visit policies_path
    
    assert_text @policy.numero
    assert_text @cliente.nome
    assert_text "R$ 50.000,00"
  end

  test "operador can view all policies" do
    login_as_ui @operador
    visit policies_path
    
    assert_text @policy.numero
    assert_text @cliente.nome
    assert_text "R$ 50.000,00"
  end

  test "cliente can view only own policies" do
    # Criar apólice de outro cliente
    outro_cliente = User.create!(
      nome: "Outro Cliente",
      email: "outro@test.com",
      cpf: "22233344455",
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
    policy_outro = Policy.create!(
      numero: "202412011235",
      cliente_id: outro_cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 75000.0,
      premio: 3750.0,
      tipo_cobertura: "Seguro Residencial"
    )

    login_as_ui @cliente
    visit policies_path
    
    assert_text @policy.numero
    assert_text "R$ 50.000,00"
    assert_no_text policy_outro.numero
    assert_no_text "R$ 75.000,00"
  end

  test "admin can create new policy with existing client" do
    login_as_ui @admin
    visit policies_path
    click_link "Nova Apólice"
    
    fill_in "Início de Vigência", with: Date.current.strftime("%Y-%m-%d")
    fill_in "Fim de Vigência", with: (Date.current + 1.year).strftime("%Y-%m-%d")
    select "Ativa", from: "Status"
    fill_in "Valor", with: "75000"
    fill_in "Prêmio", with: "3750"
    fill_in "Tipo de Cobertura", with: "Seguro Residencial"
    
    # Selecionar cliente existente
    fill_in "Buscar cliente", with: @cliente.nome
    find(".client-option", text: @cliente.nome).click
    
    click_button "Criar Apólice"
    
    assert_text "Apólice criada com sucesso"
    assert_text "R$ 75.000,00"
  end

  test "operador can create new policy" do
    login_as_ui @operador
    visit policies_path
    click_link "Nova Apólice"
    
    fill_in "Início de Vigência", with: Date.current.strftime("%Y-%m-%d")
    fill_in "Fim de Vigência", with: (Date.current + 1.year).strftime("%Y-%m-%d")
    select "Ativa", from: "Status"
    fill_in "Valor", with: "60000"
    fill_in "Prêmio", with: "3000"
    fill_in "Tipo de Cobertura", with: "Seguro Vida"
    
    # Selecionar cliente existente
    fill_in "Buscar cliente", with: @cliente.nome
    find(".client-option", text: @cliente.nome).click
    
    click_button "Criar Apólice"
    
    assert_text "Apólice criada com sucesso"
    assert_text "R$ 60.000,00"
  end

  test "cliente cannot create new policy" do
    login_as_ui @cliente
    visit policies_path
    
    assert_no_link "Nova Apólice"
    
    # Tentar acessar diretamente
    visit new_policy_path
    assert_text "Você não tem permissão para realizar esta ação"
  end

  test "admin can edit policy" do
    login_as_ui @admin
    visit policies_path
    click_link @policy.numero
    
    click_link "Editar"
    
    fill_in "Valor", with: "85000"
    fill_in "Prêmio", with: "4250"
    
    click_button "Atualizar Apólice"
    
    assert_text "Apólice atualizada com sucesso"
    assert_text "R$ 85.000,00"
  end

  test "operador cannot edit policy" do
    login_as_ui @operador
    visit policies_path
    click_link @policy.numero
    
    assert_no_link "Editar"
    
    # Tentar acessar diretamente
    visit edit_policy_path(@policy)
    assert_text "Você não tem permissão para editar apólices"
  end

  test "cliente cannot edit policy" do
    login_as_ui @cliente
    visit policies_path
    click_link @policy.numero
    
    assert_no_link "Editar"
    
    # Tentar acessar diretamente
    visit edit_policy_path(@policy)
    assert_text "Você não tem permissão para realizar esta ação"
  end

  test "admin can delete policy" do
    login_as_ui @admin
    visit policies_path
    click_link @policy.numero
    
    click_button "Excluir"
    
    # Confirmar exclusão
    page.driver.browser.switch_to.alert.accept
    
    assert_text "Apólice excluída com sucesso"
    assert_no_text @policy.numero
  end

  test "operador cannot delete policy" do
    login_as_ui @operador
    visit policies_path
    click_link @policy.numero
    
    assert_no_button "Excluir"
  end

  test "cliente cannot delete policy" do
    login_as_ui @cliente
    visit policies_path
    click_link @policy.numero
    
    assert_no_button "Excluir"
  end

  test "admin can view policy details" do
    login_as_ui @admin
    visit policies_path
    click_link @policy.numero
    
    assert_text @policy.numero
    assert_text @cliente.nome
    assert_text "R$ 50.000,00"
    assert_text "R$ 2.500,00"
    assert_text "Seguro Auto"
    assert_text "Ativa"
  end

  test "cliente can view own policy details" do
    login_as_ui @cliente
    visit policies_path
    click_link @policy.numero
    
    assert_text @policy.numero
    assert_text "R$ 50.000,00"
    assert_text "R$ 2.500,00"
    assert_text "Seguro Auto"
  end

  test "cliente cannot view other client policy" do
    outro_cliente = User.create!(
      nome: "Outro Cliente",
      email: "outro@test.com",
      cpf: "22233344455",
      role: "cliente",
      password: "password123",
      password_confirmation: "password123"
    )
    policy_outro = Policy.create!(
      numero: "202412011235",
      cliente_id: outro_cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 75000.0,
      premio: 3750.0,
      tipo_cobertura: "Seguro Residencial"
    )

    login_as_ui @cliente
    visit policy_path(policy_outro)
    
    assert_text "Você não tem permissão para visualizar esta apólice"
  end

  test "search functionality works for admin" do
    login_as_ui @admin
    visit policies_path
    
    fill_in "Buscar apólices", with: @policy.numero
    click_button "Buscar"
    
    assert_text @policy.numero
    assert_text @cliente.nome
  end

  test "policy creation with new client" do
    login_as_ui @admin
    visit new_policy_path
    
    fill_in "Início de Vigência", with: Date.current.strftime("%Y-%m-%d")
    fill_in "Fim de Vigência", with: (Date.current + 1.year).strftime("%Y-%m-%d")
    select "Ativa", from: "Status"
    fill_in "Valor", with: "100000"
    fill_in "Prêmio", with: "5000"
    fill_in "Tipo de Cobertura", with: "Seguro Empresarial"
    
    # Criar novo cliente
    click_link "Criar novo cliente"
    
    fill_in "Nome", with: "Novo Cliente"
    fill_in "Email", with: "novo@test.com"
    fill_in "CPF", with: "12345678901"
    fill_in "Telefone", with: "(11) 99999-9999"
    
    click_button "Criar Apólice"
    
    assert_text "Apólice criada com sucesso"
    assert_text "R$ 100.000,00"
  end

  test "validation errors are displayed" do
    login_as_ui @admin
    visit new_policy_path
    
    # Tentar criar sem preencher campos obrigatórios
    click_button "Criar Apólice"
    
    assert_text "É necessário selecionar um cliente existente ou criar um novo"
  end
end 