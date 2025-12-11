/* Проект «Секреты Тёмнолесья»
 * Цель проекта: изучить влияние характеристик игроков и их игровых персонажей 
 * на покупку внутриигровой валюты «райские лепестки», а также оценить 
 * активность игроков при совершении внутриигровых покупок
 * 
 * Автор: Базавлук Григорий
 * Дата: 25.10.2025
*/

-- Часть 1. Исследовательский анализ данных
-- Задача 1. Исследование доли платящих игроков

-- 1.1. Доля платящих пользователей по всем данным:
-- Напишите ваш запрос здесь
SELECT 
	COUNT(id) AS users,
	SUM(payer) AS goi,
	SUM(payer)::numeric/COUNT(*) AS goi_part
FROM fantasy.users;

-- 1.2. Доля платящих пользователей в разрезе расы персонажа:
-- Напишите ваш запрос здесь
SELECT 
	r.race,
	SUM(payer) AS goi,
	COUNT(id) AS users,
	SUM(payer)::numeric/COUNT(*) AS goi_part
FROM fantasy.users AS u
JOIN fantasy.race AS r USING(race_id)
GROUP BY r.race;

-- Задача 2. Исследование внутриигровых покупок
-- 2.1. Статистические показатели по полю amount:
-- Напишите ваш запрос здесь
SELECT 
	COUNT(transaction_id),
	SUM(amount),
	MIN(amount),
	MAX(amount),
	AVG(amount),
	PERCENTILE_CONT(0.5)
		WITHIN GROUP(ORDER BY amount) AS per,
	STDDEV(amount)
FROM fantasy.events;

-- 2.2: Аномальные нулевые покупки:
-- Напишите ваш запрос здесь
WITH part AS(
SELECT
	COUNT(transaction_id) AS all_deal,
	(SELECT COUNT(transaction_id) FROM fantasy.events WHERE amount = 0) AS zero_amount
FROM fantasy.events)
SELECT 
	zero_amount,
	zero_amount::numeric/all_deal AS part
FROM part;

-- 2.3: Популярные эпические предметы:
-- Напишите ваш запрос здесь
SELECT 
	game_items,
	COUNT(transaction_id) AS abs_per_item,
	COUNT(transaction_id)::numeric/(SELECT COUNT(transaction_id) FROM fantasy.events WHERE amount > 0) AS rel_num_transaction,
	COUNT(DISTINCT id)::numeric/(SELECT COUNT(DISTINCT id) FROM fantasy.events WHERE amount > 0) AS rel_num_buyer
FROM (SELECT * FROM fantasy.events WHERE amount > 0) AS not_zero_zero_amount
JOIN fantasy.items AS i USING(item_code)
GROUP BY game_items
ORDER BY abs_per_item DESC;



-- Часть 2. Решение ad hoc-задачи
-- Задача: Зависимость активности игроков от расы персонажа:
-- Напишите ваш запрос здесь
WITH buyer_count AS(
SELECT 
	DISTINCT id,
	1 AS buyer
FROM (SELECT * FROM fantasy.events WHERE amount > 0) AS not_zero_zero_amount),
--
per_player_by_race AS(
SELECT 
	race_id,
	COUNT(transaction_id) AS num_of_deal,
	COUNT(DISTINCT id) AS population_of_race,
	SUM(amount) AS sum_amount
FROM (SELECT * FROM fantasy.events WHERE amount > 0) AS e 
JOIN fantasy.users AS u USING(id)
GROUP BY race_id
)
--
SELECT 
	r.race,
	COUNT(u.id) AS num_of_players,
	SUM(bc.buyer) AS num_uf_buyer,
	SUM(bc.buyer)::numeric/COUNT(u.id) AS part_of_buyer,
	SUM(u.payer)::numeric/SUM(bc.buyer) AS payer_per_buyer,
	AVG(pp.num_of_deal)/AVG(pp.population_of_race) AS deal_per_player,
	AVG(pp.sum_amount)/AVG(pp.num_of_deal) AS one_per_player,
	AVG(pp.sum_amount)/AVG(pp.population_of_race) AS all_per_player
FROM fantasy.users AS u
LEFT JOIN buyer_count AS bc USING(id)
JOIN per_player_by_race AS pp USING(race_id)
JOIN fantasy.race AS r USING(race_id)
GROUP BY r.race;
