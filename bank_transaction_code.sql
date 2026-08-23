CREATE DATABASE IF NOT EXISTS db_bank_transaction;

USE db_bank_transaction;

-- Criar uma nova tabela 
CREATE TABLE IF NOT EXISTS transaction(
	transaction_id VARCHAR(20) NOT NULL PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL,
    transaction_amount DECIMAL(10,2) NOT NULL,
    transaction_date DATETIME NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    location VARCHAR(30) NOT NULL,
    device_id VARCHAR(30) NOT NULL,
    ip_address VARCHAR(30) NOT NULL,
    merchant_id VARCHAR(10) NOT NULL,
    channel VARCHAR(20) NOT NULL,
    customer_age INT NOT NULL,
    customer_occupation VARCHAR(20) NOT NULL,
    transaction_duration INT NOT NULL,
    login_attempts INT NOT NULL,
    account_balance DECIMAL(10,2) NOT NULL,
    previous_transaction_date DATETIME NOT NULL
);

-- ------------------------------------------------------------------------------------
-- ------------------------ Análise Geral dos Dados -----------------------------------
-- Quantas transações existem no dataset?
SELECT 
	COUNT(*)
FROM transaction;

-- Quantas contas diferentes existem?
SELECT
	COUNT(DISTINCT(account_id))
FROM transaction;

-- Quantos canais de transação existem?
SELECT
	COUNT(DISTINCT(channel))
FROM transaction;

-- Qual é o período abrangido pelos dados?
SELECT 
	MIN(transaction_date) AS first_transaction,
    MAX(transaction_date) AS last_transaction
FROM transaction;

-- Qual é o valor total movimentado?
SELECT
	SUM(transaction_amount) AS total_transaction
FROM transaction;

-- -------------------------------------------------------------------------------------
-- -------------------------- Análise das Transações------------------------------------
-- Qual é o valor médio das transações?
SELECT
	AVG(transaction_amount) AS avg_transaction_amount
FROM transaction;

-- Qual é a maior transação realizada?
SELECT
	MAX(transaction_amount) AS max_transaction
FROM transaction;

-- Qual é a quantidade de transações por tipo?
SELECT
	transaction_type,
    COUNT(transaction_type) AS transaction_quantity
FROM transaction
GROUP BY transaction_type;

-- Qual tipo de transação movimenta mais dinheiro?
SELECT
	transaction_type,
    COUNT(transaction_type) AS transaction_quantity
FROM transaction
GROUP BY transaction_type
ORDER BY transaction_quantity DESC;

-- Qual tipo de transação possui o maior valor médio?
SELECT
	transaction_type,
    AVG(transaction_amount) as avg_transaction_amount
FROM transaction
GROUP BY transaction_type
ORDER BY avg_transaction_amount DESC;

-- -------------------------------------------------------------------------------------
-- --------------------------- Análise por Conta ---------------------------------------
-- Qual conta possui o maior saldo?
SELECT
    account_id,
    account_balance
FROM transaction
ORDER BY account_balance DESC
LIMIT 1;

-- Qual conta apresentou a maior variação de saldo?
WITH balance_changes AS (
    SELECT
        account_id,
        account_balance - LAG(account_balance) OVER (
            PARTITION BY account_id
            ORDER BY transaction_date
        ) AS balance_variation
    FROM transaction
)
SELECT
    account_id,
    MAX(ABS(balance_variation)) AS max_balance_variation
FROM balance_changes
GROUP BY account_id
ORDER BY max_balance_variation DESC
LIMIT 1;

-- Quais contas realizaram transações em diferentes cidades?
SELECT
    account_id,
    COUNT(DISTINCT location) AS quantity_distinct_locations
FROM transaction
GROUP BY account_id
HAVING COUNT(DISTINCT location) >= 2;

-- Quais contas utilizaram diferentes dispositivos?
SELECT
	account_id,
    COUNT(DISTINCT device_id) AS distinct_quanity_device
FROM transaction
GROUP BY account_id
HAVING COUNT(DISTINCT device_id)>= 2;

-- Quais contas utilizaram diferentes endereços IP?
SELECT
	account_id,
    COUNT(DISTINCT ip_address) AS quantity_of_distinct_ip
FROM transaction
GROUP BY account_id
HAVING COUNT(DISTINCT ip_address) >= 2;

-- ----------------------------------------------------------------------------------------
-- -------------------------------- Análise de Login---------------------------------------
-- Qual é a média de tentativas de login?
SELECT
	AVG(login_attempts) as avg_login_attempts
FROM transaction;

-- Quais transações ocorreram após muitas tentativas de login?
-- Vamos considerar "muitas tentativas" como 3
SELECT
	transaction_id,
    login_attempts
FROM transaction
HAVING login_attempts >= 3;

-- Existe relação entre quantidade de tentativas e valor da transação?
SELECT
	login_attempts,
    AVG(transaction_amount) AS avg_transaction_amount
FROM transaction
GROUP BY login_attempts
ORDER BY avg_transaction_amount DESC;

-- ----------------------------------------------------------------------------------------
-- ----------------------- Análise da Duração da Transação --------------------------------
-- Qual é a duração média das transações?
SELECT
	ROUND(AVG(transaction_duration),2) AS avg_transaction_duration
FROM transaction;

-- Qual canal possui maior duração média?
SELECT
	channel,
    AVG(transaction_duration) AS avg_transaction_duration
FROM transaction
GROUP BY channel
ORDER BY avg_transaction_duration
LIMIT 1;

-- Quais transações possuem duração muito acima da média?
SELECT
	transaction_id,
	transaction_amount
FROM transaction
GROUP BY transaction_id
HAVING transaction_amount > (SELECT AVG(transaction_amount) FROM transaction) ;

