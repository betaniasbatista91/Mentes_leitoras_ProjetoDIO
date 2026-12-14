-- PROJETO DE BANCO DE DADOS RELACIONAL: LIVRARIA MENTESLEITORAS
-- ============================================================================

CREATE DATABASE IF NOT EXISTS mentes_leitoras;
USE mentes_leitoras;

-- ----------------------------------------------------------------------------
-- 1. CLIENTES (Especialização Disjunta: PF ou PJ)
-- ----------------------------------------------------------------------------
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    tipo_cliente ENUM('PF', 'PJ') NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    endereco VARCHAR(255) NOT NULL,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cliente_pf (
    id_cliente INT PRIMARY KEY,
    cpf CHAR(11) NOT NULL UNIQUE,
    nome_completo VARCHAR(150) NOT NULL,
    data_nascimento DATE NOT NULL,
    CONSTRAINT fk_pf_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

CREATE TABLE cliente_pj (
    id_cliente INT PRIMARY KEY,
    cnpj CHAR(14) NOT NULL UNIQUE,
    razao_social VARCHAR(150) NOT NULL,
    nome_fantasia VARCHAR(150),
    CONSTRAINT fk_pj_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

-- ----------------------------------------------------------------------------
-- 2. CATÁLOGO DE LIVROS (3 Gêneros definidos)
-- ----------------------------------------------------------------------------
CREATE TABLE livro (
    id_livro INT AUTO_INCREMENT PRIMARY KEY,
    isbn CHAR(13) NOT NULL UNIQUE,
    titulo VARCHAR(180) NOT NULL,
    autor VARCHAR(120) NOT NULL,
    genero ENUM('Ficcao', 'Tecnico', 'Desenvolvimento Pessoal') NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL CHECK (preco_unitario > 0),
    paginas INT NOT NULL CHECK (paginas > 0)
);

-- ----------------------------------------------------------------------------
-- 3. SETOR DE FORNECEDORES (Editoras e Distribuidoras)
-- ----------------------------------------------------------------------------
CREATE TABLE fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,
    telefone_contato VARCHAR(20) NOT NULL,
    cidade_uf VARCHAR(80) NOT NULL
);

CREATE TABLE livro_fornecedor (
    id_fornecedor INT NOT NULL,
    id_livro INT NOT NULL,
    custo_aquisicao DECIMAL(10,2) NOT NULL CHECK (custo_aquisicao > 0),
    lote_fornecido INT NOT NULL CHECK (lote_fornecido > 0),
    PRIMARY KEY (id_fornecedor, id_livro),
    CONSTRAINT fk_lf_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor),
    CONSTRAINT fk_lf_livro FOREIGN KEY (id_livro) REFERENCES livro(id_livro)
);

-- ----------------------------------------------------------------------------
-- 4. SETOR DE ESTOQUE (Setor Adicional 1)
-- ----------------------------------------------------------------------------
CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    setor_armazenamento VARCHAR(100) NOT NULL,
    responsavel_estoque VARCHAR(100) NOT NULL
);

CREATE TABLE livro_estoque (
    id_livro INT NOT NULL,
    id_estoque INT NOT NULL,
    quantidade_disponivel INT NOT NULL DEFAULT 0 CHECK (quantidade_disponivel >= 0),
    PRIMARY KEY (id_livro, id_estoque),
    CONSTRAINT fk_le_livro FOREIGN KEY (id_livro) REFERENCES livro(id_livro),
    CONSTRAINT fk_le_estoque FOREIGN KEY (id_estoque) REFERENCES estoque(id_estoque)
);

-- ----------------------------------------------------------------------------
-- 5. SETOR DE VENDAS (Equipe de Vendedores)
-- ----------------------------------------------------------------------------
CREATE TABLE vendedor (
    id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
    nome_vendedor VARCHAR(120) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    turno ENUM('Manha', 'Tarde', 'Integral') NOT NULL,
    percentual_comissao DECIMAL(4,2) NOT NULL DEFAULT 5.00 CHECK (percentual_comissao >= 0)
);

