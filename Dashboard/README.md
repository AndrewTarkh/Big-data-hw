## Дашборд по данным.

## Подключение и запуск

```bash
ssh team02@171.22.73.82
psql

chmod +x run.sh
./run.sh
```
## Визуализации

Добавленная визуализация: Таблица по дням (`user_team02_amtarkhanov_daily_stats`: `pickup_day`, `trips`, `revenue`, `avg_dist`) на базе `team02.team02_amtarkhanov_daily`.

Веб интерейс:

![alt text](evidences/dashboard.png)

Сам дашборд находится в файле user-team-02-amtarkhanov-taxi-2026-12-13T11-14-38.344Z текущей папки.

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
