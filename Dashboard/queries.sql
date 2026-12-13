SELECT pickup_day, trips, revenue, avg_dist
FROM team02.team02_amtarkhanov_daily
ORDER BY pickup_day;

SELECT z.borough, count(*) AS trips, avg(t.trip_distance) AS avg_dist
FROM team02.team02_amtarkhanov_taxi t
JOIN public.taxi_zones z ON t.pickup_zone_id = z.location_id
GROUP BY z.borough ORDER BY trips DESC;

SELECT vendor_id, count(*) AS trips, avg(passenger_count) AS avg_pass, avg(amount_cents) AS avg_amount
FROM team02.team02_amtarkhanov_taxi
GROUP BY vendor_id ORDER BY vendor_id;