-- ----------------------------------------------------------------------------
-- 6. PEDIDOS, ITENS, PAGAMENTOS E SETOR DE EXPEDIÇÃO/ENTREGAS (Setor Adicional 2)
-- ----------------------------------------------------------------------------
CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_vendedor INT NOT NULL,
    status_pedido ENUM('Aguardando Pagamento', 'Confirmado', 'Em Separacao', 'Enviado', 'Entregue', 'Cancelado') NOT NULL DEFAULT 'Aguardando Pagamento',
    valor_frete DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (valor_frete >= 0),
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    CONSTRAINT fk_pedido_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor(id_vendedor)
);

CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_livro INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_venda_momento DECIMAL(10,2) NOT NULL CHECK (preco_venda_momento > 0),
    PRIMARY KEY (id_pedido, id_livro),
    CONSTRAINT fk_ip_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT fk_ip_livro FOREIGN KEY (id_livro) REFERENCES livro(id_livro)
);

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    forma_pagamento ENUM('Cartao Credito', 'Cartao Debito', 'Pix', 'Vale Cultura', 'Boleto') NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL CHECK (valor_pago > 0),
    status_pagamento ENUM('Aprovado', 'Pendente', 'Estornado') NOT NULL DEFAULT 'Pendente',
    CONSTRAINT fk_pag_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

