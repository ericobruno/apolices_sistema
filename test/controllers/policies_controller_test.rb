require "test_helper"

class PoliciesControllerTest < ActionDispatch::IntegrationTest
  def setup
    # Limpar dados existentes
    User.destroy_all
    Policy.destroy_all
    
    @admin = create_test_user(
      nome: "Admin User",
      email: "admin@test.com",
      role: "admin"
    )
    
    @operador = create_test_user(
      nome: "Operador User",
      email: "operador@test.com",
      role: "operador"
    )
    
    @cliente = create_test_user(
      nome: "Cliente Teste",
      email: "cliente@test.com",
      role: "cliente"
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

  # Testes de autenticação
  test "should redirect to login when not authenticated" do
    get policies_path
    assert_redirected_to new_user_session_path
  end

  test "should be able to sign in admin" do
    login_as @admin
    assert @admin.persisted?
    assert @admin.valid?
  end

  # Testes de INDEX - Permissões de visualização
  test "admin should see all policies" do
    login_as @admin
    get policies_path
    assert_response :success
    assert_includes response.body, @policy.numero
  end

  test "operador should see all policies" do
    login_as @operador
    get policies_path
    assert_response :success
    assert_includes response.body, @policy.numero
  end

  test "cliente should see only own policies" do
    login_as @cliente
    get policies_path
    assert_response :success
    assert_includes response.body, @policy.numero
    
    # Criar apólice de outro cliente
    outro_cliente = create_test_user(
      nome: "Outro Cliente",
      email: "outro@test.com",
      role: "cliente"
    )
    policy_outro = Policy.create!(
      numero: "202412011235",
      cliente_id: outro_cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    
    get policies_path
    assert_response :success
    assert_includes response.body, @policy.numero
    assert_not_includes response.body, policy_outro.numero
  end

  # Testes de SHOW - Permissões de visualização
  test "admin should see any policy" do
    login_as @admin
    get policy_path(@policy)
    assert_response :success
  end

  test "operador should see any policy" do
    login_as @operador
    get policy_path(@policy)
    assert_response :success
  end

  test "cliente should see own policy" do
    login_as @cliente
    get policy_path(@policy)
    assert_response :success
  end

  test "cliente should not see other client policy" do
    outro_cliente = create_test_user(
      nome: "Outro Cliente",
      email: "outro@test.com",
      role: "cliente"
    )
    policy_outro = Policy.create!(
      numero: "202412011235",
      cliente_id: outro_cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    
    login_as @cliente
    get policy_path(policy_outro)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para visualizar esta apólice.", flash[:alert]
  end

  # Testes de NEW - Permissões de criação
  test "admin should access new policy form" do
    login_as @admin
    get new_policy_path
    assert_response :success
  end

  test "operador should access new policy form" do
    login_as @operador
    get new_policy_path
    assert_response :success
  end

  test "cliente should not access new policy form" do
    login_as @cliente
    get new_policy_path
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para criar apólices.", flash[:alert]
  end

  # Testes de CREATE - Permissões de criação
  test "admin should create policy with existing client" do
    login_as @admin
    assert_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 50000.0,
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        },
        selected_client_id: @cliente.id
      }
    end
    assert_redirected_to policy_path(Policy.last)
  end

  test "operador should create policy with existing client" do
    login_as @operador
    assert_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 50000.0,
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        },
        selected_client_id: @cliente.id
      }
    end
    assert_redirected_to policy_path(Policy.last)
  end

  test "cliente should not create policy" do
    login_as @cliente
    assert_no_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 50000.0,
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        },
        selected_client_id: @cliente.id
      }
    end
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para criar apólices.", flash[:alert]
  end

  test "should create policy with new client" do
    login_as @admin
    assert_difference(['Policy.count', 'User.count']) do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 50000.0,
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        },
        new_client: {
          nome: "Novo Cliente",
          email: "novo@test.com",
          cpf: CpfGenerator.generate,
          telefone: "(11) 99999-9999"
        }
      }
    end
    assert_redirected_to policy_path(Policy.last)
  end

  # Testes de EDIT - Permissões de edição
  test "admin should access edit policy form" do
    login_as @admin
    get edit_policy_path(@policy)
    assert_response :success
  end

  test "operador should not access edit policy form" do
    login_as @operador
    get edit_policy_path(@policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
  end

  test "cliente should not access edit policy form" do
    login_as @cliente
    get edit_policy_path(@policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
  end

  # Testes de UPDATE - Permissões de edição
  test "admin should update policy" do
    login_as @admin
    patch policy_path(@policy), params: {
      policy: {
        valor: 75000.0,
        premio: 3750.0
      }
    }
    assert_redirected_to policy_path(@policy)
    @policy.reload
    assert_equal 75000.0, @policy.valor
  end

  test "operador should not update policy" do
    login_as @operador
    patch policy_path(@policy), params: {
      policy: {
        valor: 75000.0
      }
    }
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
  end

  test "cliente should not update policy" do
    login_as @cliente
    patch policy_path(@policy), params: {
      policy: {
        valor: 75000.0
      }
    }
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
  end

  # Testes de DELETE - Permissões de exclusão
  test "admin should delete policy" do
    login_as @admin
    # Soft delete não diminui a contagem total, apenas marca como deletado
    assert_no_difference('Policy.with_deleted.count') do
      delete policy_path(@policy)
    end
    assert_redirected_to policies_path
    @policy.reload
    assert @policy.deleted?
    assert_equal "cancelada", @policy.status
  end

  test "operador should not delete policy" do
    login_as @operador
    delete policy_path(@policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para excluir apólices.", flash[:alert]
  end

  test "cliente should not delete policy" do
    login_as @cliente
    delete policy_path(@policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para excluir apólices.", flash[:alert]
  end

  # Testes de busca de clientes
  test "should search clients without authentication" do
    get search_clients_policies_path, params: { term: "Cliente" }
    assert_response :redirect
  end

  test "should search clients with authentication" do
    login_as @admin
    get search_clients_policies_path, params: { term: "Cliente" }
    assert_response :success
    assert_equal "application/json", response.media_type
    
    json_response = JSON.parse(response.body)
    assert_kind_of Array, json_response
    assert json_response.length > 0
    assert_equal @cliente.id, json_response.first["id"]
  end

  test "should return empty array for empty search term" do
    login_as @admin
    get search_clients_policies_path, params: { term: "" }
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal [], json_response
  end

  # Testes de validação
  test "should not create policy without client" do
    login_as @admin
    assert_no_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 50000.0,
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        }
      }
    end
    assert_response :unprocessable_entity
  end

  test "should not create policy with invalid data" do
    login_as @admin
    assert_no_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current - 1.day, # Data inválida
          status: "ativa",
          valor: -100, # Valor inválido
          premio: 2500.0,
          tipo_cobertura: "Seguro Auto"
        },
        selected_client_id: @cliente.id
      }
    end
    assert_response :unprocessable_entity
  end

  # Testes de erro
  test "should handle policy not found" do
    login_as @admin
    get policy_path(999999)
    assert_redirected_to policies_path
    assert_equal "Apólice não encontrada.", flash[:alert]
  end
end
