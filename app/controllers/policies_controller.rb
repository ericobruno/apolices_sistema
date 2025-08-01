class PoliciesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_policy, only: [:show, :edit, :update, :destroy]

  def index
    @policies = if current_user.can_view_all_policies?
                  Policy.all.order(created_at: :desc)
                else
                  current_user.policies.order(created_at: :desc)
                end
  end

  def show
    unless can_view_policy?(@policy)
      redirect_to policies_path, alert: 'Você não tem permissão para visualizar esta apólice.'
      return
    end
  end

  def new
    unless current_user.admin? || current_user.operador?
      redirect_to policies_path, alert: 'Você não tem permissão para criar apólices.'
      return
    end
    @policy = Policy.new
  end

  def create
    unless current_user.admin? || current_user.operador?
      redirect_to policies_path, alert: 'Você não tem permissão para criar apólices.'
      return
    end
    
    @policy = Policy.new(policy_params)
    
    # Generate automatic policy number ONLY at save time
    @policy.numero = generate_unique_policy_number
    
    # Handle client selection or creation
    if params[:selected_client_id].present?
      @policy.cliente_id = params[:selected_client_id]
    elsif params[:new_client].present?
      begin
        client = create_or_find_client(params[:new_client])
        @policy.cliente_id = client.id
      rescue => e
        Rails.logger.error "Erro ao criar/encontrar cliente: #{e.message}"
        @policy.errors.add(:base, "Erro ao processar dados do cliente: #{e.message}")
        render :new, status: :unprocessable_entity
        return
      end
    else
      @policy.errors.add(:base, "É necessário selecionar um cliente existente ou criar um novo")
      render :new, status: :unprocessable_entity
      return
    end
    
    if @policy.save
      redirect_to @policy, notice: 'Apólice criada com sucesso.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    unless current_user.can_edit_policies?
      redirect_to policies_path, alert: 'Você não tem permissão para editar apólices.'
      return
    end
  end

  def update
    unless current_user.can_edit_policies?
      redirect_to policies_path, alert: 'Você não tem permissão para editar apólices.'
      return
    end

    if @policy.update(policy_params)
      redirect_to @policy, notice: 'Apólice atualizada com sucesso.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless current_user.can_delete_policies?
      redirect_to policies_path, alert: 'Você não tem permissão para excluir apólices.'
      return
    end

    if @policy.soft_delete
      redirect_to policies_path, notice: 'Apólice excluída com sucesso.'
    else
      redirect_to @policy, alert: 'Erro ao excluir apólice.'
    end
  end

  def search_clients
    begin
      # Aceitar tanto 'term' quanto 'q' como parâmetros de busca
      term = params[:term] || params[:q]
      term = term&.strip
      
      if term.blank?
        render json: [], status: :ok
        return
      end
      
      clients = User.where(role: 'cliente')
                    .where('nome ILIKE ? OR email ILIKE ? OR cpf ILIKE ?', 
                           "%#{term}%", "%#{term}%", "%#{term}%")
                    .limit(10)
                    .order(:nome)
      
      render json: clients.map { |client| {
        id: client.id,
        nome: client.nome,
        email: client.email,
        cpf: client.cpf,
        telefone: client.telefone
      }}
    rescue => e
      Rails.logger.error "Erro na busca de clientes: #{e.message}"
      render json: { error: "Erro interno do servidor" }, status: :internal_server_error
    end
  end

  private

  def set_policy
    @policy = Policy.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to policies_path, alert: 'Apólice não encontrada.'
  end

  def policy_params
    params.require(:policy).permit(:numero, :cliente_id, :inicio_vigencia, :fim_vigencia, 
                                  :status, :valor, :premio, :tipo_cobertura)
  end

  def check_permissions
    unless current_user.admin? || current_user.operador?
      redirect_to policies_path, alert: 'Você não tem permissão para realizar esta ação.'
    end
  end

  def can_view_policy?(policy)
    current_user.admin? || current_user.operador? || policy.cliente_id == current_user.id
  end

  def generate_unique_policy_number
    loop do
      number = generate_policy_number
      break number unless Policy.exists?(numero: number)
    end
  end

  def generate_policy_number
    # Generate a 12-digit policy number
    # Format: YYYYMMDD + 4 random digits
    date_part = Date.current.strftime('%Y%m%d')
    random_part = sprintf('%04d', rand(10000))
    "#{date_part}#{random_part}"
  end

  def create_or_find_client(client_params)
    # Validate required fields
    required_fields = [:nome, :email, :cpf]
    missing_fields = required_fields.select { |field| client_params[field].blank? }
    
    if missing_fields.any?
      raise ArgumentError, "Campos obrigatórios não preenchidos: #{missing_fields.join(', ')}"
    end
    
    # Try to find existing client by email or CPF
    existing_client = User.find_by(email: client_params[:email]) || 
                     User.find_by(cpf: client_params[:cpf])
    
    if existing_client
      Rails.logger.info "Cliente existente encontrado: #{existing_client.email}"
      existing_client
    else
      # Create new client
      password = SecureRandom.hex(8)
      new_client = User.new(
        nome: client_params[:nome],
        email: client_params[:email],
        cpf: client_params[:cpf],
        telefone: client_params[:telefone],
        data_nascimento: client_params[:nascimento].present? ? Date.parse(client_params[:nascimento]) : nil,
        endereco: client_params[:endereco],
        cidade: client_params[:cidade],
        estado: client_params[:estado],
        profissao: client_params[:profissao],
        empresa: client_params[:empresa],
        role: 'cliente',
        password: password,
        password_confirmation: password
      )
      
      if new_client.save
        Rails.logger.info "Novo cliente criado: #{new_client.email}"
        new_client
      else
        raise ArgumentError, "Erro ao criar cliente: #{new_client.errors.full_messages.join(', ')}"
      end
    end
  end
end
