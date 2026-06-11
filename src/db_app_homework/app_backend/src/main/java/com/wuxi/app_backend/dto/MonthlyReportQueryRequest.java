package com.wuxi.app_backend.dto;

import lombok.Data;

@Data
public class MonthlyReportQueryRequest {

    private Integer year;
    private Integer month;
}
