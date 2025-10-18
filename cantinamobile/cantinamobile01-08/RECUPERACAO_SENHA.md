# 🔐 Sistema de Recuperação de Senha - FiebFood

## ✨ Funcionalidade Implementada

O sistema de recuperação de senha agora possui um **fluxo completo em 3 etapas**:

### 📱 Fluxo do Usuário

#### **Etapa 1: Solicitar Código**
- Usuário digita seu e-mail
- Sistema verifica se e-mail existe na base
- Gera código de 6 dígitos válido por 15 minutos
- Exibe código na tela (para desenvolvimento)

#### **Etapa 2: Verificar Código**
- Usuário digita o código recebido
- Sistema valida código e tempo de expiração
- Permite prosseguir para redefinição

#### **Etapa 3: Nova Senha**
- Usuário define nova senha
- Confirmação de senha
- Validação de segurança
- Conclusão do processo

## 🛠️ Arquivos Modificados/Criados

### **Novos Arquivos:**
- `lib/services/password_reset_service.dart` - Gerencia códigos e validações

### **Arquivos Modificados:**
- `lib/main.dart` - Tela de recuperação completamente reformulada
- `lib/services/api_service.dart` - Métodos para verificar email e solicitar reset

## 🎯 Como Testar

1. **Acesse a tela de login**
2. **Clique em "Esqueceu a senha?"**
3. **Digite um e-mail válido** (que existe na base)
4. **Observe o código gerado** (aparece no SnackBar)
5. **Digite o código** na próxima tela
6. **Defina uma nova senha**

## 🔧 Funcionalidades Técnicas

### **Validações Implementadas:**
- ✅ Verificação se e-mail existe
- ✅ Código de 6 dígitos aleatório
- ✅ Expiração de 15 minutos
- ✅ Validação de senha forte
- ✅ Confirmação de senha
- ✅ Limpeza automática de códigos expirados

### **UX/UI Melhorias:**
- ✅ Indicador de progresso visual
- ✅ Animações fluidas entre etapas
- ✅ Feedback visual claro
- ✅ Possibilidade de voltar e alterar e-mail
- ✅ Loading states nos botões

## 🚀 Para Produção

Para usar em produção, você precisará:

1. **Integrar com serviço de e-mail real** (SendGrid, AWS SES, etc.)
2. **Implementar endpoint no backend** para salvar nova senha
3. **Remover exibição do código** no SnackBar
4. **Adicionar rate limiting** para evitar spam
5. **Logs de segurança** para tentativas de reset

## 📧 Simulação de E-mail

Atualmente o sistema:
- Gera códigos válidos
- Armazena temporariamente na memória
- Exibe código no SnackBar (apenas desenvolvimento)
- Valida expiração corretamente

## 🎨 Design

Mantém o padrão visual do app:
- Gradientes roxo/azul
- Animações com flutter_animate
- Tipografia Poppins
- Ícones Font Awesome
- Material Design 3