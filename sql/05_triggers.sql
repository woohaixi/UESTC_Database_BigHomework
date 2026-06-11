-- 说明：
-- 1. 本脚本基于 MySQL 8 语法编写
-- 2. 触发器使用当前项目中的中文状态值：在库、已锁定、已售出、已完成
-- 3. 若数据库中已存在同名触发器，可先手动删除后再执行本脚本

DELIMITER $$

-- 触发器1：创建销售订单时锁定车辆
-- 优化目标：
-- 1. 新订单插入时，自动将对应车辆状态从“在库”改为“已锁定”
-- 2. 若车辆当前不在“在库”状态，则阻止订单插入
-- 3. 同时写入车辆状态变更记录
CREATE TRIGGER trg_lock_car_on_order
AFTER INSERT ON SaleOrder
FOR EACH ROW
BEGIN
    DECLARE v_current_status VARCHAR(20);

    SELECT current_status
    INTO v_current_status
    FROM Vehicle
    WHERE vehicle_id = NEW.vehicle_id;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：对应车辆不存在';
    END IF;

    IF v_current_status <> '在库' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = '下单失败：只有在库车辆才能创建销售订单';
    END IF;

    UPDATE Vehicle
    SET current_status = '已锁定'
    WHERE vehicle_id = NEW.vehicle_id;

    INSERT INTO VehicleStatusRecord (
        vehicle_id,
        old_status,
        new_status,
        change_time,
        change_reason,
        related_order_id
    ) VALUES (
        NEW.vehicle_id,
        '在库',
        '已锁定',
        NEW.create_time,
        '创建销售订单，自动锁定车辆',
        NEW.order_id
    );
END$$

-- 触发器2：订单完成交付时更新车辆为已售出
-- 优化目标：
-- 1. 当订单状态更新为“已完成”时，自动将对应车辆状态改为“已售出”
-- 2. 若交车时间为空，则自动补当前时间
-- 3. 同时写入车辆状态变更记录
CREATE TRIGGER trg_update_inventory_on_delivery
BEFORE UPDATE ON SaleOrder
FOR EACH ROW
BEGIN
    IF NEW.order_status = '已完成'
       AND OLD.order_status <> '已完成' THEN

        IF NEW.delivery_time IS NULL THEN
            SET NEW.delivery_time = NOW();
        END IF;

        UPDATE Vehicle
        SET current_status = '已售出'
        WHERE vehicle_id = NEW.vehicle_id;

        INSERT INTO VehicleStatusRecord (
            vehicle_id,
            old_status,
            new_status,
            change_time,
            change_reason,
            related_order_id
        ) VALUES (
            NEW.vehicle_id,
            '已锁定',
            '已售出',
            NEW.delivery_time,
            '订单完成交付，自动更新车辆状态',
            NEW.order_id
        );
    END IF;
END$$

DELIMITER ;