-- ----------------------------------------------------------------------------------------
-- ------------------------------- Fraud Risk Score ---------------------------------------

-- + 1 ponto → TransactionAmount acima da média
-- + 1 ponto → LoginAttempts >= 5
-- + 1 ponto → mudança de IP
-- + 1 ponto → mudança de dispositivo
-- + 1 ponto → localização diferente
-- + 1 ponto → transação muito próxima da anterior
WITH transaction_history AS (
    SELECT
        transaction_id,
        account_id,
        transaction_amount,
        login_attempts,
        transaction_date,

        LAG(transaction_date) OVER (
            PARTITION BY account_id
            ORDER BY transaction_date
        ) AS previous_transaction

    FROM transaction
),

transaction_analysis AS (
    SELECT
        *,
        TIMESTAMPDIFF(
            SECOND,
            previous_transaction,
            transaction_date
        ) AS seconds_since_previous

    FROM transaction_history
),

fraud_score AS (
    SELECT
        account_id,

        CASE
            WHEN transaction_amount > (
                SELECT AVG(transaction_amount)
                FROM transaction
            )
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN login_attempts > 5
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN seconds_since_previous < 180
            THEN 1
            ELSE 0
        END AS risk_points

    FROM transaction_analysis
),

account_risk AS (
    SELECT
        account_id,
        SUM(risk_points) AS risk_score
    FROM fraud_score
    GROUP BY account_id
)

SELECT
    account_id,
    risk_score,

    CASE
        WHEN risk_score BETWEEN 0 AND 1 THEN 'LOW'
        WHEN risk_score BETWEEN 2 AND 3 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS risk_level

FROM account_risk
ORDER BY account_id DESC;

-- ----------------------------------------------------------------------------------------
-- ------------------------------- Análise de Risco ---------------------------------------
-- Quais contas apresentam maior quantidade de comportamentos suspeitos?
WITH transaction_history AS (
    SELECT
        transaction_id,
        account_id,
        transaction_amount,
        login_attempts,
        transaction_date,

        LAG(transaction_date) OVER (
            PARTITION BY account_id
            ORDER BY transaction_date
        ) AS previous_transaction

    FROM transaction
),

transaction_analysis AS (
    SELECT
        *,
        TIMESTAMPDIFF(
            SECOND,
            previous_transaction,
            transaction_date
        ) AS seconds_since_previous

    FROM transaction_history
),

fraud_score AS (
    SELECT
        account_id,

        CASE
            WHEN transaction_amount > (
                SELECT AVG(transaction_amount)
                FROM transaction
            )
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN login_attempts > 5
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN seconds_since_previous < 180
            THEN 1
            ELSE 0
        END AS risk_points

    FROM transaction_analysis
),

account_risk AS (
    SELECT
        account_id,
        SUM(risk_points) AS risk_score
    FROM fraud_score
    GROUP BY account_id
)

SELECT 
	account_id,
    risk_score
FROM account_risk
HAVING risk_score > 2;

-- Quais transações apresentam maior risco?
WITH transaction_history AS (
    SELECT
        transaction_id,
        account_id,
        transaction_amount,
        login_attempts,
        transaction_date,

        LAG(transaction_date) OVER (
            PARTITION BY account_id
            ORDER BY transaction_date
        ) AS previous_transaction

    FROM transaction
),

transaction_analysis AS (
    SELECT
        *,
        TIMESTAMPDIFF(
            SECOND,
            previous_transaction,
            transaction_date
        ) AS seconds_since_previous

    FROM transaction_history
),

fraud_score AS (
    SELECT
        account_id,

        CASE
            WHEN transaction_amount > (
                SELECT AVG(transaction_amount)
                FROM transaction
            )
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN login_attempts > 5
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN seconds_since_previous < 180
            THEN 1
            ELSE 0
        END AS risk_points

    FROM transaction_analysis
),

account_risk AS (
    SELECT
        account_id,
        SUM(risk_points) AS risk_score
    FROM fraud_score
    GROUP BY account_id
),

account_level AS(SELECT
    account_id,
    risk_score,

    CASE
        WHEN risk_score BETWEEN 0 AND 1 THEN 'LOW'
        WHEN risk_score BETWEEN 2 AND 3 THEN 'MEDIUM'
        ELSE 'HIGH'
    END AS risk_level

FROM account_risk)

SELECT 
	account_id,
    risk_level
FROM account_level
HAVING risk_level = "HIGH";

-- Qual canal apresenta maior quantidade de transações suspeitas?
-- Qual canal apresenta maior quantidade de transações suspeitas?
WITH transaction_history AS (
    SELECT
        transaction_id,
        account_id,
        transaction_amount,
        login_attempts,
        transaction_date,
        channel,

        LAG(transaction_date) OVER (
            PARTITION BY account_id
            ORDER BY transaction_date
        ) AS previous_transaction

    FROM transaction
),

transaction_analysis AS (
    SELECT
        *,
        TIMESTAMPDIFF(
            SECOND,
            previous_transaction,
            transaction_date
        ) AS seconds_since_previous

    FROM transaction_history
),

fraud_score AS (
    SELECT
        transaction_id,
        channel,

        CASE
            WHEN transaction_amount > (
                SELECT AVG(transaction_amount)
                FROM transaction
            )
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN login_attempts > 5
            THEN 1
            ELSE 0
        END

        +

        CASE
            WHEN seconds_since_previous < 180
            THEN 1
            ELSE 0
        END AS risk_points

    FROM transaction_analysis
)

SELECT
    channel,
    COUNT(*) AS suspicious_transactions
FROM fraud_score
WHERE risk_points > 0
GROUP BY channel
ORDER BY suspicious_transactions DESC;