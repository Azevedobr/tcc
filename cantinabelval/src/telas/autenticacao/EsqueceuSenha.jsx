import { useState } from 'react';
import './EsqueceuSenha.css';
import { useNavigate, Link } from 'react-router-dom';
import PasswordResetService from '../../services/PasswordResetService';

function EsqueceuSenha() {
  const [currentStep, setCurrentStep] = useState(0);
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [resetCode, setResetCode] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [showConfirmPassword, setShowConfirmPassword] = useState(false);
  const navigate = useNavigate();

  const sendResetCode = async (e) => {
    e.preventDefault();
    if (!email) {
      alert('Por favor, insira seu email.');
      return;
    }

    setLoading(true);
    try {
      const result = await PasswordResetService.requestResetCode(email);
      
      if (result.success) {
        setResetCode(result.code);
        setCurrentStep(1);
        alert(`${result.message}\nCódigo: ${result.code}`);
      } else {
        alert(result.message);
      }
    } catch (error) {
      alert('Erro ao enviar código. Tente novamente.');
    } finally {
      setLoading(false);
    }
  };

  const verifyCode = (e) => {
    e.preventDefault();
    if (!code) {
      alert('Digite o código de verificação.');
      return;
    }

    if (PasswordResetService.verifyResetCode(email, code)) {
      setCurrentStep(2);
    } else {
      alert('Código inválido ou expirado!');
    }
  };

  const resetPassword = async (e) => {
    e.preventDefault();
    if (!password || !confirmPassword) {
      alert('Preencha todos os campos.');
      return;
    }

    if (password !== confirmPassword) {
      alert('As senhas não coincidem!');
      return;
    }

    if (password.length < 6) {
      alert('A senha deve ter pelo menos 6 caracteres.');
      return;
    }

    setLoading(true);
    try {
      const success = await PasswordResetService.resetPassword(email, code, password);
      
      if (success) {
        alert('Senha alterada com sucesso!');
        navigate('/entraraluno');
      } else {
        alert('Erro ao alterar senha!');
      }
    } catch (error) {
      alert('Erro ao alterar senha. Tente novamente.');
    } finally {
      setLoading(false);
    }
  };

  const renderEmailStep = () => (
    <div className="step-panel">
      <div className="step-icon">📧</div>
      <h2>Recuperar Senha</h2>
      <p>Digite seu e-mail para receber um código de verificação.</p>
      
      <form onSubmit={sendResetCode}>
        <div className="input-field">
          <input
            type="email"
            placeholder="Digite seu email cadastrado"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
            autoFocus
          />
        </div>

        <button type="submit" className="login-btn" disabled={loading}>
          {loading ? (
            <>
              <span className="loading-spinner"></span>
              Enviando...
            </>
          ) : (
            <>
              Enviar Código
              <span className="btn-arrow">→</span>
            </>
          )}
        </button>
      </form>
    </div>
  );

  const renderCodeStep = () => (
    <div className="step-panel">
      <div className="step-icon">🔑</div>
      <h2>Código Enviado</h2>
      <p>Digite o código de 6 dígitos enviado para {email}</p>
      
      <form onSubmit={verifyCode}>
        <div className="input-field">
          <input
            type="text"
            placeholder="000000"
            value={code}
            onChange={(e) => setCode(e.target.value)}
            maxLength={6}
            required
            autoFocus
          />
        </div>

        <button type="submit" className="login-btn">
          Verificar Código
          <span className="btn-arrow">→</span>
        </button>
        
        <button 
          type="button" 
          className="back-btn"
          onClick={() => setCurrentStep(0)}
        >
          Alterar e-mail
        </button>
      </form>
    </div>
  );

  const renderPasswordStep = () => (
    <div className="step-panel">
      <div className="step-icon">🔐</div>
      <h2>Nova Senha</h2>
      <p>Digite sua nova senha. Ela deve ter pelo menos 6 caracteres.</p>
      
      <form onSubmit={resetPassword}>
        <div className="input-field">
          <input
            type={showPassword ? "text" : "password"}
            placeholder="Nova senha"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
            autoFocus
          />
          <button
            type="button"
            className="password-toggle"
            onClick={() => setShowPassword(!showPassword)}
          >
            {showPassword ? '👁️' : '👁️‍🗨️'}
          </button>
        </div>
        
        <div className="input-field">
          <input
            type={showConfirmPassword ? "text" : "password"}
            placeholder="Confirmar nova senha"
            value={confirmPassword}
            onChange={(e) => setConfirmPassword(e.target.value)}
            required
          />
          <button
            type="button"
            className="password-toggle"
            onClick={() => setShowConfirmPassword(!showConfirmPassword)}
          >
            {showConfirmPassword ? '👁️' : '👁️‍🗨️'}
          </button>
        </div>

        <button type="submit" className="login-btn" disabled={loading}>
          {loading ? (
            <>
              <span className="loading-spinner"></span>
              Alterando...
            </>
          ) : (
            <>
              Alterar Senha
              <span className="btn-arrow">→</span>
            </>
          )}
        </button>
      </form>
    </div>
  );

  return (
    <div className="wizard-container">
      <div className="wizard-card">
        <div className="step-indicator">
          <span className="step-text">
            {currentStep === 0 && 'Recuperar Senha'}
            {currentStep === 1 && 'Verificar Código'}
            {currentStep === 2 && 'Nova Senha'}
          </span>
          <div className="dots">
            <div className={`dot ${currentStep >= 0 ? 'active' : ''}`}></div>
            <div className={`dot ${currentStep >= 1 ? 'active' : ''}`}></div>
            <div className={`dot ${currentStep >= 2 ? 'active' : ''}`}></div>
          </div>
        </div>

        <div className="step-content">
          {currentStep === 0 && renderEmailStep()}
          {currentStep === 1 && renderCodeStep()}
          {currentStep === 2 && renderPasswordStep()}
        </div>

        <div className="wizard-footer">
          <p>Lembrou da senha? <Link to="/entraraluno">Voltar ao login</Link></p>
        </div>
      </div>
    </div>
  );
}

export default EsqueceuSenha;
