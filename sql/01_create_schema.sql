CREATE TABLE Brand (
    brand_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '品牌ID',
    brand_name VARCHAR(100) NOT NULL UNIQUE COMMENT '品牌名称'
) COMMENT = '品牌表';

CREATE TABLE Series (
    series_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '车系ID',
    series_name VARCHAR(100) NOT NULL COMMENT '车系名称',
    brand_id INT NOT NULL COMMENT '所属品牌ID',
    CONSTRAINT fk_series_brand
        FOREIGN KEY (brand_id) REFERENCES Brand(brand_id)
) COMMENT = '车系表';

CREATE TABLE Model (
    model_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '车型ID',
    model_year INT NOT NULL COMMENT '年款',
    config_name VARCHAR(100) NOT NULL COMMENT '配置名称',
    guide_price DECIMAL(12,2) NOT NULL COMMENT '指导价',
    displacement DECIMAL(4,1) COMMENT '排量',
    vehicle_type VARCHAR(50) COMMENT '车型类型',
    safety_stock_threshold INT DEFAULT 0 COMMENT '安全库存阈值',
    series_id INT NOT NULL COMMENT '所属车系ID',
    CONSTRAINT fk_model_series
        FOREIGN KEY (series_id) REFERENCES Series(series_id)
) COMMENT = '车型表';

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '客户ID',
    customer_name VARCHAR(50) NOT NULL COMMENT '客户姓名',
    gender VARCHAR(10) COMMENT '性别',
    phone VARCHAR(20) COMMENT '手机号',
    id_card VARCHAR(30) COMMENT '身份证号',
    home_address VARCHAR(255) COMMENT '家庭地址',
    first_visit_date DATE COMMENT '首次到店日期',
    customer_source VARCHAR(100) COMMENT '客户来源'
) COMMENT = '客户表';

CREATE TABLE Department (
    department_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '部门ID',
    department_name VARCHAR(100) NOT NULL UNIQUE COMMENT '部门名称'
) COMMENT = '部门表';

CREATE TABLE Employee (
    employee_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '员工ID',
    employee_name VARCHAR(50) NOT NULL COMMENT '员工姓名',
    employee_no VARCHAR(30) NOT NULL UNIQUE COMMENT '工号',
    role_name VARCHAR(50) NOT NULL COMMENT '角色',
    department_id INT NOT NULL COMMENT '所属部门ID',
    hire_date DATE COMMENT '入职日期',
    manager_id INT COMMENT '上级主管ID',
    username VARCHAR(50)  UNIQUE COMMENT '用户名',
    password VARCHAR(255) COMMENT '密码',
    CONSTRAINT fk_employee_department
        FOREIGN KEY (department_id) REFERENCES Department(department_id),
    CONSTRAINT fk_employee_manager
        FOREIGN KEY (manager_id) REFERENCES Employee(employee_id)
) COMMENT = '员工表';

CREATE TABLE Vehicle (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '车辆内部ID',
    vin VARCHAR(50) NOT NULL UNIQUE COMMENT 'VIN码',
    color VARCHAR(30) COMMENT '颜色',
    production_date DATE COMMENT '生产日期',
    in_stock_date DATE COMMENT '入库日期',
    purchase_cost DECIMAL(12,2) COMMENT '采购成本',
    suggested_retail_price DECIMAL(12,2) COMMENT '建议零售价',
    current_status VARCHAR(20) NOT NULL COMMENT '当前状态：在库、已锁定、已售出、在途',
    model_id INT NOT NULL COMMENT '所属车型ID',
    CONSTRAINT fk_vehicle_model
        FOREIGN KEY (model_id) REFERENCES Model(model_id)
) COMMENT = '库存车辆表';

CREATE TABLE Intention (
    intention_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '意向ID',
    intention_level VARCHAR(20) COMMENT '意向级别',
    budget DECIMAL(12,2) COMMENT '预算',
    remark VARCHAR(255) COMMENT '备注',
    next_contact_time DATETIME COMMENT '下次联系时间',
    customer_id INT NOT NULL COMMENT '客户ID',
    intention_model_id INT NOT NULL COMMENT '意向车型ID',
    follow_up_advisor_id INT NOT NULL COMMENT '跟进顾问ID',
    CONSTRAINT fk_intention_customer
        FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    CONSTRAINT fk_intention_model
        FOREIGN KEY (intention_model_id) REFERENCES Model(model_id),
    CONSTRAINT fk_intention_employee
        FOREIGN KEY (follow_up_advisor_id) REFERENCES Employee(employee_id)
) COMMENT = '客户意向表';

