## Загрузка данных в MPP-СУБД (Greenplum-совместимую) через gpfdist и внешние таблицы, проверка распределённого хранения и выполнение аналитических запросов.

## Подключение и запуск

```bash
ssh team02@171.22.73.82
psql

chmod +x run.sh
./run.sh
```
## Описание объектов

Все объекты созданы в схеме team02 с индивидуальным префиксом team02_amtarkhanov_:

team02.team02_amtarkhanov_ext - внешняя таблица;

team02.team02_amtarkhanov_taxi - основная распределённая таблица поездок;

team02.team02_amtarkhanov_daily - витрина-агрегат по дням.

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

Аналитический запрос №1 (топ-10 зон посадки, JOIN с public.taxi_zones):

![alt text](evidences/analitic1.png)

Аналитический запрос №2 (статистика по vendor_id):

![alt text](evidences/analitic2.png)

Витрина team02.team02_amtarkhanov_daily:

![alt text](evidences/mirror.png)

## Остановка работы:

Внешняя таблица и CSV из каталога удаляются в скрипте.