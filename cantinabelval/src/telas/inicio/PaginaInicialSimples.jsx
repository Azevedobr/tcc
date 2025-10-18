import React from 'react';
import { Link } from 'react-router-dom';

const PaginaInicialSimples = () => {
  return (
    <div style={{
      minHeight: '100vh',
      background: 'linear-gradient(135deg, #0f0f23 0%, #1a1a2e 50%, #16213e 100%)',
      color: 'white',
      padding: '2rem',
      fontFamily: 'Arial, sans-serif'
    }}>
      <header style={{
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        marginBottom: '4rem'
      }}>
        <div style={{
          display: 'flex',
          alignItems: 'center',
          gap: '1rem'
        }}>
          <span style={{ fontSize: '2rem' }}>🍽️</span>
          <span style={{ 
            fontSize: '1.5rem', 
            fontWeight: 'bold',
            background: 'linear-gradient(135deg, #ff6b35, #f7931e)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent'
          }}>
            FiebFood
          </span>
        </div>
        
        <div style={{ display: 'flex', gap: '1rem' }}>
          <Link 
            to="/entraraluno" 
            style={{
              color: 'white',
              textDecoration: 'none',
              padding: '0.75rem 1.5rem',
              border: '1px solid rgba(255,255,255,0.3)',
              borderRadius: '8px'
            }}
          >
            Entrar
          </Link>
          <Link 
            to="/cadastroaluno" 
            style={{
              background: 'linear-gradient(135deg, #ff6b35, #f7931e)',
              color: 'white',
              textDecoration: 'none',
              padding: '0.75rem 1.5rem',
              borderRadius: '8px',
              fontWeight: 'bold'
            }}
          >
            Cadastrar
          </Link>
        </div>
      </header>

      <main style={{ textAlign: 'center', maxWidth: '800px', margin: '0 auto' }}>
        <h1 style={{
          fontSize: '3rem',
          fontWeight: 'bold',
          marginBottom: '2rem',
          background: 'linear-gradient(135deg, #ff6b35, #f7931e)',
          WebkitBackgroundClip: 'text',
          WebkitTextFillColor: 'transparent'
        }}>
          Sistema de Cantina Digital
        </h1>
        
        <p style={{
          fontSize: '1.2rem',
          marginBottom: '3rem',
          color: 'rgba(255,255,255,0.8)',
          lineHeight: '1.6'
        }}>
          Revolucione sua cantina escolar com pedidos online, pagamentos digitais e gestão completa.
        </p>

        <div style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))',
          gap: '2rem',
          marginBottom: '3rem'
        }}>
          <div style={{
            background: 'rgba(255,255,255,0.1)',
            padding: '2rem',
            borderRadius: '16px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2rem', marginBottom: '1rem' }}>🛒</div>
            <h3>Pedidos Online</h3>
            <p style={{ color: 'rgba(255,255,255,0.8)' }}>
              Estudantes fazem pedidos pelo celular
            </p>
          </div>
          
          <div style={{
            background: 'rgba(255,255,255,0.1)',
            padding: '2rem',
            borderRadius: '16px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2rem', marginBottom: '1rem' }}>💳</div>
            <h3>Pagamentos</h3>
            <p style={{ color: 'rgba(255,255,255,0.8)' }}>
              PIX, cartão e dinheiro
            </p>
          </div>
          
          <div style={{
            background: 'rgba(255,255,255,0.1)',
            padding: '2rem',
            borderRadius: '16px',
            border: '1px solid rgba(255,255,255,0.2)'
          }}>
            <div style={{ fontSize: '2rem', marginBottom: '1rem' }}>📊</div>
            <h3>Dashboard</h3>
            <p style={{ color: 'rgba(255,255,255,0.8)' }}>
              Controle total das vendas
            </p>
          </div>
        </div>

        <Link 
          to="/cadastroaluno" 
          style={{
            background: 'linear-gradient(135deg, #ff6b35, #f7931e)',
            color: 'white',
            textDecoration: 'none',
            padding: '1.5rem 3rem',
            borderRadius: '16px',
            fontSize: '1.2rem',
            fontWeight: 'bold',
            display: 'inline-block',
            boxShadow: '0 8px 30px rgba(255, 107, 53, 0.4)'
          }}
        >
          🚀 Começar Grátis
        </Link>
      </main>
    </div>
  );
};

export default PaginaInicialSimples;