package com.wuxi.app_backend.service;

import com.wuxi.app_backend.vo.MonthlyReportVO;

import java.util.List;
import java.util.Map;

public interface ReportService {

    List<Map<String, Object>> getSalesPerformanceLeaderboard();

    List<Map<String, Object>> getTopSellingModels();

    MonthlyReportVO getMonthlyReport(Integer year, Integer month);
}
