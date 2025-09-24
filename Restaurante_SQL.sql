USE restaurante;

-- 1. ¿Cuál es la cantidad total que gastó cada cliente en el restaurante?
SELECT  s.customer_id, SUM(m.price) AS total_spent
FROM sales s JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- 2. ¿Cuántos días ha visitado cada cliente el restaurante?
SELECT  customer_id, COUNT(DISTINCT order_date) AS total_days_visited
FROM sales GROUP BY customer_id;

-- 3. ¿Cuál fue el primer artículo del menú comprado por cada cliente?
SELECT s.customer_id,  s.order_date, m.product_name
FROM sales s JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(order_date) 
    FROM sales WHERE customer_id = s.customer_id
);

-- 4. ¿Cuál es el artículo más comprado en el menú y cuántas veces lo compraron todos los clientes?
SELECT m.product_name, COUNT(*) AS total_purchases 
FROM sales s JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name 
ORDER BY total_purchases DESC
LIMIT 1;

-- 5. ¿Qué artículo fue el más popular para cada cliente?
SELECT sub.customer_id, sub.product_name, sub.times_bought
FROM (
    SELECT s.customer_id, m.product_name, COUNT(*) AS times_bought,
	RANK() OVER (PARTITION BY s.customer_id ORDER BY COUNT(*) DESC) AS rnk
    FROM sales s JOIN menu m ON s.product_id = m.product_id
    GROUP BY s.customer_id, m.product_name
) AS sub WHERE sub.rnk = 1;

-- 6. -- ¿Qué artículo compró primero el cliente después de convertirse en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date = (
    SELECT MIN(order_date) FROM sales
    WHERE customer_id = s.customer_id
	AND order_date >= mb.join_date
);

-- 7. ¿Qué artículo se compró justo antes de que el cliente se convirtiera en miembro?
SELECT s.customer_id, s.order_date, m.product_name
FROM sales s JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date = (
    SELECT MAX(order_date) FROM sales
    WHERE customer_id = s.customer_id
	AND order_date < mb.join_date
);

-- 8. ¿Cuál es el total de artículos y la cantidad gastada por cada miembro antes de convertirse en miembro?
SELECT s.customer_id, COUNT(*) AS total_items, SUM(m.price) AS total_spent
FROM sales s JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date < mb.join_date
GROUP BY s.customer_id;

-- 9. Si cada \$1 gastado equivale a 10 puntos y el sushi tiene un multiplicador de puntos 2x, ¿Cuántos puntos tendría cada cliente?
--    Suposición-- 9. Puntos de cada cliente miembro

select s.customer_id,
       sum(
         mn.price * 10 * case when mn.product_name = 'sushi' then 2 else 1 end
       ) as puntos
from sales s
join menu mn on mn.product_id = s.product_id
group by s.customer_id;

-- 10. Puntos de A y B hasta 2021-01-31 (primera semana desde join_date -> 2x para todos; sushi tiene 2x adicional)
SELECT 
  s.customer_id,
  SUM(
    m.price * 10
    * (CASE WHEN s.order_date BETWEEN mb.join_date 
                 AND DATE_ADD(mb.join_date, INTERVAL 6 DAY) THEN 2 ELSE 1 END) 
    * (CASE WHEN m.product_name = 'sushi' THEN 2 ELSE 1 END)                 
  ) AS total_points
FROM sales s JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.order_date >= mb.join_date
  AND s.order_date <= '2021-01-31'
  AND s.customer_id IN ('A','B')
GROUP BY s.customer_id;

-- 10. Suposición
select mbr.customer_id,
sum(mn.price * 20) as puntos_primera_semana
from members mbr
join sales s on s.customer_id = mbr.customer_id
join menu mn on mn.product_id = s.product_id
where s.order_date >= mbr.join_date
and s.order_date <= date_add(mbr.join_date, interval 6 day)
group by mbr.customer_id;




