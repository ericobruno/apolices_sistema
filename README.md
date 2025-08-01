# 🏢 Sistema de Apólices com Controle de Acesso

Um sistema simples para gerenciamento de apólices de seguro com controle de acesso baseado em papéis, desenvolvido em Ruby on Rails.

## 📋 O que a aplicação faz?

Esta aplicação permite gerenciar apólices de seguro com diferentes níveis de acesso:

- **Administradores** têm acesso completo ao sistema
- **Operadores** podem criar e visualizar todas as apólices
- **Clientes** podem visualizar apenas suas próprias apólices

### Funcionalidades Principais:

✅ **Gestão de Apólices:**
- Criar, editar, visualizar e excluir apólices
- Número automático de 12 dígitos (formato: YYYYMMDD + 4 dígitos)
- Controle de vigência (início e fim)
- Status da apólice (ativa, cancelada, vencida, suspensa)
- Valor segurado e prêmio
- Tipo de cobertura

✅ **Gestão de Clientes:**
- Busca de clientes existentes
- Cadastro de novos clientes durante criação de apólice
- Dados completos do cliente (nome, CPF, email, telefone, endereço, etc.)

✅ **Controle de Acesso:**
- Autenticação com Devise
- Controle de permissões por papel
- Interface adaptativa baseada no papel do usuário

## 🛠️ Tecnologias Utilizadas

### Backend:
- **Ruby 3.2.2** - Linguagem principal
- **Rails 8.0.2** - Framework web
- **PostgreSQL** - Banco de dados
- **Devise** - Autenticação e autorização
- **Puma** - Servidor web

### Frontend:
- **Bootstrap 5** - Framework CSS
- **Bootstrap Icons** - Ícones
- **JavaScript vanilla** - Interatividade
- **AJAX** - Requisições assíncronas


## 🎯 Como a aplicação atende aos requisitos

### ✅ Papéis (Roles) Implementados:

#### **Admin** - Acesso Completo
- ✅ Visualizar todas as apólices
- ✅ Criar novas apólices
- ✅ Editar apólices existentes
- ✅ Excluir apólices (soft delete)
- ✅ Gerenciar clientes

#### **Operador** - Visualizar e Criar
- ✅ Visualizar todas as apólices
- ✅ Criar novas apólices
- ❌ Editar apólices existentes
- ❌ Excluir apólices

#### **Cliente** - Apenas Visualizar Próprias
- ✅ Visualizar apenas suas próprias apólices
- ❌ Criar apólices
- ❌ Editar apólices
- ❌ Excluir apólices

### ✅ Regras Implementadas:

#### **Cliente visualiza apenas suas próprias apólices:**
```ruby
# No controller
@policies = if current_user.can_view_all_policies?
              Policy.all.order(created_at: :desc)
            else
              current_user.policies.order(created_at: :desc)
            end
```

#### **Operador pode criar e visualizar todas as apólices:**
```ruby
# Verificação antes de criar
unless current_user.admin? || current_user.operador?
  redirect_to policies_path, alert: 'Você não tem permissão para criar apólices.'
end
```

#### **Admin pode criar, editar, excluir e visualizar todas as apólices:**
```ruby
# Métodos de permissão no modelo User
def can_edit_policies?
  admin?
end

def can_delete_policies?
  admin?
end
```



## 🚀 Como Instalar e Executar

### **Pré-requisitos:**
- Ruby 3.2.2
- PostgreSQL
- Node.js (para assets)
- Git

### **1. Clone o repositório:**
```bash
git clone https://github.com/ericobruno/apolices_sistema.git
cd apolices_sistema
```

### **2. Instale as dependências:**
```bash
# Instalar gems do Ruby
bundle install

# Instalar dependências do Node.js (se necessário)
yarn install
```

### **3. Configure o banco de dados:**
```bash
# Criar banco de dados
rails db:create

# Executar migrations
rails db:migrate

# Popular com dados de teste (opcional)
rails db:seed
```

### **4. Configure as variáveis de ambiente:**
Crie um arquivo `.env` na raiz do projeto:
```bash
# Database
DATABASE_URL=postgresql://localhost/apolices_sistema_development

# Secret key base (gerado automaticamente pelo Rails)
SECRET_KEY_BASE=your_secret_key_here
```

