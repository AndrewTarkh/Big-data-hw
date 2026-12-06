DROP EXTERNAL TABLE IF EXISTS team02.team02_amtarkhanov_ext;

CREATE EXTERNAL TABLE team02.team02_amtarkhanov_ext (
    pickup_day      DATE,
    pickup_zone_id  INT,
    passenger_count FLOAT,
    trip_distance   FLOAT,
    amount_cents    BIGINT,
    vendor_id       INT,
    pickup_at       TIMESTAMP,
    dropoff_at      TIMESTAMP
) LOCATION ('gpfdist://team-05-en:8081/team02/team02_amtarkhanov_taxi.csv') FORMAT 'CSV' (HEADER);

SELECT count(*) FROM team02.team02_amtarkhanov_ext;

DROP TABLE IF EXISTS team02.team02_amtarkhanov_taxi;

CREATE TABLE team02.team02_amtarkhanov_taxi (LIKE team02.team02_amtarkhanov_ext) DISTRIBUTED BY (pickup_zone_id);

INSERT INTO team02.team02_amtarkhanov_taxi SELECT * FROM team02.team02_amtarkhanov_ext;

SELECT count(*) FROM team02.team02_amtarkhanov_taxi;

SELECT gp_segment_id, count(*) AS cnt FROM team02.team02_amtarkhanov_taxi
GROUP BY gp_segment_id ORDER BY gp_segment_id;

SELECT z.borough, z.zone, count(*) AS trips, sum(t.amount_cents) AS revenue, avg(t.trip_distance) AS avg_dist
FROM team02.team02_amtarkhanov_taxi t
JOIN public.taxi_zones z ON t.pickup_zone_id = z.location_id
GROUP BY z.borough, z.zone ORDER BY trips DESC LIMIT 10;

SELECT vendor_id, count(*) AS trips, avg(passenger_count) AS avg_pass, avg(amount_cents) AS avg_amount
FROM team02.team02_amtarkhanov_taxi
GROUP BY vendor_id ORDER BY vendor_id;

DROP TABLE IF EXISTS team02.team02_amtarkhanov_daily;

CREATE TABLE team02.team02_amtarkhanov_daily AS
SELECT pickup_day, count(*) AS trips, sum(amount_cents) AS revenue, avg(trip_distance) AS avg_dist
FROM team02.team02_amtarkhanov_taxi
GROUP BY pickup_day DISTRIBUTED BY (pickup_day);

SELECT * FROM team02.team02_amtarkhanov_daily ORDER BY pickup_day LIMIT 10;

ANALYZE team02.team02_amtarkhanov_taxi;
ANALYZE team02.team02_amtarkhanov_daily;

SELECT pg_size_pretty(pg_total_relation_size('team02.team02_amtarkhanov_taxi')) AS taxi_size, pg_size_pretty(pg_total_relation_size('team02.team02_amtarkhanov_daily')) AS daily_size;

DROP EXTERNAL TABLE team02.team02_amtarkhanov_ext;