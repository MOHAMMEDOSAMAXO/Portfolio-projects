WITH missing_quantity AS (
			SELECT  product_id,
					discount,
					market,
					region,
					sales,
					quantity
			FROM orders 
			WHERE quantity IS NULL
),
	unit_prices AS (
		SELECT  o.product_id,
				ROUND(o.sales::NUMERIC/o.quantity::NUMERIC,2) AS unit_price
		FROM orders AS o
		RIGHT JOIN missing_quantity AS m
		 	ON m.product_id = o.product_id
			AND m.discount = o.discount
	WHERE o.quantity IS NOT NULL
)
SELECT DISTINCT m.*, 
	   ROUND(m.sales::NUMERIC/u.unit_price,0) AS calculated_quantity
FROM missing_quantity AS m
INNER JOIN unit_prices AS u 
	ON u.product_id = m.product_id
	
	   


WITH missing_quantity AS (
			SELECT  product_id,
					discount,
					market,
					region,
					sales,
					quantity
			FROM orders 
			WHERE quantity IS NULL
),
	unit_prices AS (
		SELECT  o.product_id,
				ROUND(o.sales::NUMERIC/o.quantity::NUMERIC,2) AS unit_price
		FROM orders AS o
		RIGHT JOIN missing_quantity AS m
		 	ON m.product_id = o.product_id
			AND m.discount = o.discount
	WHERE o.quantity IS NOT NULL
)
SELECT DISTINCT m.*, 
	   ROUND(m.sales::NUMERIC/u.unit_price,0) AS calculated_quantity
FROM missing_quantity AS m
INNER JOIN unit_prices AS u 
	ON u.product_id = m.product_id
	
	   