CREATE TABLE entrega (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    codigo_rastreio VARCHAR(35) NOT NULL UNIQUE,
    transportadora VARCHAR(100) NOT NULL,
    status_entrega ENUM('Preparando Pacote', 'Coletado', 'Em Transito', 'Saiu para Entrega', 'Entregue') NOT NULL DEFAULT 'Preparando Pacote',
    previsao_entrega DATE NOT NULL,
    CONSTRAINT fk_entrega_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

-- ============================================================================
-- PERSISTÊNCIA DE DADOS PARA TESTES (DML)
-- ============================================================================

INSERT INTO cliente (tipo_cliente, email, endereco) VALUES
('PF', 'mariana.costa@email.com', 'Rua das Acacias, 45 - Sao Paulo/SP'),
('PF', 'lucas.almeida@email.com', 'Av. Brasil, 890 - Campinas/SP'),
('PJ', 'compras@escolasaber.com.br', 'Rua do Conhecimento, 300 - Guarulhos/SP'),
('PF', 'fernanda.rocha@email.com', 'Rua Ipê Roxo, 112 - Santo Andre/SP');

INSERT INTO cliente_pf (id_cliente, cpf, nome_completo, data_nascimento) VALUES
(1, '11122233344', 'Mariana Costa', '1995-03-20'),
(2, '55566677788', 'Lucas Almeida', '1990-08-12'),
(4, '99988877766', 'Fernanda Rocha', '1998-01-30');

INSERT INTO cliente_pj (id_cliente, cnpj, razao_social, nome_fantasia) VALUES
(3, '12345678000190', 'Instituto Educacional Saber LTDA', 'Escola Saber');

INSERT INTO livro (isbn, titulo, autor, genero, preco_unitario, paginas) VALUES
('9788535914849', '1984', 'George Orwell', 'Ficcao', 54.90, 416),
('9788575227268', 'Introducao a Ciencia de Dados', 'Joel Grus', 'Tecnico', 115.00, 336),
('9788543102146', 'O Poder do Habito', 'Charles Duhigg', 'Desenvolvimento Pessoal', 64.90, 408),
('9788550804606', 'Arquitetura Limpa', 'Robert C. Martin', 'Tecnico', 129.90, 432),
('9788532530783', 'Duna', 'Frank Herbert', 'Ficcao', 98.00, 680),
('9788543108650', 'Habitos Atomicos', 'James Clear', 'Desenvolvimento Pessoal', 69.90, 320);

INSERT INTO fornecedor (razao_social, cnpj, telefone_contato, cidade_uf) VALUES
('Editora Horizonte Cultural SA', '22111333000145', '1133445566', 'Sao Paulo - SP'),
('TechBooks Distribuidora LTDA', '33222444000156', '1144556677', 'Barueri - SP'),
('Nova Mente Publicacoes ME', '44333555000167', '2122334455', 'Rio de Janeiro - RJ');

INSERT INTO livro_fornecedor (id_fornecedor, id_livro, custo_aquisicao, lote_fornecido) VALUES
(1, 1, 28.00, 100),
(2, 2, 65.00, 60),
(3, 3, 32.00, 80),
(2, 4, 72.00, 50),
(1, 5, 52.00, 70),
(3, 6, 35.00, 90);

INSERT INTO estoque (setor_armazenamento, responsavel_estoque) VALUES
('Ala A - Literatura Geral', 'Ricardo Mendes'),
('Ala B - Tecnologia e Negocios', 'Patricia Nogueira');

INSERT INTO livro_estoque (id_livro, id_estoque, quantidade_disponivel) VALUES
(1, 1, 45),
(5, 1, 30),
(2, 2, 22),
(4, 2, 18),
(3, 1, 40),
(6, 2, 55);

INSERT INTO vendedor (nome_vendedor, cpf, turno, percentual_comissao) VALUES
('Camila Ferreira', '10203040501', 'Manha', 6.00),
('Rafael Oliveira', '20304050602', 'Tarde', 5.50),
('Beatriz Santos', '30405060703', 'Integral', 7.00);

INSERT INTO pedido (id_cliente, id_vendedor, status_pedido, valor_frete) VALUES
(1, 1, 'Entregue', 12.00),
(1, 2, 'Enviado', 10.00),
(3, 3, 'Confirmado', 25.00),
(2, 1, 'Em Separacao', 15.00),
(3, 3, 'Entregue', 0.00);

INSERT INTO item_pedido (id_pedido, id_livro, quantidade, preco_venda_momento) VALUES
(1, 1, 2, 54.90),
(1, 3, 1, 64.90),
(2, 5, 1, 98.00),
(3, 2, 5, 115.00),
(3, 4, 3, 129.90),
(4, 6, 2, 69.90),
(5, 1, 10, 54.90);

INSERT INTO pagamento (id_pedido, forma_pagamento, valor_pago, status_pagamento) VALUES
(1, 'Pix', 100.00, 'Aprovado'),
(1, 'Vale Cultura', 86.70, 'Aprovado'),
(2, 'Cartao Credito', 108.00, 'Aprovado'),
(3, 'Boleto', 989.70, 'Aprovado'),
(4, 'Cartao Debito', 154.80, 'Aprovado'),
(5, 'Pix', 549.00, 'Aprovado');

INSERT INTO entrega (id_pedido, codigo_rastreio, transportadora, status_entrega, previsao_entrega) VALUES
(1, 'ML100200300BR', 'Correios', 'Entregue', '2026-12-10'),
(2, 'ML400500600BR', 'Loggi', 'Em Transito', '2026-12-18'),
(3, 'ML700800900BR', 'Jadlog', 'Preparando Pacote', '2026-12-20'),
(4, 'ML111222333BR', 'Loggi', 'Preparando Pacote', '2026-12-19'),
(5, 'ML444555666BR', 'Transportadora Express', 'Entregue', '2026-12-08');


-- CONSULTAS DOS DADOS
-- PERGUNTA 1: Quais livros dos gêneros 'Tecnico' ou 'Ficcao' custam mais de R$ 60,00,
-- ordenados do mais caro para o mais barato?
-- Cláusulas: SELECT, WHERE, ORDER BY
SELECT
    isbn,
    titulo,
    autor,
    genero,
    preco_unitario
FROM livro
WHERE genero IN ('Tecnico', 'Ficcao')
  AND preco_unitario > 60.00
ORDER BY preco_unitario DESC;

-- PERGUNTA 2: Qual é a margem de lucro unitária (preço de venda - custo) e o
-- percentual de lucro de cada livro fornecido para a livraria?
-- Cláusulas: Expressões com atributos derivados, INNER JOIN, ORDER BY
SELECT
    l.titulo,
    l.genero,
    f.razao_social AS editora_fornecedora,
    lf.custo_aquisicao,
    l.preco_unitario AS preco_venda,
    (l.preco_unitario - lf.custo_aquisicao) AS lucro_unitario,
    ROUND(((l.preco_unitario - lf.custo_aquisicao) / lf.custo_aquisicao) * 100, 2) AS margem_percentual
FROM livro l
INNER JOIN livro_fornecedor lf ON l.id_livro = lf.id_livro
INNER JOIN fornecedor f ON lf.id_fornecedor = f.id_fornecedor
ORDER BY margem_percentual DESC;

-- PERGUNTA 3: Quais vendedores da equipe de vendas geraram mais de R$ 300,00
-- em vendas de livros e quanto cada um receberá de comissão?
-- Cláusulas: JOIN, atributos derivados, GROUP BY, HAVING, ORDER BY
SELECT
    v.id_vendedor,
    v.nome_vendedor,
    v.turno,
    COUNT(DISTINCT p.id_pedido) AS qtd_pedidos,
    SUM(ip.quantidade * ip.preco_venda_momento) AS total_vendido,
    ROUND(SUM(ip.quantidade * ip.preco_venda_momento) * (v.percentual_comissao / 100), 2) AS comissao_estimada
FROM vendedor v
INNER JOIN pedido p ON v.id_vendedor = p.id_vendedor
INNER JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY v.id_vendedor, v.nome_vendedor, v.turno, v.percentual_comissao
HAVING SUM(ip.quantidade * ip.preco_venda_momento) > 300.00
ORDER BY total_vendido DESC;

-- PERGUNTA 4: Quantos pedidos cada cliente (PF ou PJ) realizou e qual o valor total
-- já aprovado em pagamentos por cliente?
-- Cláusulas: LEFT JOIN, INNER JOIN, COALESCE, GROUP BY, ORDER BY
SELECT
    c.id_cliente,
    c.tipo_cliente,
    COALESCE(pf.nome_completo, pj.nome_fantasia) AS nome_cliente,
    COUNT(DISTINCT p.id_pedido) AS total_pedidos,
    SUM(pag.valor_pago) AS total_pago
FROM cliente c
LEFT JOIN cliente_pf pf ON c.id_cliente = pf.id_cliente
LEFT JOIN cliente_pj pj ON c.id_cliente = pj.id_cliente
INNER JOIN pedido p ON c.id_cliente = p.id_cliente
INNER JOIN pagamento pag ON p.id_pedido = pag.id_pedido
WHERE pag.status_pagamento = 'Aprovado'
GROUP BY c.id_cliente, c.tipo_cliente, nome_cliente
ORDER BY total_pago DESC;

-- PERGUNTA 5: Qual a visão operacional completa por gênero literário:
-- estoque total disponível, setor de armazenagem e responsável?
-- Cláusulas: INNER JOIN, GROUP BY, HAVING, ORDER BY
SELECT
    l.genero,
    e.setor_armazenamento,
    e.responsavel_estoque,
    COUNT(l.id_livro) AS titulos_no_setor,
    SUM(le.quantidade_disponivel) AS total_exemplares
FROM livro l
INNER JOIN livro_estoque le ON l.id_livro = le.id_livro
INNER JOIN estoque e ON le.id_estoque = e.id_estoque
GROUP BY l.genero, e.setor_armazenamento, e.responsavel_estoque
HAVING SUM(le.quantidade_disponivel) >= 40
ORDER BY total_exemplares DESC;

-- PERGUNTA 6: Relatório integrado de pedidos: cliente, vendedor responsável,
-- livros comprados, formas de pagamento utilizadas e status da entrega.
-- Cláusulas: Múltiplos JOINs, GROUP_CONCAT, GROUP BY
SELECT
    p.id_pedido,
    COALESCE(pf.nome_completo, pj.razao_social) AS cliente,
    v.nome_vendedor AS vendedor_responsavel,
    GROUP_CONCAT(DISTINCT CONCAT(l.titulo, ' (', ip.quantidade, 'x)') SEPARATOR '; ') AS itens_comprados,
    GROUP_CONCAT(DISTINCT pag.forma_pagamento SEPARATOR ' + ') AS meios_pagamento,
    ent.transportadora,
    ent.codigo_rastreio,
    ent.status_entrega
FROM pedido p
INNER JOIN cliente c ON p.id_cliente = c.id_cliente
LEFT JOIN cliente_pf pf ON c.id_cliente = pf.id_cliente
LEFT JOIN cliente_pj pj ON c.id_cliente = pj.id_cliente
INNER JOIN vendedor v ON p.id_vendedor = v.id_vendedor
INNER JOIN item_pedido ip ON p.id_pedido = ip.id_pedido
INNER JOIN livro l ON ip.id_livro = l.id_livro
INNER JOIN pagamento pag ON p.id_pedido = pag.id_pedido
INNER JOIN entrega ent ON p.id_pedido = ent.id_pedido
GROUP BY
    p.id_pedido, cliente, v.nome_vendedor,
    ent.transportadora, ent.codigo_rastreio, ent.status_entrega
ORDER BY p.id_pedido;