### **5. Inicie o servidor:**
```bash
# Servidor de desenvolvimento
rails server

# Ou com Procfile.dev (recomendado)
foreman start -f Procfile.dev
```

### **6. Acesse a aplicação:**
Abra seu navegador e acesse: `http://localhost:3000`

## 👥 Usuários de Teste

### **Admin:**
- **Email:** `admin@sistema.com`
- **Senha:** `123456`
- **Permissões:** Acesso completo

### **Operador:**
- **Email:** `operador@sistema.com`
- **Senha:** `123456`
- **Permissões:** Criar e visualizar todas as apólices

### **Clientes:**
- **Email:** `cliente1@sistema.com` / **Senha:** `123456`
- **Email:** `cliente2@sistema.com` / **Senha:** `123456`
- **Email:** `cliente3@sistema.com` / **Senha:** `123456`
- **Permissões:** Visualizar apenas suas próprias apólices

### **Usuários Adicionais Criados:**
- **Cliente:** `joao.silva5@test.com` / **Senha:** `123456`
- **Operador:** `maria.operadora@test.com` / **Senha:** `123456`

## 🧪 Executando os Testes

### **Todos os testes:**
```bash
rails test
```

### **Testes específicos:**
```bash
# Testes de controller
rails test test/controllers/policies_controller_test.rb

# Testes de integração
rails test test/integration/policy_workflow_test.rb

# Testes de sistema
rails test test/system/policies_test.rb
```

### **Testes com cobertura:**
```bash
# Instalar SimpleCov (se configurado)
COVERAGE=true rails test
```

## 📁 Estrutura do Projeto

```
apolices_sistema/
├── app/
│   ├── controllers/
│   │   ├── application_controller.rb
│   │   ├── home_controller.rb
│   │   └── policies_controller.rb
│   ├── models/
│   │   ├── user.rb
│   │   └── policy.rb
│   ├── views/
│   │   ├── home/
│   │   ├── policies/
│   │   └── devise/
│   └── helpers/
│       └── policies_helper.rb
├── config/
│   ├── routes.rb
│   ├── database.yml
│   └── application.rb
├── test/
│   ├── controllers/
│   ├── integration/
│   ├── system/
│   └── models/
└── db/
    └── migrate/
```

## 🔧 Configurações Importantes

### **Banco de Dados:**
O projeto usa PostgreSQL. Certifique-se de que:
1. PostgreSQL está instalado e rodando
2. O usuário tem permissões para criar bancos
3. As configurações em `config/database.yml` estão corretas

### **Devise (Autenticação):**
- Configurado para login com email/senha
- Recuperação de senha habilitada
- Sessões persistentes

### **Assets:**
- Bootstrap 5 via CDN
- JavaScript vanilla para interatividade
- CSS customizado para melhorias visuais

## 🚨 Troubleshooting

### **Problemas comuns:**

**1. Erro de banco de dados:**
```bash
# Verificar se PostgreSQL está rodando
sudo service postgresql status

# Recriar banco se necessário
rails db:drop db:create db:migrate
```

**2. Erro de dependências:**
```bash
# Limpar cache e reinstalar
bundle clean --force
bundle install
```

**3. Erro de assets:**
```bash
# Pré-compilar assets
rails assets:precompile
```

**4. Erro de testes:**
```bash
# Limpar cache de testes
rails test:prepare
```

## 📈 Funcionalidades Futuras

- [ ] Relatórios e dashboards
- [ ] Notificações por email
- [ ] Upload de documentos
- [ ] API REST para integração
- [ ] Exportação de dados
- [ ] Busca avançada
- [ ] Filtros por status/data

## 🤝 Contribuição

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 👨‍💻 Autor

Desenvolvido como teste técnico demonstrando boas práticas em Ruby on Rails com foco em:
- Controle de acesso robusto
- Testes abrangentes
- Interface moderna e responsiva
- Código limpo e bem documentado

---

**Sistema de Apólices** - Uma solução completa para gestão de apólices de seguro com controle de acesso robusto e interface moderna.

> 💡 **Dica para Devs Júnior:** Este projeto é um excelente exemplo de como implementar controle de acesso baseado em papéis (RBAC) em Rails. Estude os controllers, modelos e testes para entender como as permissões são aplicadas em cada nível.
