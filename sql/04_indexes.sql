-- 说明：
-- 本脚本按“首次建索引”场景编写，直接执行 CREATE INDEX 即可。
-- 如果需要重复执行，请先手动删除同名索引，或删除后重新运行脚本。

-- 1. 销售订单创建时间索引
-- 优化目标：加快按时间范围统计订单、销售额、毛利等查询
CREATE INDEX idx_saleorder_create_time
ON SaleOrder(create_time);

-- 2. 库存车辆状态+车型联合索引
-- 优化目标：加快按状态和车型统计库存数量、生成库存预警报表
CREATE INDEX idx_vehicle_status_model
ON Vehicle(current_status, model_id);

-- 3. 客户手机号索引
-- 优化目标：加快根据手机号检索客户信息、判断客户是否已存在
CREATE INDEX idx_customer_phone
ON Customer(phone);

-- 4. 销售订单客户索引
-- 优化目标：加快查询特定客户的购车历史、客户价值分析
CREATE INDEX idx_saleorder_customer
ON SaleOrder(customer_id);

-- 5. 销售顾问+订单创建时间联合索引
-- 优化目标：加快按销售顾问进行月度、季度业绩统计和排名
CREATE INDEX idx_saleorder_advisor_create_time
ON SaleOrder(sales_advisor_id, create_time);

-- 6. 服务工单客户+创建时间联合索引
-- 优化目标：加快查询客户完整服务历史、按时间筛选售后记录
CREATE INDEX idx_serviceorder_customer_create_time
ON ServiceOrder(customer_id, create_time);

-- 7. 意向信息客户+意向级别联合索引
-- 优化目标：加快按客户查询意向记录，以及按意向级别筛选潜在客户
CREATE INDEX idx_intention_customer_level
ON Intention(customer_id, intention_level);

-- 8. 车辆状态记录车辆+变更时间联合索引
-- 优化目标：加快查询某车辆状态变更历史、追踪库存状态变化过程
CREATE INDEX idx_statusrecord_vehicle_change_time
ON VehicleStatusRecord(vehicle_id, change_time);
