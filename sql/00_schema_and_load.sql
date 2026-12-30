create database fraud_analytics;

use fraud_analytics;

# Create Fraud Transaction Table
create table fraud_txn(
  txn_id bigint primary key,
  time_seconds int not null,
  day_index smallint,
  hour_index smallint,
  hour_of_day smallint,
  amount decimal(12,2) not null,
  risk_segment varchar(10),
  is_fraud tinyint not null,
  fraud_probability decimal(8,6),
  risk_score decimal(6,2)
  );
  
# Create Segment Profile table
create table segment_profile(
    risk_segment varchar(10) primary key,
    txn_count int,
    fraud_count int,
    total_amount decimal(14,2),
    avg_amount decimal(12,4),
    fraud_loss decimal(14,2),
    avg_fraud_probability decimal(10,6),
    fraud_rate decimal(10,6),
    risk_lift decimal(10,4),
    risk_tier varchar(10)
    );

show tables;
USE fraud_analytics;

LOAD DATA LOCAL INFILE
'C:/Users/YourName/Documents/fraud-risk-analytics/data/processed/transactions_sql.csv'

INTO TABLE fraud_txn

FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS

(
    txn_id,
    time_seconds,
    day_index,
    hour_index,
    hour_of_day,
    amount,
    risk_segment,
    is_fraud,
    fraud_probability,
    risk_score
);

# Verify import 
SELECT COUNT(*) AS total_transactions
FROM fraud_txn;

LOAD DATA LOCAL INFILE
'C:/Users/YourName/Documents/fraud-risk-analytics/data/processed/segment_profile.csv'

INTO TABLE segment_profile

FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS

(
    risk_segment,
    txn_count,
    fraud_count,
    total_amount,
    avg_amount,
    fraud_loss,
    avg_fraud_probability,
    fraud_rate,
    risk_lift,
    risk_tier
);

# Verify both tables
SELECT COUNT(*) AS total_transactions
FROM fraud_txn;

SELECT COUNT(*) AS total_segments
FROM segment_profile;


# Create indexes
create index idx_txn_segment_hour
on fraud_txn (risk_segment,hour_index);

create index idx_txn_hour_of_day
on fraud_txn (hour_of_day);

create index idx_txn_probability
on fraud_txn (fraud_probability);

# Verify Segment Profile data
select count(*) as total_segments
from segment_profile;

select *
from segment_profile
order by fraud_loss desc;

# Top 5 High-Risk Segments
select 
   risk_segment,
   fraud_count,
   fraud_rate,
   fraud_loss,
   risk_lift,
   risk_tier
from segment_profile
where risk_tier = 'High'
order by fraud_rate desc
limit 5;   

# Top 5 Segments by Fraud Loss
select 
  risk_segment,
  fraud_count,
  fraud_loss,
  avg_amount,
  risk_tier
from segment_profile
order by fraud_loss desc
limit 5;

# Segment-wise Fraud Rate Analysis 
select 
   risk_segment,
   fraud_count,
   round(fraud_rate * 100,4) as fraud_rate_percentage,
   risk_tier,
   risk_lift
from segment_profile
order by fraud_rate desc;


# Final Data Validation
# Data Reconciliation
SELECT 
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS total_Fraud_count,
    SUM(CASE
        WHEN is_fraud = 1 THEN amount
        ELSE 0
    END) AS total_fraud_loss
FROM
    fraud_txn; 
   
SELECT COUNT(*) FROM fraud_txn;

SELECT COUNT(*) FROM segment_profile;
   
