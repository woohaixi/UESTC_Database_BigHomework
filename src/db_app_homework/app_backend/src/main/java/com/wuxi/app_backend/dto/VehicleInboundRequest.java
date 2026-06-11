package com.wuxi.app_backend.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
public class VehicleInboundRequest {

    private Integer vehicleId;
    private String vin;
    private String color;
    private LocalDate productionDate;
    private LocalDate inStockDate;
    private BigDecimal purchaseCost;
    private BigDecimal suggestedRetailPrice;
    private String currentStatus;
    private Integer modelId;
}
