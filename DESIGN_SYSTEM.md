# Sistema de Design - Sistema de Apólices

## Visão Geral

Este documento descreve o sistema de design implementado para o Sistema de Apólices, garantindo consistência, performância e usabilidade em todas as views.

## Princípios de Design

### 1. Consistência
- Uso de variáveis CSS para cores, espaçamentos e tipografia
- Componentes reutilizáveis
- Padrões de layout consistentes

### 2. Performância
- CSS otimizado com variáveis
- Animações suaves e responsivas
- Carregamento eficiente de fontes e ícones

### 3. Usabilidade
- Interface intuitiva e clara
- Feedback visual imediato
- Navegação lógica e acessível

## Sistema de Cores

### Cores Primárias
```css
--primary-50: #eff6ff;
--primary-100: #dbeafe;
--primary-200: #bfdbfe;
--primary-300: #93c5fd;
--primary-400: #60a5fa;
--primary-500: #3b82f6;
--primary-600: #2563eb;
--primary-700: #1d4ed8;
--primary-800: #1e40af;
--primary-900: #1e3a8a;
```

### Cores de Status
- **Sucesso**: Verde (`--success-500: #22c55e`)
- **Aviso**: Amarelo (`--warning-500: #f59e0b`)
- **Erro**: Vermelho (`--danger-500: #ef4444`)
- **Info**: Azul (`--primary-500: #3b82f6`)

### Cores Neutras
```css
--gray-50: #f9fafb;
--gray-100: #f3f4f6;
--gray-200: #e5e7eb;
--gray-300: #d1d5db;
--gray-400: #9ca3af;
--gray-500: #6b7280;
--gray-600: #4b5563;
--gray-700: #374151;
--gray-800: #1f2937;
--gray-900: #111827;
```

## Tipografia

### Fonte Principal
- **Família**: Inter (Google Fonts)
- **Fallbacks**: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif

### Tamanhos de Fonte
```css
--font-size-xs: 0.75rem;    /* 12px */
--font-size-sm: 0.875rem;   /* 14px */
--font-size-base: 1rem;     /* 16px */
--font-size-lg: 1.125rem;   /* 18px */
--font-size-xl: 1.25rem;    /* 20px */
--font-size-2xl: 1.5rem;    /* 24px */
--font-size-3xl: 1.875rem;  /* 30px */
--font-size-4xl: 2.25rem;   /* 36px */
```

### Pesos de Fonte
- **300**: Light
- **400**: Regular
- **500**: Medium
- **600**: Semi-bold
- **700**: Bold
- **800**: Extra-bold

## Espaçamento

### Sistema de Espaçamento
```css
--spacing-xs: 0.25rem;   /* 4px */
--spacing-sm: 0.5rem;    /* 8px */
--spacing-md: 1rem;      /* 16px */
--spacing-lg: 1.5rem;    /* 24px */
--spacing-xl: 2rem;      /* 32px */
--spacing-2xl: 3rem;     /* 48px */
--spacing-3xl: 4rem;     /* 64px */
```

## Bordas e Sombras

### Border Radius
```css
--border-radius-sm: 0.375rem;  /* 6px */
--border-radius-md: 0.5rem;    /* 8px */
--border-radius-lg: 0.75rem;   /* 12px */
--border-radius-xl: 1rem;      /* 16px */
```

### Sombras
```css
--shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
--shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
--shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
--shadow-xl: 0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1);
```

## Transições

### Durações
```css
--transition-fast: 150ms ease-in-out;
--transition-normal: 250ms ease-in-out;
--transition-slow: 350ms ease-in-out;
```

## Componentes

### 1. Cards
- **Uso**: Containers para conteúdo
- **Estilo**: Bordas arredondadas, sombras suaves
- **Hover**: Elevação sutil

### 2. Botões
- **Primário**: Azul com gradiente
- **Secundário**: Outline cinza
- **Sucesso**: Verde
- **Aviso**: Amarelo
- **Perigo**: Vermelho

### 3. Stats Cards
- **Uso**: Exibição de métricas
- **Layout**: Ícone + valor + descrição
- **Hover**: Elevação e escala

### 4. Tabelas
- **Header**: Fundo gradiente sutil
- **Rows**: Hover com cor de fundo
- **Borders**: Apenas divisores horizontais

### 5. Formulários
- **Inputs**: Bordas suaves, focus com outline
- **Labels**: Ícones + texto
- **Help text**: Texto pequeno e cinza

## Layout

### Sidebar
- **Largura**: 280px
- **Background**: Gradiente azul
- **Navegação**: Links com ícones e hover effects

### Header
- **Altura**: 70px
- **Background**: Branco
- **Sticky**: Fixo no topo
- **User menu**: Dropdown com avatar

### Content Area
- **Padding**: 2rem
- **Background**: Cinza claro
- **Responsive**: Adapta-se a diferentes telas

## Responsividade

### Breakpoints
- **Mobile**: < 768px
- **Tablet**: 768px - 1024px
- **Desktop**: > 1024px

### Comportamentos
- **Sidebar**: Oculta em mobile, toggle button
- **Cards**: Stack vertical em mobile
- **Tables**: Scroll horizontal
- **Buttons**: Stack vertical em mobile

## Acessibilidade

### Cores
- **Contraste**: Mínimo 4.5:1 para texto
- **Focus**: Outline visível em todos os elementos interativos

### Navegação
- **Keyboard**: Navegação completa por teclado
- **Screen readers**: Labels e aria-labels apropriados

### Animações
- **Reduced motion**: Respeita preferências do usuário
- **Performance**: 60fps em dispositivos modernos

## Performance

### Otimizações
- **CSS**: Variáveis para reutilização
- **Fonts**: Google Fonts com display=swap
- **Icons**: Bootstrap Icons CDN
- **Images**: Lazy loading quando aplicável

### Carregamento
- **Critical CSS**: Inline no head
- **Non-critical**: Carregamento assíncrono
- **Caching**: Headers apropriados

## Padrões de Uso

### 1. Cores
```css
/* Sempre use variáveis CSS */
color: var(--primary-600);
background-color: var(--gray-50);
```

### 2. Espaçamento
```css
/* Use o sistema de spacing */
padding: var(--spacing-lg);
margin-bottom: var(--spacing-xl);
```

### 3. Tipografia
```css
/* Use as classes de fonte */
font-size: var(--font-size-lg);
font-weight: 600;
```

### 4. Componentes
```erb
<!-- Use os componentes reutilizáveis -->
<%= render 'shared/components' %>
```

## Manutenção

### Adicionando Novos Componentes
1. Defina o componente no arquivo `_components.html.erb`
2. Documente o uso no README
3. Teste em diferentes dispositivos
4. Verifique acessibilidade

### Modificando o Design System
1. Atualize as variáveis CSS
2. Teste em todas as views
3. Atualize a documentação
4. Valide com usuários

## Ferramentas

### Desenvolvimento
- **Editor**: VS Code com extensões CSS
- **Browser**: DevTools para debugging
- **Testing**: Lighthouse para performance

### Design
- **Figma**: Para mockups
- **Color picker**: Para seleção de cores
- **Font preview**: Para tipografia

## Conclusão

Este sistema de design garante:
- **Consistência** visual em toda a aplicação
- **Performância** otimizada
- **Usabilidade** intuitiva
- **Acessibilidade** para todos os usuários
- **Manutenibilidade** fácil

Para dúvidas ou sugestões, consulte a documentação ou entre em contato com a equipe de desenvolvimento. 