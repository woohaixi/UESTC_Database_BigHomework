package com.wuxi.app_backend.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
public class SalesOrderCreateRequest {


    private Integer customerId;
    private Integer salesAdvisorId;
    private Integer vehicleId;
    private String paymentMethod;
    private BigDecimal depositAmount;
    private String orderStatus;
    private LocalDateTime createTime;
    private LocalDateTime deliveryTime;
    private BigDecimal vehicleAmount;
    private BigDecimal insuranceAmount;
    private BigDecimal accessoryAmount;
    private BigDecimal licenseAmount;
    private BigDecimal discountAmount;
    private Integer newOrderId;
}
