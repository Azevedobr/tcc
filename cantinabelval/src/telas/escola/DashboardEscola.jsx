import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import {
  faHome, faPlus, faPizzaSlice, faHistory, faUser,
  faShoppingCart, faUsers, faChartLine, faMoneyBillWave,
  faClock, faArrowUp, faArrowDown, faEye, faTrendingUp,
  faCalendarDay, faPercent, faStar
} from '@fortawesome/free-solid-svg-icons';
import {
  PieChart, Pie, Cell, BarChart, Bar, XAxis, YAxis, CartesianGrid,
  Tooltip, Legend, ResponsiveContainer, LineChart, Line, Area, AreaChart
} from 'recharts';
import './DashboardEscola.css';

const DashboardEscola = () => {
  const [stats, setStats] = useState({
    pedidosHoje: 0,
    vendas: 0,
    alunosAtivos: 0,
    tempoMedio: '3min',
    crescimentoVendas: 15.2,
    ticketMedio: 18.50,
    satisfacao: 4.8
  });
  const [loading, setLoading] = useState(true);
  const [recentOrders, setRecentOrders] = useState([]);
  const [chartData, setChartData] = useState({
    vendas: [],
    produtos: [],
    horarios: [],
    metodos: []
  });

  const carregarEstatisticas = async () => {
    setLoading(true);
    try {
      const pedidosResponse = await fetch('http://localhost:8080/pedido/findAll');
      const pedidos = await pedidosResponse.json();
      
      const pedidosOrdenados = pedidos.sort((a, b) => new Date(b.dataPedido) - new Date(a.dataPedido));
      const pedidosRecentes = pedidosOrdenados.slice(0, 5).map(pedido => ({
        id: `#${pedido.id.toString().padStart(3, '0')}`,
        cliente: pedido.usuario?.nome || 'Cliente não identificado',
        valor: pedido.valor || 0,
        status: getStatusPortugues(pedido.statusPedido),
        tempo: calcularTempoDecorrido(pedido.dataPedido)
      }));
      
      setRecentOrders(pedidosRecentes);
      
      const hoje = new Date();
      const pedidosHoje = pedidos.filter(pedido => {
        const dataPedido = new Date(pedido.dataPedido);
        return dataPedido.toDateString() === hoje.toDateString();
      });
      
      const vendasHoje = pedidosHoje.reduce((total, pedido) => {
        return total + (pedido.valor || 0);
      }, 0);
      
      let alunosAtivos = 0;
      try {
        const usuariosResponse = await fetch('http://localhost:8080/usuario/findAll');
        const usuarios = await usuariosResponse.json();
        alunosAtivos = usuarios.filter(usuario => 
          usuario.tipoUsuario !== 'ADMIN' && usuario.tipoUsuario !== 'admin'
        ).length;
      } catch (error) {
        const alunosData = JSON.parse(localStorage.getItem('alunos')) || [];
        alunosAtivos = alunosData.length;
      }
      
      setStats({
        pedidosHoje: pedidosHoje.length,
        vendas: vendasHoje,
        alunosAtivos: alunosAtivos,
        tempoMedio: '3min',
        crescimentoVendas: 15.2,
        ticketMedio: vendasHoje / (pedidosHoje.length || 1),
        satisfacao: 4.8
      });
      
      // Dados para gráficos
      setChartData({
        vendas: [
          { dia: 'Seg', vendas: 1200, pedidos: 45 },
          { dia: 'Ter', vendas: 1800, pedidos: 62 },
          { dia: 'Qua', vendas: 1500, pedidos: 58 },
          { dia: 'Qui', vendas: 2200, pedidos: 78 },
          { dia: 'Sex', vendas: 2800, pedidos: 95 },
          { dia: 'Sáb', vendas: 1600, pedidos: 52 },
          { dia: 'Dom', vendas: 1100, pedidos: 38 }
        ],
        produtos: [
          { nome: 'Pizza', vendas: 35, valor: 450 },
          { nome: 'Hambúrguer', vendas: 28, valor: 380 },
          { nome: 'Refrigerante', vendas: 45, valor: 225 },
          { nome: 'Batata Frita', vendas: 22, valor: 180 },
          { nome: 'Suco', vendas: 18, valor: 144 }
        ],
        horarios: [
          { hora: '07:00', pedidos: 5 },
          { hora: '08:00', pedidos: 12 },
          { hora: '09:00', pedidos: 25 },
          { hora: '10:00', pedidos: 35 },
          { hora: '11:00', pedidos: 28 },
          { hora: '12:00', pedidos: 15 },
          { hora: '13:00', pedidos: 8 }
        ],
        metodos: [
          { nome: 'PIX', valor: 45, cor: '#10b981' },
          { nome: 'Cartão', valor: 35, cor: '#3b82f6' },
          { nome: 'Dinheiro', valor: 20, cor: '#f59e0b' }
        ]
      });
    } catch (error) {
      console.error('Erro ao carregar estatísticas:', error);
      // Dados de exemplo em caso de erro
      setStats({
        pedidosHoje: 42,
        vendas: 1250.80,
        alunosAtivos: 156,
        tempoMedio: '3min',
        crescimentoVendas: 15.2,
        ticketMedio: 18.50,
        satisfacao: 4.8
      });
      
      setChartData({
        vendas: [
          { dia: 'Seg', vendas: 1200, pedidos: 45 },
          { dia: 'Ter', vendas: 1800, pedidos: 62 },
          { dia: 'Qua', vendas: 1500, pedidos: 58 },
          { dia: 'Qui', vendas: 2200, pedidos: 78 },
          { dia: 'Sex', vendas: 2800, pedidos: 95 },
          { dia: 'Sáb', vendas: 1600, pedidos: 52 },
          { dia: 'Dom', vendas: 1100, pedidos: 38 }
        ],
        produtos: [
          { nome: 'Pizza', vendas: 35, valor: 450 },
          { nome: 'Hambúrguer', vendas: 28, valor: 380 },
          { nome: 'Refrigerante', vendas: 45, valor: 225 },
          { nome: 'Batata Frita', vendas: 22, valor: 180 },
          { nome: 'Suco', vendas: 18, valor: 144 }
        ],
        horarios: [
          { hora: '07:00', pedidos: 5 },
          { hora: '08:00', pedidos: 12 },
          { hora: '09:00', pedidos: 25 },
          { hora: '10:00', pedidos: 35 },
          { hora: '11:00', pedidos: 28 },
          { hora: '12:00', pedidos: 15 },
          { hora: '13:00', pedidos: 8 }
        ],
        metodos: [
          { nome: 'PIX', valor: 45, cor: '#10b981' },
          { nome: 'Cartão', valor: 35, cor: '#3b82f6' },
          { nome: 'Dinheiro', valor: 20, cor: '#f59e0b' }
        ]
      });
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    carregarEstatisticas();
  }, []);

  const getStatusPortugues = (status) => {
    switch (status) {
      case 'ATIVO': return 'Novo';
      case 'ACEITO': return 'Preparando';
      case 'FINALIZADO': return 'Pronto';
      case 'CANCELADO': return 'Cancelado';
      default: return status || 'Novo';
    }
  };

  const calcularTempoDecorrido = (dataPedido) => {
    if (!dataPedido) return 'Agora';
    
    const agora = new Date();
    const dataP = new Date(dataPedido);
    const diffMs = agora - dataP;
    const diffMin = Math.floor(diffMs / (1000 * 60));
    
    if (diffMin < 1) return 'Agora';
    if (diffMin < 60) return `${diffMin} min`;
    
    const diffHoras = Math.floor(diffMin / 60);
    if (diffHoras < 24) return `${diffHoras}h`;
    
    const diffDias = Math.floor(diffHoras / 24);
    return `${diffDias}d`;
  };

  return (
    <div className="dashboard-escola-container">
      <header className="dashboard-header">
        <div className="header-left">
          <div className="logo-container">
            <div className="logo-icon">📊</div>
            <div className="logo-text">
              <h1 className="logo-title">Dashboard</h1>
              <span className="logo-subtitle">Painel de Controle</span>
            </div>
          </div>
        </div>
        
        <nav className="header-nav">
          <Link to="/telainicio" className="nav-item">
            <FontAwesomeIcon icon={faHome} />
            <span>Início</span>
          </Link>
          <Link to="/menu" className="nav-item">
            <FontAwesomeIcon icon={faPizzaSlice} />
            <span>Menu</span>
          </Link>
          <Link to="/cadastrar-produto" className="nav-item">
            <FontAwesomeIcon icon={faPlus} />
            <span>Produtos</span>
          </Link>
          <Link to="/historico" className="nav-item">
            <FontAwesomeIcon icon={faHistory} />
            <span>Pedidos</span>
          </Link>
          <Link to="/dashboard-escola" className="nav-item active">
            <FontAwesomeIcon icon={faChartLine} />
            <span>Dashboard</span>
          </Link>
          <Link to="/editarperfil" className="nav-item">
            <FontAwesomeIcon icon={faUser} />
            <span>Perfil</span>
          </Link>
        </nav>
      </header>

      <main className="dashboard-main">
        <section className="dashboard-title">
          <h1>📊 Dashboard Analítico</h1>
          <p>Acompanhe o desempenho da cantina em tempo real</p>
        </section>

        <section className="stats-grid">
          <div className="stat-card pedidos">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faShoppingCart} />
            </div>
            <div className="stat-content">
              <div className="stat-number">{loading ? '...' : stats.pedidosHoje}</div>
              <div className="stat-label">Pedidos Hoje</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowUp} />
                +12%
              </div>
            </div>
          </div>
          
          <div className="stat-card vendas">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faMoneyBillWave} />
            </div>
            <div className="stat-content">
              <div className="stat-number">{loading ? '...' : `R$ ${stats.vendas.toFixed(2)}`}</div>
              <div className="stat-label">Vendas Hoje</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowUp} />
                +{stats.crescimentoVendas}%
              </div>
            </div>
          </div>
          
          <div className="stat-card alunos">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faUsers} />
            </div>
            <div className="stat-content">
              <div className="stat-number">{loading ? '...' : stats.alunosAtivos}</div>
              <div className="stat-label">Alunos Ativos</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowUp} />
                +5%
              </div>
            </div>
          </div>
          
          <div className="stat-card tempo">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faClock} />
            </div>
            <div className="stat-content">
              <div className="stat-number">{stats.tempoMedio}</div>
              <div className="stat-label">Tempo Médio</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowDown} />
                -30s
              </div>
            </div>
          </div>
          
          <div className="stat-card ticket">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faPercent} />
            </div>
            <div className="stat-content">
              <div className="stat-number">R$ {stats.ticketMedio.toFixed(2)}</div>
              <div className="stat-label">Ticket Médio</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowUp} />
                +3%
              </div>
            </div>
          </div>
          
          <div className="stat-card satisfacao">
            <div className="stat-icon">
              <FontAwesomeIcon icon={faStar} />
            </div>
            <div className="stat-content">
              <div className="stat-number">{stats.satisfacao}</div>
              <div className="stat-label">Satisfação</div>
              <div className="stat-trend positive">
                <FontAwesomeIcon icon={faArrowUp} />
                +0.2
              </div>
            </div>
          </div>
        </section>

        {/* Gráficos */}
        <section className="charts-section">
          <div className="charts-grid">
            {/* Gráfico de Vendas Semanais */}
            <div className="chart-card">
              <div className="chart-header">
                <h3><FontAwesomeIcon icon={faTrendingUp} /> Vendas da Semana</h3>
                <span className="chart-period">Últimos 7 dias</span>
              </div>
              <div className="chart-container">
                <ResponsiveContainer width="100%" height={300}>
                  <AreaChart data={chartData.vendas}>
                    <defs>
                      <linearGradient id="colorVendas" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="5%" stopColor="#ff6b35" stopOpacity={0.8}/>
                        <stop offset="95%" stopColor="#ff6b35" stopOpacity={0.1}/>
                      </linearGradient>
                    </defs>
                    <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.1)" />
                    <XAxis dataKey="dia" stroke="#fff" />
                    <YAxis stroke="#fff" />
                    <Tooltip 
                      contentStyle={{
                        backgroundColor: 'rgba(0,0,0,0.8)',
                        border: '1px solid rgba(255,255,255,0.2)',
                        borderRadius: '8px'
                      }}
                    />
                    <Area 
                      type="monotone" 
                      dataKey="vendas" 
                      stroke="#ff6b35" 
                      fill="url(#colorVendas)" 
                      strokeWidth={3}
                    />
                  </AreaChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Gráfico Pizza - Produtos Mais Vendidos */}
            <div className="chart-card">
              <div className="chart-header">
                <h3><FontAwesomeIcon icon={faPizzaSlice} /> Produtos Mais Vendidos</h3>
                <span className="chart-period">Hoje</span>
              </div>
              <div className="chart-container">
                <ResponsiveContainer width="100%" height={300}>
                  <PieChart>
                    <Pie
                      data={chartData.produtos}
                      cx="50%"
                      cy="50%"
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="vendas"
                      label={({nome, vendas}) => `${nome}: ${vendas}`}
                    >
                      {chartData.produtos.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={[
                          '#ff6b35', '#3b82f6', '#10b981', '#f59e0b', '#8b5cf6'
                        ][index % 5]} />
                      ))}
                    </Pie>
                    <Tooltip 
                      contentStyle={{
                        backgroundColor: 'rgba(0,0,0,0.8)',
                        border: '1px solid rgba(255,255,255,0.2)',
                        borderRadius: '8px'
                      }}
                    />
                  </PieChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Gráfico de Horários de Pico */}
            <div className="chart-card">
              <div className="chart-header">
                <h3><FontAwesomeIcon icon={faClock} /> Horários de Pico</h3>
                <span className="chart-period">Hoje</span>
              </div>
              <div className="chart-container">
                <ResponsiveContainer width="100%" height={300}>
                  <BarChart data={chartData.horarios}>
                    <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.1)" />
                    <XAxis dataKey="hora" stroke="#fff" />
                    <YAxis stroke="#fff" />
                    <Tooltip 
                      contentStyle={{
                        backgroundColor: 'rgba(0,0,0,0.8)',
                        border: '1px solid rgba(255,255,255,0.2)',
                        borderRadius: '8px'
                      }}
                    />
                    <Bar dataKey="pedidos" fill="#10b981" radius={[4, 4, 0, 0]} />
                  </BarChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Gráfico Pizza - Métodos de Pagamento */}
            <div className="chart-card">
              <div className="chart-header">
                <h3><FontAwesomeIcon icon={faMoneyBillWave} /> Métodos de Pagamento</h3>
                <span className="chart-period">Hoje</span>
              </div>
              <div className="chart-container">
                <ResponsiveContainer width="100%" height={300}>
                  <PieChart>
                    <Pie
                      data={chartData.metodos}
                      cx="50%"
                      cy="50%"
                      innerRadius={40}
                      outerRadius={80}
                      paddingAngle={5}
                      dataKey="valor"
                    >
                      {chartData.metodos.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={entry.cor} />
                      ))}
                    </Pie>
                    <Tooltip 
                      contentStyle={{
                        backgroundColor: 'rgba(0,0,0,0.8)',
                        border: '1px solid rgba(255,255,255,0.2)',
                        borderRadius: '8px'
                      }}
                    />
                    <Legend />
                  </PieChart>
                </ResponsiveContainer>
              </div>
            </div>
          </div>
        </section>

        {/* Tabela de Pedidos Recentes */}
        <section className="recent-orders-section">
          <div className="section-header">
            <h2>
              <FontAwesomeIcon icon={faHistory} />
              Pedidos Recentes
            </h2>
            <Link to="/historico" className="view-all-btn">
              Ver Todos
              <FontAwesomeIcon icon={faEye} />
            </Link>
          </div>
          
          <div className="orders-list">
            {recentOrders.map((order, index) => (
              <div key={index} className="order-item">
                <div className="order-info">
                  <div className="order-id">{order.id}</div>
                  <div className="order-customer">{order.cliente}</div>
                </div>
                <div className="order-value">R$ {order.valor.toFixed(2)}</div>
                <div className={`order-status ${order.status.toLowerCase()}`}>
                  {order.status}
                </div>
                <div className="order-time">{order.tempo}</div>
              </div>
            ))}
          </div>
        </section>
      </main>
    </div>
  );
};

export default DashboardEscola;