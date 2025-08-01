require "test_helper"

class PolicyWorkflowTest < ActionDispatch::IntegrationTest
  def setup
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
      nome: "Cliente User",
      email: "cliente@test.com",
      role: "cliente"
    )
  end

  test "complete policy lifecycle as admin" do
    # Usar login_as em vez de sign_in para testes de integração
    login_as @admin
    
    # 1. Create policy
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
    
    policy = Policy.last
    assert_redirected_to policy_path(policy)
    
    # 2. View policy
    get policy_path(policy)
    assert_response :success
    assert_includes response.body, policy.numero
    
    # 3. Edit policy
    patch policy_path(policy), params: {
      policy: {
        valor: 75000.0,
        premio: 3750.0
      }
    }
    assert_redirected_to policy_path(policy)
    policy.reload
    assert_equal 75000.0, policy.valor
    
    # 4. Delete policy (soft delete)
    # Soft delete não diminui a contagem total, apenas marca como deletado
    assert_no_difference('Policy.with_deleted.count') do
      delete policy_path(policy)
    end
    assert_redirected_to policies_path
    policy.reload
    assert policy.deleted?
    assert_equal "cancelada", policy.status
  end

  test "operador can create and view but not edit or delete" do
    login_as @operador
    
    # 1. Create policy
    assert_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 60000.0,
          premio: 3000.0,
          tipo_cobertura: "Seguro Vida"
        },
        selected_client_id: @cliente.id
      }
    end
    
    policy = Policy.last
    assert_redirected_to policy_path(policy)
    
    # 2. View policy
    get policy_path(policy)
    assert_response :success
    
    # 3. Try to edit (should fail)
    patch policy_path(policy), params: {
      policy: {
        valor: 80000.0
      }
    }
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
    
    # 4. Try to delete (should fail)
    delete policy_path(policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para excluir apólices.", flash[:alert]
  end

  test "cliente can only view own policies" do
    # Create policy for this client
    policy = Policy.create!(
      numero: "202412011234",
      cliente_id: @cliente.id,
      inicio_vigencia: Date.current,
      fim_vigencia: Date.current + 1.year,
      status: "ativa",
      valor: 50000.0,
      premio: 2500.0,
      tipo_cobertura: "Seguro Auto"
    )
    
    # Sign in as cliente
    login_as @cliente
    
    # Should be able to view own policy
    get policy_path(policy)
    assert_response :success
    assert_includes response.body, policy.numero
    
    # Should not be able to edit own policy
    patch policy_path(policy), params: {
      policy: {
        valor: 75000.0
      }
    }
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para editar apólices.", flash[:alert]
    
    # Should not be able to delete own policy
    delete policy_path(policy)
    assert_redirected_to policies_path
    assert_equal "Você não tem permissão para excluir apólices.", flash[:alert]
  end

  test "policy number generation is unique" do
    login_as @admin
    
    # Create first policy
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
    
    first_policy = Policy.last
    first_number = first_policy.numero
    
    # Create second policy
    assert_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 60000.0,
          premio: 3000.0,
          tipo_cobertura: "Seguro Vida"
        },
        selected_client_id: @cliente.id
      }
    end
    
    second_policy = Policy.last
    second_number = second_policy.numero
    
    # Numbers should be different
    assert_not_equal first_number, second_number
    assert first_number.present?
    assert second_number.present?
  end

  test "client search functionality" do
    login_as @admin
    
    # Search for existing client
    get search_clients_policies_path, params: { q: @cliente.nome }
    assert_response :success
    
    # Should return JSON with client info
    json_response = JSON.parse(response.body)
    assert_includes json_response.map { |c| c['nome'] }, @cliente.nome
  end

  test "policy creation with new client" do
    login_as @admin
    
    # Create policy with new client data
    assert_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current + 1.year,
          status: "ativa",
          valor: 70000.0,
          premio: 3500.0,
          tipo_cobertura: "Seguro Residencial"
        },
        new_client: {
          nome: "Novo Cliente",
          email: "novo@cliente.com",
          cpf: generate_unique_cpf,
          role: "cliente"
        }
      }
    end
    
    policy = Policy.last
    assert_redirected_to policy_path(policy)
    
    # Verify client was created
    new_client = User.find_by(email: "novo@cliente.com")
    assert_not_nil new_client
    assert_equal policy.cliente_id, new_client.id
  end

  test "validation errors in policy creation" do
    login_as @admin
    
    # Try to create policy with invalid data
    assert_no_difference('Policy.count') do
      post policies_path, params: {
        policy: {
          inicio_vigencia: Date.current,
          fim_vigencia: Date.current - 1.day, # Invalid: end before start
          status: "ativa",
          valor: -1000.0, # Invalid: negative value
          premio: 500.0,
          tipo_cobertura: ""
        },
        selected_client_id: @cliente.id
      }
    end
    
    # Should not redirect (stay on form)
    assert_response :unprocessable_entity
  end

  test "cria cliente novo ao criar apolice e busca imediatamente" do
    admin = create_test_user(role: "admin")
    login_as admin

    # Dados do novo cliente
    novo_nome = "Cliente Integração"
    novo_email = "cliente_integ_#{SecureRandom.hex(4)}@test.com"
    novo_cpf = "#{rand(100_000_000..999_999_999)}11" # 11 dígitos

    # Cria apólice com novo cliente
    assert_difference('User.count') do
      assert_difference('Policy.count') do
        post policies_path, params: {
          policy: {
            inicio_vigencia: Date.current,
            fim_vigencia: Date.current + 1.year,
            status: "ativa",
            valor: 10000.0,
            premio: 500.0,
            tipo_cobertura: "Seguro Teste"
          },
          new_client: {
            nome: novo_nome,
            email: novo_email,
            cpf: novo_cpf
          }
        }
      end
    end
    cliente = User.find_by(email: novo_email)
    assert_not_nil cliente
    # Busca cliente imediatamente após criação
    get search_clients_policies_path, params: { term: novo_nome }
    assert_response :success
    json = JSON.parse(response.body)
    assert json.any? { |c| c["email"] == novo_email }
  end
end 