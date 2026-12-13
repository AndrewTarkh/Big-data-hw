## Дашборд по данным.

## Подключение и запуск

```bash
ssh team02@171.22.73.82
psql

chmod +x run.sh
./run.sh
```
## Визуализации

################################################################
Название дашборда: team02_amtarkhanov_taxi_dashboard

Источники данных: team02.team02_amtarkhanov_taxi; team02.team02_amtarkhanov_daily; public.taxi_zones.

Добавленные визуализации:

Линейный/столбчатый график по дням (pickup_day → trips, revenue, avg_dist) на базе team02.team02_amtarkhanov_daily.

Бар-чарт по районам (borough → trips, avg_dist).

Сравнительная таблица / бар-чарт по vendor_id (trips, avg_pass, avg_amount).
################################################################

## Выбор ключа дистрибуции и обоснование

Для таблицы team02.team02_amtarkhanov_taxi выбран ключ дистрибуции pickup_zone_id. Он выбран так как обеспечит быстрый JOIN со справочником-таблицей public.taxi_zones, которая уже распределена по location_id. Кроме того, так как в поле pickup_zone_id много разных значений, то данные поделятся между сегментами почти поровну.

## Результаты самопроверки

Размер таблиц:

![alt text](evidences/size.png)

Число строк:

![alt text](evidences/lenstr1.png)
![alt text](evidences/lenstr2.png)

Распределение по сегментам:

![alt text](evidences/raspred.png)
