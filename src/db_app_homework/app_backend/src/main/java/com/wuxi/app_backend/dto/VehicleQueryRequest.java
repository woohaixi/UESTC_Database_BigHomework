package com.wuxi.app_backend.dto;

import lombok.Data;

@Data
public class
VehicleQueryRequest {

    private String currentStatus;
    private Integer modelId;
    private String vinKeyword;
    private String color;
}
