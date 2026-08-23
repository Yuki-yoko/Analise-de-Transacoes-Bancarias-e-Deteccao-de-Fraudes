# Análise de Transações Bancárias e Detecção de Fraudes em MYSQL

## Sobre o Projeto

Este projeto tem como objetivo explorar e analisar um conjunto de dados de transações bancárias para identificar padrões de comportamento financeiro, características das transações e possíveis comportamentos suspeitos.

A análise foi realizada utilizando **MySQL**, aplicando conceitos de SQL para responder a diferentes perguntas de negócio e investigar padrões relacionados às transações, contas, tentativas de login, duração das transações e comportamentos potencialmente anômalos.

Além da análise exploratória dos dados, o projeto também apresenta uma abordagem de **detecção de anomalias**, utilizando regras definidas com SQL para identificar comportamentos suspeitos e criar um **Fraud Risk Score**.

O projeto faz parte do meu portfólio pessoal e tem como objetivo praticar e desenvolver habilidades em **SQL, análise de dados e identificação de padrões suspeitos em transações financeiras**.

O dataset utilizado neste projeto foi obtido no Kaggle:

[Bank Transaction Dataset for Fraud Detection](https://www.kaggle.com/datasets/valakhorasani/bank-transaction-dataset-for-fraud-detection)

---

## Objetivos do Projeto

Os principais objetivos deste projeto são:

- Explorar o comportamento das transações bancárias.
- Analisar os valores das transações.
- Identificar padrões relacionados aos tipos de transação.
- Analisar o comportamento das diferentes contas.
- Investigar diferentes cidades, dispositivos e endereços IP utilizados pelas contas.
- Analisar as tentativas de login antes das transações.
- Analisar a duração das transações.
- Identificar possíveis comportamentos anômalos.
- Criar regras para identificação de transações potencialmente suspeitas.
- Desenvolver um **Fraud Risk Score** utilizando SQL.
- Classificar contas de acordo com o nível de risco.
- Praticar conceitos de SQL aplicados à análise de dados.

---

## Sobre os Dados

O dataset utilizado neste projeto foi obtido no **Kaggle** e contém informações sobre transações bancárias, contas, clientes, dispositivos, endereços IP, localização e comportamento de acesso.

O conjunto de dados possui **2.512 registros**, contendo informações relacionadas às transações financeiras e aos clientes.

Entre as principais informações disponíveis estão:

- Identificação da transação.
- Identificação da conta.
- Valor da transação.
- Data e hora da transação.
- Tipo de transação.
- Localização.
- Dispositivo utilizado.
- Endereço IP.
- Comerciante.
- Canal da transação.
- Idade do cliente.
- Profissão do cliente.
- Duração da transação.
- Número de tentativas de login.
- Saldo da conta.
- Data da transação anterior.

### Dicionário de Dados

| Coluna | Descrição | Tipo de Dado |
|---|---|---|
| `transaction_id` | Identificador único da transação | VARCHAR(20) |
| `account_id` | Identificador da conta | VARCHAR(20) |
| `transaction_amount` | Valor da transação | DECIMAL(10, 2) |
| `transaction_date` | Data e hora da transação | DATETIME |
| `transaction_type` | Tipo da transação | VARCHAR(10) |
| `location` | Localização onde a transação ocorreu | VARCHAR(30) |
| `device_id` | Identificador do dispositivo utilizado | VARCHAR(30) |
| `ip_address` | Endereço IP utilizado na transação | VARCHAR(30) |
| `merchant_id` | Identificador do comerciante | VARCHAR(10) |
| `channel` | Canal utilizado na transação | VARCHAR(20) |
| `customer_age` | Idade do cliente | INT |
| `customer_occupation` | Profissão do cliente | VARCHAR(20) |
| `transaction_duration` | Duração da transação em segundos | INT |
| `login_attempts` | Número de tentativas de login antes da transação | INT |
| `account_balance` | Saldo da conta após a transação | DECIMAL(10, 2) |
| `previous_transaction_date` | Data da transação anterior | DATETIME |

---

## Tecnologias Utilizadas

- **MySQL**
- **SQL**
- **CSV**
- **Git**
- **GitHub**

---

# Processo de Análise

## 1. Preparação dos Dados

A primeira etapa consistiu na criação do banco de dados e da tabela responsável pelo armazenamento das transações bancárias.

As principais atividades realizadas foram:

- Criação do banco de dados.
- Criação da tabela `transaction`.
- Definição dos tipos de dados das colunas.
- Definição da chave primária.
- Importação dos dados do arquivo CSV.
- Verificação dos dados.
- Verificação dos valores nulos.

A tabela foi criada utilizando diferentes tipos de dados de acordo com as características de cada atributo.

A coluna `transaction_id` foi definida como **chave primária**, garantindo que cada transação possua um identificador único.

---

## 2. Análise Geral dos Dados

Após a preparação dos dados, foram realizadas consultas para obter uma visão geral do dataset.

As análises realizadas foram:

1. Quantas transações existem no dataset?
2. Quantas contas diferentes existem?
3. Quantos canais de transação existem?
4. Qual é o período abrangido pelos dados?
5. Qual é o valor total movimentado?

Essas consultas permitem compreender o tamanho do conjunto de dados, a quantidade de contas e canais existentes, o período analisado e o volume financeiro movimentado.

---

## 3. Análise das Transações

Nesta etapa foram analisadas características relacionadas aos valores e tipos das transações.

As consultas foram utilizadas para responder:

1. Qual é o valor médio das transações?
2. Qual é a maior transação realizada?
3. Qual é a quantidade de transações por tipo?
4. Qual tipo de transação movimenta mais dinheiro?
5. Qual tipo de transação possui o maior valor médio?

Essa análise permite identificar padrões relacionados ao comportamento financeiro das transações.

---

## 4. Análise por Conta

Como o dataset possui diversas transações associadas a cada `account_id`, foram realizadas análises específicas por conta.

As consultas investigaram:

1. Qual conta possui o maior saldo?
2. Qual conta apresentou a maior variação de saldo?
3. Quais contas realizaram transações em diferentes cidades?
4. Quais contas utilizaram diferentes dispositivos?
5. Quais contas utilizaram diferentes endereços IP?

Para analisar a variação do saldo, foi utilizada a função de janela `LAG()`, permitindo comparar o saldo atual com o saldo da transação anterior da mesma conta.

---

## 5. Análise de Login

As tentativas de login foram utilizadas como um possível indicador de comportamento anômalo.

As consultas foram utilizadas para investigar:

1. Qual é a média de tentativas de login?
2. Quais transações ocorreram após muitas tentativas de login?
3. Existe relação entre quantidade de tentativas e valor da transação?

Para a análise de transações após muitas tentativas de login, foi considerado como comportamento suspeito um número de **3 ou mais tentativas de login**.

---

# 7. Detecção de Anomalias

Uma das principais etapas do projeto foi a criação de regras para identificar possíveis comportamentos suspeitos nas transações.

Foram definidas **6 regras de detecção de anomalias**, nas quais cada comportamento identificado adiciona **+1 ponto** ao risco da transação ou da conta.

### Regra 1 — Transação muito acima da média

A transação recebe **+1 ponto** quando:

`TransactionAmount > média geral das transações`

Essa regra identifica transações com valores superiores ao valor médio observado no dataset, podendo indicar um comportamento financeiro fora do padrão.

### Regra 2 — Muitas tentativas de login

A transação recebe **+1 ponto** quando:

`LoginAttempts >= 5`

Um número elevado de tentativas de login pode indicar tentativas de acesso indevido ou comportamento suspeito relacionado à conta.

### Regra 3 — Mudança de localização

A conta recebe **+1 ponto** quando realiza transações em **cidades diferentes em um curto intervalo de tempo**.

Essa regra busca identificar mudanças de localização que podem ser incompatíveis com o comportamento esperado de uma conta.

### Regra 4 — Mudança de dispositivo

A conta recebe **+1 ponto** quando utiliza **vários `DeviceID`** para realizar transações.

A utilização de diferentes dispositivos pode representar um comportamento legítimo, mas também pode ser um indicador de acesso não autorizado à conta.

### Regra 5 — Mudança de IP

A conta recebe **+1 ponto** quando utiliza **diferentes endereços IP** para realizar transações.

Essa regra busca identificar alterações no endereço de origem das transações que possam indicar um comportamento incomum.

### Regra 6 — Transação muito rápida

A transação recebe **+1 ponto** quando ocorre menos de **180 segundos** após a transação anterior da mesma conta.

Para identificar a transação anterior, foi utilizada a função `LAG()`.

Para calcular a diferença de tempo entre as transações, foi utilizada a função `TIMESTAMPDIFF()`.

Essa regra permite identificar transações realizadas em um intervalo de tempo muito curto, o que pode representar um comportamento suspeito.

---

# 8. Fraud Risk Score

Com base nas regras de detecção de anomalias, foi criado um **Fraud Risk Score** utilizando `CASE`.

Cada comportamento suspeito identificado adiciona **1 ponto** ao risco:

| Comportamento | Pontuação |
|---|---:|
| TransactionAmount acima da média | +1 |
| LoginAttempts >= 5 | +1 |
| Mudança de localização | +1 |
| Utilização de vários DeviceID | +1 |
| Utilização de vários endereços IP | +1 |
| Transação realizada em menos de 180 segundos | +1 |

Dessa forma, quanto maior a quantidade de comportamentos suspeitos identificados, maior será o `risk_score` da conta.

O risco acumulado de cada conta é calculado utilizando:

`SUM(risk_points)`

em conjunto com:

`GROUP BY account_id`

As contas são então classificadas de acordo com o seu `risk_score`:

| Risk Score | Risk Level |
|---:|---|
| 0–1 | LOW |
| 2–3 | MEDIUM |
| 4+ | HIGH |

Essa classificação permite transformar diferentes indicadores de comportamento suspeito em uma **métrica única de risco**, facilitando a identificação das contas que apresentam maior potencial de atividade fraudulenta.

---

# 9. Análise de Risco

Após a criação do Fraud Risk Score, foram realizadas análises para responder a perguntas de negócio relacionadas ao risco.

1. Contas com maior quantidade de comportamentos suspeitos - Identificar quais contas apresentam os maiores valores de `risk_score`.

2. Transações com maior risco - Identificar as transações que apresentam maior quantidade de indicadores suspeitos.

3. Canal com maior quantidade de transações suspeitas - Agrupar as transações que apresentam pelo menos um comportamento suspeito por `channel` para identificar qual canal concentra a maior quantidade dessas transações.

---

# Perguntas de Negócio

As consultas SQL foram desenvolvidas para responder às seguintes perguntas.

## Análise Geral

1. Quantas transações existem no dataset?
2. Quantas contas diferentes existem?
3. Quantos canais de transação existem?
4. Qual é o período abrangido pelos dados?
5. Qual é o valor total movimentado?

---

## Análise das Transações

1. Qual é o valor médio das transações?
2. Qual é a maior transação realizada?
3. Qual é a quantidade de transações por tipo?
4. Qual tipo de transação movimenta mais dinheiro?
5. Qual tipo de transação possui o maior valor médio?

---

## Análise por Conta

1. Qual conta possui o maior saldo?
2. Qual conta apresentou a maior variação de saldo?
3. Quais contas realizaram transações em diferentes cidades?
4. Quais contas utilizaram diferentes dispositivos?
5. Quais contas utilizaram diferentes endereços IP?

---

## Análise de Login

1. Qual é a média de tentativas de login?
2. Quais transações ocorreram após muitas tentativas de login?
3. Existe relação entre quantidade de tentativas e valor da transação?

---

## Análise da Duração da Transação

1. Qual é a duração média das transações?
2. Qual canal possui maior duração média?
3. Quais transações possuem duração muito acima da média?

---

## Detecção de Anomalias

As regras de detecção de anomalias foram utilizadas para identificar:

1. Transações com valores acima da média.
2. Transações realizadas após muitas tentativas de login.
3. Transações realizadas em um intervalo inferior a 180 segundos da transação anterior.

---

## Análise de Risco

1. Quais contas apresentam maior quantidade de comportamentos suspeitos?
2. Quais transações apresentam maior risco?
3. Qual canal apresenta maior quantidade de transações suspeitas?

---

# Conceitos de SQL Utilizados

Durante o desenvolvimento do projeto, foram utilizados diversos conceitos de SQL, incluindo:

- `SELECT`
- `WHERE`
- `GROUP BY`
- `ORDER BY`
- `HAVING`
- `CASE`
- `WITH`
- CTEs (Common Table Expressions)
- Subqueries
- Funções de agregação
- `SUM()`
- `AVG()`
- `COUNT()`
- `MAX()`
- `MIN()`
- `COUNT(DISTINCT)`
- `LAG()`
- `PARTITION BY`
- `TIMESTAMPDIFF()`
- Funções de data e hora
- `ALTER TABLE`
- Chave primária
- Agregação e comparação de dados
- Classificação de dados
- Detecção de anomalias
- Criação de métricas de risco

---

# Estrutura do Projeto

```text
Analise-de-Transacoes-Bancarias-e-Deteccao-de-Fraudes/
│
├── data/
│   └── bank_transactions_data.csv
│
├── sql/
│   └── bank_transaction_code.sql
│
└── README.md
```

---

## Autor

Cristina Yuki Yokomizo

🤝 Contribuições são sempre bem-vindas!
