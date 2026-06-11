-- 说明：
-- 1. 本脚本基于当前项目的表结构和中文状态值编写
-- 2. 所有“销售统计”默认只统计订单状态为“已完成”的销售订单
-- 3. 所有“售后消费”默认只统计工单状态为“已完成”的服务工单

-- Q1：查询指定时间段内（如2026年第一季度）的销售统计，包括总订单数、总销售额、总毛利
SELECT
    COUNT(*) AS 总订单数,
    COALESCE(SUM(so.total_amount), 0) AS 总销售额,
    COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS 总毛利
FROM SaleOrder so
JOIN Vehicle v
    ON so.vehicle_id = v.vehicle_id
WHERE so.order_status = '已完成'
  AND so.delivery_time >= '2026-01-01'
  AND so.delivery_time < '2026-04-01';


-- Q2-1：查询每位销售顾问的月度业绩（订单数、销售额、毛利），并进行排名
SELECT
    t.销售顾问ID,
    t.销售顾问姓名,
    t.统计月份,
    t.订单数,
    t.销售额,
    t.毛利,
    DENSE_RANK() OVER (
        PARTITION BY t.统计月份
        ORDER BY t.销售额 DESC
    ) AS 月度销售额排名
FROM (
    SELECT
        e.employee_id AS 销售顾问ID,
        e.employee_name AS 销售顾问姓名,
        DATE_FORMAT(so.delivery_time, '%Y-%m') AS 统计月份,
        COUNT(*) AS 订单数,
        COALESCE(SUM(so.total_amount), 0) AS 销售额,
        COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS 毛利
    FROM SaleOrder so
    JOIN Employee e
        ON so.sales_advisor_id = e.employee_id
    JOIN Vehicle v
        ON so.vehicle_id = v.vehicle_id
    WHERE so.order_status = '已完成'
    GROUP BY
        e.employee_id,
        e.employee_name,
        YEAR(so.delivery_time),
        MONTH(so.delivery_time),
        DATE_FORMAT(so.delivery_time, '%Y-%m')
) AS t
ORDER BY t.统计月份, 月度销售额排名, t.销售顾问ID;


-- Q2-2：查询每位销售顾问的季度业绩（订单数、销售额、毛利），并进行排名
SELECT
    t.销售顾问ID,
    t.销售顾问姓名,
    t.统计季度,
    t.订单数,
    t.销售额,
    t.毛利,
    DENSE_RANK() OVER (
        PARTITION BY t.统计年份, t.统计季度序号
        ORDER BY t.销售额 DESC
    ) AS 季度销售额排名
FROM (
    SELECT
        e.employee_id AS 销售顾问ID,
        e.employee_name AS 销售顾问姓名,
        YEAR(so.delivery_time) AS 统计年份,
        QUARTER(so.delivery_time) AS 统计季度序号,
        CONCAT(YEAR(so.delivery_time), '年第', QUARTER(so.delivery_time), '季度') AS 统计季度,
        COUNT(*) AS 订单数,
        COALESCE(SUM(so.total_amount), 0) AS 销售额,
        COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS 毛利
    FROM SaleOrder so
    JOIN Employee e
        ON so.sales_advisor_id = e.employee_id
    JOIN Vehicle v
        ON so.vehicle_id = v.vehicle_id
    WHERE so.order_status = '已完成'
    GROUP BY
        e.employee_id,
        e.employee_name,
        YEAR(so.delivery_time),
        QUARTER(so.delivery_time),
        CONCAT(YEAR(so.delivery_time), '年第', QUARTER(so.delivery_time), '季度')
) AS t
ORDER BY t.统计年份, t.统计季度序号, 季度销售额排名, t.销售顾问ID;


-- Q3：查询最畅销的车型Top 5及其销量
SELECT
    b.brand_name AS 品牌名称,
    s.series_name AS 车系名称,
    CONCAT(m.model_year, '款 ', m.config_name) AS 车型名称,
    COUNT(*) AS 销量
FROM SaleOrder so
JOIN Vehicle v
    ON so.vehicle_id = v.vehicle_id
JOIN Model m
    ON v.model_id = m.model_id
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
WHERE so.order_status = '已完成'
GROUP BY b.brand_name, s.series_name, m.model_year, m.config_name
ORDER BY 销量 DESC, 品牌名称, 车系名称
LIMIT 5;


-- Q4：查询所有库存周期（从入库到售出的天数）超过90天的滞销车辆清单
SELECT
    v.vehicle_id AS 车辆内部ID,
    v.vin AS VIN码,
    b.brand_name AS 品牌名称,
    s.series_name AS 车系名称,
    CONCAT(m.model_year, '款 ', m.config_name) AS 车型名称,
    v.in_stock_date AS 入库日期,
    so.delivery_time AS 售出日期,
    DATEDIFF(so.delivery_time, v.in_stock_date) AS 库存周期天数,
    so.total_amount AS 成交金额
FROM Vehicle v
JOIN SaleOrder so
    ON v.vehicle_id = so.vehicle_id
JOIN Model m
    ON v.model_id = m.model_id
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
WHERE so.order_status = '已完成'
  AND v.in_stock_date IS NOT NULL
  AND so.delivery_time IS NOT NULL
  AND DATEDIFF(so.delivery_time, v.in_stock_date) > 90
