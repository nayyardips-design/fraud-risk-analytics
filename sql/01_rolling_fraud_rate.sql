-- Fraud Analytics Project
-- Week 2: Query 1
-- 3-Hour Rolling Fraud Rate by Behavioural Risk Segment

use fraud_analytics;

-- Step 1: Aggregate transactions by segment and hour

with segment_hour as(
  select
      risk_segment,
      hour_index,
      count(*) as txn_count,
      sum(is_fraud) as fraud_count,
      sum(
          case
              when is_fraud = 1 then amount
              else 0
              end ) as fraud_amount
  from fraud_txn
  group by risk_segment, hour_index)
  
-- Step 2: Calculate rolling 3-hour fraud metrics
select 
    risk_segment,
    hour_index,
    hour_index % 24 as hour_of_day,
    txn_count,
    fraud_count,
    
    round(
       fraud_count *1.0 / txn_count,6)
       as hourly_fraud_rate,
       
	sum(txn_count) over w3 as txn_3h,
    
    sum(fraud_count) over w3 as fraud_3h,
    
    round(
        sum(fraud_count) over w3 * 1.0 /
        nullif(sum(txn_count) over w3 ,0),6)
        as rolling_3h_fraud_rate,
        
     round(
         avg(fraud_count *1.0 /txn_count) over w3,6)
         as rolling_3h_avg_of_rates,
         
     sum(fraud_amount) over w3 as fraud_loss_3h
     
from segment_hour
window w3 as(
       partition by risk_segment
       order by hour_index
       range between 2 preceding and current row)
       
 order by risk_segment, hour_index;
 
 
-- Follow-up Analysis:
-- Find the highest rolling 3-hour fraud rate for each segment

with segment_hour as(
    select 
         risk_segment,
         hour_index,
         count(*) as txn_count,
         sum(is_fraud) as fraud_count
    from fraud_txn
    group by risk_segment,hour_index),
    
rolling_analysis as(
   select 
       risk_segment,
       hour_index,
       sum(txn_count) over w3 as txn_3h,
       sum(fraud_count) over w3 fraud_3h,
       round(
           sum(fraud_count) over w3 * 1.0 / 
           nullif(sum(txn_count) over w3,0),6) 
           as rolling_3h_fraud_rate
    from segment_hour
    
    window w3 as(
            partition by risk_segment
            order by hour_index
            range between 2 preceding and current row)
            ),
ranked_segments as (
     select *,
         row_number() over(
         partition by risk_segment
         order by rolling_3h_fraud_rate desc) as rn
         
     from rolling_analysis
     where txn_3h >=100)
     
select *
from ranked_segments
where rn = 1
order by rolling_3h_fraud_rate desc;
