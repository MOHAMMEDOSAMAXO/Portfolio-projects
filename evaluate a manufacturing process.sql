
WITH rolling_stats AS (
  SELECT
    item_no,
    operator,
    height,
    AVG(height) OVER w AS avg_height,
    STDDEV(height) OVER w AS stddev_height,
    ROW_NUMBER() OVER w AS row_number
  FROM manufacturing_parts
  WINDOW w AS (
    PARTITION BY operator
    ORDER BY item_no
    ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
  )
),
limits AS (
  SELECT
    item_no,
    operator,
    height,
    avg_height,
    stddev_height,
    row_number,
    (avg_height + (3 * (stddev_height / SQRT(5)))) AS ucl,
    (avg_height - (3 * (stddev_height / SQRT(5)))) AS lcl
  FROM rolling_stats
)
SELECT
  operator,
  row_number,
  height,
  avg_height,
  stddev_height,
  ucl,
  lcl,
  CASE WHEN height < lcl OR height > ucl THEN TRUE ELSE FALSE END AS alert
FROM limits
WHERE row_number >= 5
ORDER BY operator, item_no;


-- Flag whether the height of a product is within the control limits
SELECT
	b.*,
	CASE
		WHEN 
			b.height NOT BETWEEN b.lcl AND b.ucl
		THEN TRUE
		ELSE FALSE
	END as alert
FROM (
	SELECT
		a.*, 
		a.avg_height + 3*a.stddev_height/SQRT(5) AS ucl, 
		a.avg_height - 3*a.stddev_height/SQRT(5) AS lcl  
	FROM (
		SELECT 
			operator,
			ROW_NUMBER() OVER w AS row_number, 
			height, 
			AVG(height) OVER w AS avg_height, 
			STDDEV(height) OVER w AS stddev_height
		FROM manufacturing_parts 
		WINDOW w AS (
			PARTITION BY operator 
			ORDER BY item_no 
			ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
		)
	) AS a
	WHERE a.row_number >= 5
) AS b;