ORDER BY 库存周期天数 DESC, 售出日期 DESC;


-- Q5：根据客户的历史消费总额，对客户进行分类
SELECT
    c.customer_id AS 客户ID,
    c.customer_name AS 客户姓名,
    COALESCE(sales_data.购车消费总额, 0) AS 购车消费总额,
    COALESCE(service_data.售后消费总额, 0) AS 售后消费总额,
    COALESCE(sales_data.购车消费总额, 0) + COALESCE(service_data.售后消费总额, 0) AS 历史消费总额,
    CASE
        WHEN COALESCE(sales_data.购车消费总额, 0) + COALESCE(service_data.售后消费总额, 0) < 100000 THEN '普通客户'
        WHEN COALESCE(sales_data.购车消费总额, 0) + COALESCE(service_data.售后消费总额, 0) <= 300000 THEN '银卡客户'
        ELSE '金卡客户'
    END AS 客户等级
FROM Customer c
LEFT JOIN (
    SELECT
        customer_id,
        SUM(total_amount) AS 购车消费总额
    FROM SaleOrder
    WHERE order_status = '已完成'
    GROUP BY customer_id
) AS sales_data
    ON c.customer_id = sales_data.customer_id
LEFT JOIN (
    SELECT
        customer_id,
        SUM(total_cost) AS 售后消费总额
    FROM ServiceOrder
    WHERE status = '已完成'
    GROUP BY customer_id
) AS service_data
    ON c.customer_id = service_data.customer_id
ORDER BY 历史消费总额 DESC, 客户ID;


-- Q6：查询特定客户的完整购车及服务历史
-- 示例客户：客户ID = 5
SELECT
    '购车记录' AS 记录类型,
    so.order_id AS 业务单号,
    so.create_time AS 发生时间,
    CONCAT(b.brand_name, '-', s.series_name, '-', m.model_year, '款 ', m.config_name) AS 业务内容,
    so.total_amount AS 金额,
    so.order_status AS 当前状态
FROM SaleOrder so
JOIN Vehicle v
    ON so.vehicle_id = v.vehicle_id
JOIN Model m
    ON v.model_id = m.model_id
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
WHERE so.customer_id = 5

UNION ALL

SELECT
    '服务记录' AS 记录类型,
    sorder.service_order_id AS 业务单号,
    sorder.create_time AS 发生时间,
    CONCAT(sorder.service_type, '工单') AS 业务内容,
    sorder.total_cost AS 金额,
    sorder.status AS 当前状态
FROM ServiceOrder sorder
WHERE sorder.customer_id = 5

ORDER BY 发生时间;


-- Q7：生成库存预警报表，列出库存数量低于安全库存阈值的车型
SELECT
    b.brand_name AS 品牌名称,
    s.series_name AS 车系名称,
    CONCAT(m.model_year, '款 ', m.config_name) AS 车型名称,
    m.safety_stock_threshold AS 安全库存阈值,
    SUM(CASE WHEN v.current_status = '在库' THEN 1 ELSE 0 END) AS 当前在库数量,
    SUM(CASE WHEN v.current_status = '已锁定' THEN 1 ELSE 0 END) AS 当前锁定数量,
    SUM(CASE WHEN v.current_status = '在途' THEN 1 ELSE 0 END) AS 当前在途数量
FROM Model m
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
LEFT JOIN Vehicle v
    ON m.model_id = v.model_id
GROUP BY
    b.brand_name,
    s.series_name,
    m.model_year,
    m.config_name,
    m.safety_stock_threshold
HAVING SUM(CASE WHEN v.current_status = '在库' THEN 1 ELSE 0 END) < m.safety_stock_threshold
ORDER BY (m.safety_stock_threshold - SUM(CASE WHEN v.current_status = '在库' THEN 1 ELSE 0 END)) DESC;


-- Q8：自定义复杂查询
-- 业务问题：查询高价值但近期未成交的A类意向客户，辅助销售顾问进行重点跟进
SELECT
    c.customer_id AS 客户ID,
    c.customer_name AS 客户姓名,
    c.phone AS 手机号,
    i.intention_id AS 意向ID,
    i.intention_level AS 意向级别,
    CONCAT(b.brand_name, '-', s.series_name, '-', m.model_year, '款 ', m.config_name) AS 意向车型,
    i.budget AS 预算,
    i.next_contact_time AS 下次联系时间,
    e.employee_name AS 跟进顾问,
    CASE
        WHEN sales_data.最近成交时间 IS NULL THEN '从未成交'
        ELSE '有历史成交'
    END AS 成交情况
FROM Intention i
JOIN Customer c
    ON i.customer_id = c.customer_id
JOIN Model m
    ON i.intention_model_id = m.model_id
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
JOIN Employee e
    ON i.follow_up_advisor_id = e.employee_id
LEFT JOIN (
    SELECT
        customer_id,
        MAX(delivery_time) AS 最近成交时间
    FROM SaleOrder
    WHERE order_status = '已完成'
    GROUP BY customer_id
) AS sales_data
    ON c.customer_id = sales_data.customer_id
WHERE i.intention_level = 'A'
  AND sales_data.最近成交时间 IS NULL
ORDER BY i.next_contact_time, i.budget DESC;
