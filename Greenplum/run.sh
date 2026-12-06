cp /srv/gpfdist/taxi_small.csv /srv/gpfdist/team02/team02_amtarkhanov_taxi.csv
psql -f ./pipeline.sql
rm -f /srv/gpfdist/team02/team02_amtarkhanov_taxi.csv
