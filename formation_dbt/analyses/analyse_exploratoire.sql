-- describe 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' ; 

-- SELECT * from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' limit 5;
-- SELECT count(*) from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' l;

-- SELECT VendorID, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by VendorID;

-- SELECT RateCodeID, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by RateCodeID;

-- SELECT store_and_fwd_flag, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by store_and_fwd_flag;

-- SELECT payment_type, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by payment_type;

-- SELECT PULocationID, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by PULocationID;

-- SELECT DOLocationID, count(*) as trips_count 
-- from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet' 
-- group by DOLocationID;

-- identification du temps de trajet aberrant : tpep_pickup_datetime > tpep_dropoff_datetime
-- SELECT COUNT(*) as trips_count
-- FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
-- WHERE tpep_pickup_datetime > tpep_dropoff_datetime ;

-- SELECT *
-- FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
-- WHERE tpep_pickup_datetime > tpep_dropoff_datetime 
-- limit 10;

-- identificatioon du temps de trajet aberrant : trip_distance <= 0
--SELECT COUNT(*) as trips_count
--FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
--WHERE trip_distance <= 0;

-- SELECT *
-- FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
-- WHERE trip_distance < 0
-- limit 10;

-- SELECT *
-- FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
-- WHERE trip_distance = 0
-- limit 10;


-- identification du montant total aberrant : total_amount <= 0
--SELECT count(*) as trips_count
--FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
--WHERE total_amount <= 0;

--SELECT tpep_pickup_datetime, tpep_dropoff_datetime, trip_distance, total_amount
--FROM 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-11.parquet'
--WHERE total_amount < 0
--limit 10;

-- test sur la selection des variables à exclure : VendorID et RatecodeID
--SELECT * EXCLUDE (VendorID, RatecodeID) 
--from 'https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2024-12.parquet' 
--limit 5;


-- .read './analyses/analyse_exploratoire.sql'