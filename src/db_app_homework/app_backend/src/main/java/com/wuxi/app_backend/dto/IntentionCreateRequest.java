package com.wuxi.app_backend.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
public class IntentionCreateRequest {

    private Integer customerId;
    private Integer intentionId;
    private Integer followUpAdvisorId;
    private String customerName;
    private String gender;
    private String phone;
    private String idCard;
    private String homeAddress;
    private LocalDate firstVisitDate;
    private String customerSource;
    private Integer intentionModelId;
    private String intentionLevel;
    private BigDecimal budget;
    private String remark;
    private LocalDateTime nextContactTime;
}