CREATE TABLE SaleOrder (
    order_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '销售订单号',
    total_amount DECIMAL(12,2) COMMENT '订单总金额',
    deposit_amount DECIMAL(12,2) COMMENT '定金金额',
    payment_method VARCHAR(50) COMMENT '付款方式',
    order_status VARCHAR(20) NOT NULL COMMENT '订单状态：已完成、已付定金、已取消',
    create_time DATETIME NOT NULL COMMENT '创建时间',
    delivery_time DATETIME COMMENT '交车时间',
    cancel_time DATETIME COMMENT '取消时间',
    customer_id INT NOT NULL COMMENT '客户ID',
    sales_advisor_id INT NOT NULL COMMENT '销售顾问ID',
    vehicle_id INT NOT NULL COMMENT '车辆内部ID',
    CONSTRAINT fk_saleorder_customer
        FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    CONSTRAINT fk_saleorder_employee
        FOREIGN KEY (sales_advisor_id) REFERENCES Employee(employee_id),
    CONSTRAINT fk_saleorder_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id)
) COMMENT = '销售订单表';

CREATE TABLE OrderItem (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '订单明细ID',
    item_type VARCHAR(50) NOT NULL COMMENT '明细类型：整车、保险、精品、上牌、折扣',
    item_description VARCHAR(255) COMMENT '项目描述',
    quantity INT NOT NULL DEFAULT 1 COMMENT '数量',
    unit_price DECIMAL(12,2) NOT NULL COMMENT '单价',
    amount DECIMAL(12,2) NOT NULL COMMENT '金额',
    order_id INT NOT NULL COMMENT '所属订单号',
    CONSTRAINT fk_orderitem_order
        FOREIGN KEY (order_id) REFERENCES SaleOrder(order_id)
) COMMENT = '销售订单明细表';

CREATE TABLE ServiceOrder (
    service_order_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '服务工单号',
    service_type VARCHAR(50) NOT NULL COMMENT '服务类型：保养、维修',
    create_time DATETIME NOT NULL COMMENT '创建时间',
    expected_finish_time DATETIME COMMENT '预计完成时间',
    total_cost DECIMAL(12,2) COMMENT '总费用',
    status VARCHAR(20) NOT NULL COMMENT '工单状态：已创建、进行中、已完成',
    customer_id INT NOT NULL COMMENT '客户ID',
    vehicle_id INT NOT NULL COMMENT '车辆内部ID',
    service_advisor_id INT NOT NULL COMMENT '服务顾问ID',
    CONSTRAINT fk_serviceorder_customer
        FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    CONSTRAINT fk_serviceorder_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id),
    CONSTRAINT fk_serviceorder_employee
        FOREIGN KEY (service_advisor_id) REFERENCES Employee(employee_id)
) COMMENT = '服务工单表';

CREATE TABLE ServiceItem (
    service_item_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '服务明细ID',
    item_type VARCHAR(50) COMMENT '明细类型：工时、配件',
    item_name VARCHAR(100) NOT NULL COMMENT '服务项目或配件名称',
    quantity INT NOT NULL COMMENT '数量',
    unit_price DECIMAL(12,2) NOT NULL COMMENT '单价',
    amount DECIMAL(12,2) NOT NULL COMMENT '金额',
    service_order_id INT NOT NULL COMMENT '所属工单号',
    CONSTRAINT fk_serviceitem_serviceorder
        FOREIGN KEY (service_order_id) REFERENCES ServiceOrder(service_order_id)
) COMMENT = '服务工单明细表';

CREATE TABLE VehicleStatusRecord (
    record_id INT PRIMARY KEY AUTO_INCREMENT COMMENT '状态记录ID',
    vehicle_id INT NOT NULL COMMENT '车辆内部ID',
    old_status VARCHAR(20) COMMENT '原状态',
    new_status VARCHAR(20) NOT NULL COMMENT '新状态',
    change_time DATETIME NOT NULL COMMENT '变更时间',
    change_reason VARCHAR(255) COMMENT '变更原因',
    related_order_id INT COMMENT '关联订单号',
    CONSTRAINT fk_statusrecord_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id),
    CONSTRAINT fk_statusrecord_order
        FOREIGN KEY (related_order_id) REFERENCES SaleOrder(order_id)
) COMMENT = '车辆状态变更记录表';
