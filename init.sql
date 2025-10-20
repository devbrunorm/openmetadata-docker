CREATE EXTENSION pg_stat_statements;

-- #################################################################
-- ### DDL (Data Definition Language) - Criação das Tabelas de Amostra
-- #################################################################

-- 1. Tabela: customers (Clientes)
-- Contém dados mestres sobre os clientes
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY, -- Chave Primária (Auto-incremento)
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    join_date DATE DEFAULT CURRENT_DATE,
    city VARCHAR(100)
);

COMMENT ON TABLE customers IS 'Tabela mestra de clientes. Contém informações básicas e de contacto.';
COMMENT ON COLUMN customers.customer_id IS 'Identificador único do cliente. Chave primária.';
COMMENT ON COLUMN customers.email IS 'Email do cliente. Usado para comunicações e login.';


-- 2. Tabela: products (Produtos)
-- Contém a lista de produtos vendidos
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    price NUMERIC(10, 2) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);

COMMENT ON TABLE products IS 'Catálogo de produtos da loja. Usado para detalhar os itens das vendas.';
COMMENT ON COLUMN products.price IS 'Preço unitário do produto na moeda local.';


-- 3. Tabela: sales (Vendas/Transações)
-- Contém as transações de vendas, ligando clientes e produtos
CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id), -- FK para clientes
    product_id INTEGER NOT NULL REFERENCES products(product_id),   -- FK para produtos
    sale_date TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    total_amount NUMERIC(10, 2) NOT NULL
);

COMMENT ON TABLE sales IS 'Tabela de factos transacionais. Regista cada venda realizada.';
COMMENT ON COLUMN sales.total_amount IS 'Valor total da linha de venda (quantidade * preço).';


-- #################################################################
-- ### DML (Data Manipulation Language) - Inserção de Dados de Amostra
-- #################################################################

-- 1. Inserir Clientes
INSERT INTO customers (first_name, last_name, email, join_date, city) VALUES
('Joao', 'Silva', 'joao.silva@exemplo.com', '2023-01-15', 'Porto'),
('Maria', 'Santos', 'maria.santos@exemplo.com', '2023-03-20', 'Lisboa'),
('Carlos', 'Ferreira', 'carlos.f@exemplo.com', '2024-05-10', 'Coimbra'),
('Ana', 'Rodrigues', 'ana.rodrigues@exemplo.com', '2022-11-01', 'Porto');


-- 2. Inserir Produtos
INSERT INTO products (product_name, category, price) VALUES
('T-shirt Basica', 'Vestuario', 19.99),
('Calças Jeans', 'Vestuario', 59.99),
('Smartwatch X', 'Eletronicos', 199.50),
('Acessorio XYZ', 'Acessorios', 5.00);


-- 3. Inserir Vendas (Usando os IDs que foram gerados automaticamente)
-- NOTA: Como usamos SERIAL, o PostgreSQL gera os IDs. 
-- Para a inserção de amostra, vamos buscar os IDs via SELECT.

-- Venda 1: Joao (ID 1) compra T-shirt (ID 1)
INSERT INTO sales (customer_id, product_id, quantity, total_amount) VALUES
((SELECT customer_id FROM customers WHERE email = 'joao.silva@exemplo.com'),
 (SELECT product_id FROM products WHERE product_name = 'T-shirt Basica'),
 2, 39.98); -- 2 * 19.99

-- Venda 2: Maria (ID 2) compra Smartwatch (ID 3)
INSERT INTO sales (customer_id, product_id, quantity, total_amount) VALUES
((SELECT customer_id FROM customers WHERE email = 'maria.santos@exemplo.com'),
 (SELECT product_id FROM products WHERE product_name = 'Smartwatch X'),
 1, 199.50);

-- Venda 3: Ana (ID 4) compra Calças Jeans (ID 2)
INSERT INTO sales (customer_id, product_id, quantity, total_amount) VALUES
((SELECT customer_id FROM customers WHERE email = 'ana.rodrigues@exemplo.com'),
 (SELECT product_id FROM products WHERE product_name = 'Calças Jeans'),
 1, 59.99);

-- Venda 4: Carlos (ID 3) compra Acessorio (ID 4)
INSERT INTO sales (customer_id, product_id, quantity, total_amount) VALUES
((SELECT customer_id FROM customers WHERE email = 'carlos.f@exemplo.com'),
 (SELECT product_id FROM products WHERE product_name = 'Acessorio XYZ'),
 5, 25.00);