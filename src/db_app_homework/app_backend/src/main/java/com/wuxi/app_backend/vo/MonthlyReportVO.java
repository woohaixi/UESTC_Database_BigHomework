package com.wuxi.app_backend.vo;

import lombok.Data;

import java.util.List;
import java.util.Map;

@Data
public class MonthlyReportVO {

    private List<Map<String, Object>> overview;
    private List<Map<String, Object>> advisorRanking;
    private List<Map<String, Object>> modelRanking;
}
