# 📚 Projeto Lógico de Banco de Dados — Livraria MentesLeitoras
Este repositório contém o projeto lógico e físico de um banco de dados relacional desenvolvido para o cenário de e-commerce e vendas da livraria fictícia MentesLeitoras.

O projeto contempla a tradução do modelo conceitual/EER para o esquema relacional, aplicação de restrições de integridade, persistência de dados fictícios (`DML`) e consultas analíticas (`DQL`) voltadas para a tomada de decisão nos diferentes setores da empresa.

---
🎯 Contexto e Arquitetura dos Setores

Para refletir a operação completa da Livraria MentesLeitoras, o banco de dados foi estruturado integrando o catálogo literário a quatro setores operacionais principais:

Catálogo Literário (`livro`): Organização dos títulos vendidos com categorização estrita em três gêneros literários: `Ficcao`, `Tecnico` e `Desenvolvimento Pessoal`, incluindo ISBN único, autor, número de páginas e preço unitário.

Setor de Vendas (`vendedor`): Gerenciamento da equipe comercial (`Camila Ferreira`, `Rafael Oliveira`, `Beatriz Santos`), controlando turnos de trabalho (`Manha`, `Tarde`, `Integral`) e percentuais de comissão individual vinculados a cada pedido.

Setor de Fornecedores (`fornecedor` & `livro_fornecedor`): Controle de editoras e distribuidoras parceiras, registrando lotes fornecidos e custos de aquisição para apuração de margem de lucro.

Setor de Estoque (`estoque` & `livro_estoque`): Administração das alas de armazenagem física (Ala A - Literatura Geral e Ala B - Tecnologia e Negócios), seus respectivos responsáveis e o saldo atualizado de exemplares disponíveis.

Setor de Expedição e Entregas (`entrega`): Acompanhamento logístico pós-venda com transportadora, código de rastreio único, previsão de entrega e status em tempo real.

---
# 🧩 Refinamentos de Modelagem Lógica (EER)

Além da estrutura setorial, foram aplicados os seguintes refinamentos de regras de negócio:

1. Clientes Pessoa Física (`PF`) e Pessoa Jurídica (`PJ`) — Exclusividade Mútua
Solução: Implementada a especialização disjunta a partir da tabela supertipo `cliente` (contendo `tipo_cliente`, `email`, `endereco` e `data_cadastro`) para as tabelas subtipo `cliente_pf` (`cpf`, `nome_completo`, `data_nascimento`) e `cliente_pj` (`cnpj`, `razao_social`, `nome_fantasia`).
Garantia: Um cliente atua exclusivamente como consumidor individual (`PF`) ou institucional/corporativo (`PJ`, como escolas e empresas), nunca misturando ambos os cadastros.

3. Múltiplas Formas de Pagamento por Pedido
Solução: Relacionamento `1:N` entre `pedido` e `pagamento`.
Garantia: Permite que um mesmo pedido seja quitado combinando diferentes modalidades (ex.: parte paga via `Pix` e o restante com `Vale Cultura` ou `Cartao Credito`), mantendo o status individual de cada transação.

5. Rastreamento e Status Logístico
Solução: Relacionamento `1:1` entre `pedido` e `entrega` (via `id_pedido` com restrição `UNIQUE`).
Garantia: Cada pedido possui um código de rastreio exclusivo (`codigo_rastreio`) e histórico de status (`Preparando Pacote`, `Coletado`, `Em Transito`, `Saiu para Entrega`, `Entregue`).

---
🗂️ Estrutura do Repositório
```text
livraria-mentesleitoras-sql/
├── README.md                  # Documentação completa do projeto
└── MentesLeitoras_SQL.sql     # Script único contendo DDL, DML e DQL

---
`MentesLeitoras_SQL.sql`: Arquivo completo dividido em:

DDL (`CREATE DATABASE` / `CREATE TABLE`): Definição do esquema, chaves primárias (`PK`), estrangeiras (`FK`), chaves únicas (`UNIQUE`) e regras de validação (`ENUM`, `CHECK`, `NOT NULL`).

DML (`INSERT INTO`): Carga de dados fictícios consistentes para validar todos os relacionamentos (`1:1`, `1:N` e `N:M`).

DQL (`SELECT`): Consultas analíticas estruturadas para responder às perguntas de negócio.

---

# 📊 Perguntas de Negócio e Cláusulas SQL Utilizadas

As consultas presentes no script exploram todas as cláusulas fundamentais e avançadas da linguagem SQL (`SELECT`, `WHERE`, atributos derivados, `ORDER BY`, `GROUP BY`, `HAVING` e múltiplos `JOIN`s):

##	Pergunta de Negócio, Cláusulas e Recursos Demonstrados:

- 1 Quais livros dos gêneros Técnico ou Ficção custam mais de R$ 60,00, ordenados do mais caro para o mais barato?
`SELECT`, `WHERE` (`IN`, `AND`), `ORDER BY`

- 2 Qual a margem de lucro unitária e o percentual de lucro de cada livro adquirido junto às editoras fornecedoras?
Expressões matemáticas (atributos derivados), `ROUND`, `INNER JOIN`, `ORDER BY`

- 3	Quais vendedores ultrapassaram R$ 300,00 em vendas e qual o valor estimado de comissão de cada um?
`INNER JOIN`, atributos derivados, `GROUP BY`, `HAVING`, `SUM`, `COUNT`

- 4 Quantos pedidos cada cliente (`PF` ou `PJ`) realizou e qual o valor total já aprovado em pagamentos?
`LEFT JOIN`, `INNER JOIN`, `COALESCE`, `WHERE`, `GROUP BY`, `ORDER BY`

- 5	Qual o saldo total de exemplares por gênero literário e setor de armazenagem (filtrando setores com 40 ou mais livros)?
`INNER JOIN`, `GROUP BY`, `HAVING`, `SUM`, `COUNT`

- 6	Qual o relatório integrado de pedidos contendo cliente, vendedor, títulos comprados, meios de pagamento e rastreio?
Múltiplos `JOIN`s (`INNER` e `LEFT`), `GROUP_CONCAT`, `CONCAT`, `GROUP BY`

---

# 🚀Como Executar o Projeto

Clone o repositório:
```bash
   git clone https://github.com/seu-usuario/livraria-mentesleitoras-sql.git
   ```

Abra o ambiente SQL:

Inicie o MySQL Workbench ou DBeaver e conecte-se à sua instância do MySQL (versão 8.0 ou superior).

Execute o script:

Abra o arquivo `MentesLeitoras_SQL.sql` e execute-o integralmente. O script criará o banco de dados `mentes_leitoras`, estruturará todas as tabelas e restrições, inserirá os registros de teste e exibirá os resultados das 6 consultas de negócio.

---
👩‍💻 Autora
Desenvolvido por Betânia Batista — Conecte-se comigo no [LinkedIn](https://www.linkedin.com/in/betaniasb/) e acompanhe outros projetos no GitHub!
