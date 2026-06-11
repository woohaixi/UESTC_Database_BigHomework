-- 说明：
-- 1. 本脚本基于 MySQL 8 语法编写
-- 2. 存储过程使用当前项目中的中文状态值
-- 3. 若数据库中已存在同名存储过程，可先手动删除后再执行

DROP PROCEDURE IF EXISTS sp_create_sales_order;
DROP PROCEDURE IF EXISTS sp_get_monthly_report;

DELIMITER $$

-- 存储过程1：创建销售订单
-- 功能：
-- 1. 接收客户、销售顾问、车辆和各项费用参数
-- 2. 自动计算订单总金额
-- 3. 自动插入销售订单和订单明细
-- 4. 通过事务保证订单主表、明细表、车辆锁定逻辑的一致性
-- 5. 若传入目标状态为“已完成”，则在创建后自动完成交付流程
CREATE PROCEDURE sp_create_sales_order (
    IN p_customer_id INT,
    IN p_sales_advisor_id INT,
    IN p_vehicle_id INT,
    IN p_payment_method VARCHAR(50),
    IN p_deposit_amount DECIMAL(12,2),
    IN p_order_status VARCHAR(20),
    IN p_create_time DATETIME,
    IN p_delivery_time DATETIME,
    IN p_vehicle_amount DECIMAL(12,2),
    IN p_insurance_amount DECIMAL(12,2),
    IN p_accessory_amount DECIMAL(12,2),
    IN p_license_amount DECIMAL(12,2),
    IN p_discount_amount DECIMAL(12,2),
    OUT p_new_order_id INT
)
BEGIN
    DECLARE v_vehicle_status VARCHAR(20);
    DECLARE v_total_amount DECIMAL(12,2);
    DECLARE v_insert_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_new_order_id = NULL;

    IF p_order_status NOT IN ('已付定金', '已完成') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：订单初始状态仅支持“已付定金”或“已完成”';
    END IF;

    IF p_vehicle_amount IS NULL OR p_vehicle_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：整车成交金额必须大于0';
    END IF;

    SELECT current_status
    INTO v_vehicle_status
    FROM Vehicle
    WHERE vehicle_id = p_vehicle_id
    FOR UPDATE;

    IF v_vehicle_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：对应车辆不存在';
    END IF;

    IF v_vehicle_status <> '在库' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：只有在库车辆才能创建销售订单';
    END IF;

    SET v_total_amount =
        COALESCE(p_vehicle_amount, 0)
        + COALESCE(p_insurance_amount, 0)
        + COALESCE(p_accessory_amount, 0)
        + COALESCE(p_license_amount, 0)
        - ABS(COALESCE(p_discount_amount, 0));

    SET v_insert_status =
        CASE
            WHEN p_order_status = '已完成' THEN '已付定金'
            ELSE p_order_status
        END;

    START TRANSACTION;

    INSERT INTO SaleOrder (
        total_amount,
        deposit_amount,
        payment_method,
        order_status,
        create_time,
        delivery_time,
        cancel_time,
        customer_id,
        sales_advisor_id,
        vehicle_id
    ) VALUES (
        v_total_amount,
        p_deposit_amount,
        p_payment_method,
        v_insert_status,
        p_create_time,
        NULL,
        NULL,
        p_customer_id,
        p_sales_advisor_id,
        p_vehicle_id
    );

    SET p_new_order_id = LAST_INSERT_ID();

    INSERT INTO OrderItem (
        item_type,
        item_description,
        quantity,
        unit_price,
        amount,
        order_id
    ) VALUES (
        '整车',
        '整车成交价',
        1,
        p_vehicle_amount,
        p_vehicle_amount,
        p_new_order_id
    );

    IF COALESCE(p_insurance_amount, 0) <> 0 THEN
        INSERT INTO OrderItem (
            item_type,
            item_description,
            quantity,
            unit_price,
            amount,
            order_id
        ) VALUES (
            '保险',
            '保险套餐',
            1,
            p_insurance_amount,
            p_insurance_amount,
            p_new_order_id
        );
    END IF;

    IF COALESCE(p_accessory_amount, 0) <> 0 THEN
        INSERT INTO OrderItem (
            item_type,
            item_description,
            quantity,
            unit_price,
            amount,
            order_id
        ) VALUES (
            '精品',
            '精品加装项目',
            1,
            p_accessory_amount,
            p_accessory_amount,
            p_new_order_id
        );
    END IF;

    IF COALESCE(p_license_amount, 0) <> 0 THEN
        INSERT INTO OrderItem (
            item_type,
            item_description,
            quantity,
            unit_price,
            amount,
            order_id
        ) VALUES (
            '上牌',
            '上牌服务费',
            1,
            p_license_amount,
            p_license_amount,
            p_new_order_id
        );
    END IF;

    IF ABS(COALESCE(p_discount_amount, 0)) <> 0 THEN
        INSERT INTO OrderItem (
            item_type,
            item_description,
            quantity,
            unit_price,
            amount,
            order_id
        ) VALUES (
            '折扣',
            '订单优惠',
            1,
            -ABS(p_discount_amount),
            -ABS(p_discount_amount),
            p_new_order_id
        );
    END IF;

    IF p_order_status = '已完成' THEN
        UPDATE SaleOrder
        SET order_status = '已完成',
            delivery_time = COALESCE(p_delivery_time, NOW())
        WHERE order_id = p_new_order_id;
    END IF;

    COMMIT;
