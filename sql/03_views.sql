-- 删除已存在视图，便于重复执行
DROP VIEW IF EXISTS v_customer_value;
DROP VIEW IF EXISTS v_inventory_summary;
DROP VIEW IF EXISTS v_sales_performance;

-- 1. 销售顾问业绩视图
-- 统计每位销售顾问已完成订单的数量、销售额和毛利
CREATE VIEW v_sales_performance AS
SELECT
    e.employee_id AS 销售顾问ID,
    e.employee_name AS 销售顾问姓名,
    e.employee_no AS 工号,
    COUNT(DISTINCT CASE WHEN so.order_status = '已完成' THEN so.order_id END) AS 已完成订单数,
    COALESCE(SUM(CASE WHEN so.order_status = '已完成' THEN so.total_amount ELSE 0 END), 0) AS 销售总额,
    COALESCE(SUM(CASE WHEN so.order_status = '已完成' THEN so.total_amount - v.purchase_cost ELSE 0 END), 0) AS 销售毛利,
    COALESCE(AVG(CASE WHEN so.order_status = '已完成' THEN so.total_amount END), 0) AS 平均订单金额
FROM Employee e
LEFT JOIN SaleOrder so
    ON e.employee_id = so.sales_advisor_id
LEFT JOIN Vehicle v
    ON so.vehicle_id = v.vehicle_id
WHERE e.department_id = 1
GROUP BY e.employee_id, e.employee_name, e.employee_no;

-- 2. 车型库存汇总视图
-- 实时查看各车型在库、已锁定、在途、已售出数量，并标记库存预警
CREATE VIEW v_inventory_summary AS
SELECT
    m.model_id AS 车型ID,
    b.brand_name AS 品牌名称,
    s.series_name AS 车系名称,
    CONCAT(m.model_year, '款 ', m.config_name) AS 车型名称,
    m.vehicle_type AS 车型类型,
    m.guide_price AS 指导价,
    m.safety_stock_threshold AS 安全库存阈值,
    SUM(CASE WHEN v.current_status = '在库' THEN 1 ELSE 0 END) AS 在库数量,
    SUM(CASE WHEN v.current_status = '已锁定' THEN 1 ELSE 0 END) AS 锁定数量,
    SUM(CASE WHEN v.current_status = '在途' THEN 1 ELSE 0 END) AS 在途数量,
    SUM(CASE WHEN v.current_status = '已售出' THEN 1 ELSE 0 END) AS 已售出数量,
    CASE
        WHEN SUM(CASE WHEN v.current_status = '在库' THEN 1 ELSE 0 END) < m.safety_stock_threshold THEN '库存预警'
        ELSE '库存正常'
    END AS 库存状态
FROM Model m
JOIN Series s
    ON m.series_id = s.series_id
JOIN Brand b
    ON s.brand_id = b.brand_id
LEFT JOIN Vehicle v
    ON m.model_id = v.model_id
GROUP BY
    m.model_id,
    b.brand_name,
    s.series_name,
    m.model_year,
    m.config_name,
    m.vehicle_type,
    m.guide_price,
    m.safety_stock_threshold;

-- 3. 客户价值分析视图
-- 按客户历史购车消费和售后消费汇总，并进行客户分级
CREATE VIEW v_customer_value AS
SELECT
    c.customer_id AS 客户ID,
    c.customer_name AS 客户姓名,
    c.phone AS 手机号,
    c.customer_source AS 客户来源,
    COALESCE(sales_data.completed_order_count, 0) AS 已完成购车次数,
    COALESCE(sales_data.sales_total, 0) AS 购车消费总额,
    COALESCE(service_data.finished_service_count, 0) AS 售后服务次数,
    COALESCE(service_data.service_total, 0) AS 售后消费总额,
    COALESCE(sales_data.sales_total, 0) + COALESCE(service_data.service_total, 0) AS 历史消费总额,
    CASE
        WHEN COALESCE(sales_data.sales_total, 0) + COALESCE(service_data.service_total, 0) < 100000 THEN '普通客户'
        WHEN COALESCE(sales_data.sales_total, 0) + COALESCE(service_data.service_total, 0) <= 300000 THEN '银卡客户'
        ELSE '金卡客户'
    END AS 客户等级
FROM Customer c
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*) AS completed_order_count,
        SUM(total_amount) AS sales_total
    FROM SaleOrder
    WHERE order_status = '已完成'
    GROUP BY customer_id
) AS sales_data
    ON c.customer_id = sales_data.customer_id
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*) AS finished_service_count,
        SUM(total_cost) AS service_total
    FROM ServiceOrder
    WHERE status = '已完成'
    GROUP BY customer_id
) AS service_data
    ON c.customer_id = service_data.customer_id;