END$$

-- 存储过程2：获取月度销售报表
-- 功能：
-- 1. 输入年份和月份
-- 2. 返回该月已完成订单的总体统计
-- 3. 返回该月销售顾问业绩排行
-- 4. 返回该月车型销量排行
CREATE PROCEDURE sp_get_monthly_report (
    IN p_year INT,
    IN p_month INT
)
BEGIN
    DECLARE v_start_date DATE;
    DECLARE v_end_date DATE;

    SET v_start_date = STR_TO_DATE(CONCAT(p_year, '-', LPAD(p_month, 2, '0'), '-01'), '%Y-%m-%d');
    SET v_end_date = DATE_ADD(v_start_date, INTERVAL 1 MONTH);

    -- 结果集1：月度总体统计
    SELECT
        p_year AS 统计年份,
        p_month AS 统计月份,
        COUNT(*) AS 已完成订单数,
        COALESCE(SUM(so.total_amount), 0) AS 销售总额,
        COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS 销售毛利,
        COALESCE(AVG(so.total_amount), 0) AS 平均订单金额
    FROM SaleOrder so
    JOIN Vehicle v
        ON so.vehicle_id = v.vehicle_id
    WHERE so.order_status = '已完成'
      AND so.delivery_time >= v_start_date
      AND so.delivery_time < v_end_date;

    -- 结果集2：销售顾问业绩排行
    SELECT
        e.employee_id AS 销售顾问ID,
        e.employee_name AS 销售顾问姓名,
        COUNT(*) AS 已完成订单数,
        COALESCE(SUM(so.total_amount), 0) AS 销售总额,
        COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS 销售毛利
    FROM SaleOrder so
    JOIN Employee e
        ON so.sales_advisor_id = e.employee_id
    JOIN Vehicle v
        ON so.vehicle_id = v.vehicle_id
    WHERE so.order_status = '已完成'
      AND so.delivery_time >= v_start_date
      AND so.delivery_time < v_end_date
    GROUP BY e.employee_id, e.employee_name
    ORDER BY 销售总额 DESC, 已完成订单数 DESC;

    -- 结果集3：车型销量排行
    SELECT
        b.brand_name AS 品牌名称,
        s.series_name AS 车系名称,
        CONCAT(m.model_year, '款 ', m.config_name) AS 车型名称,
        COUNT(*) AS 销量,
        COALESCE(SUM(so.total_amount), 0) AS 销售额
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
      AND so.delivery_time >= v_start_date
      AND so.delivery_time < v_end_date
    GROUP BY b.brand_name, s.series_name, m.model_year, m.config_name
    ORDER BY 销量 DESC, 销售额 DESC;
END$$

DELIMITER ;
