package com.wuxi.app_backend.controller;

import com.wuxi.app_backend.common.ApiResponse;
import com.wuxi.app_backend.service.ReportService;
import com.wuxi.app_backend.vo.MonthlyReportVO;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/reports")
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/sales-performance")
    public ApiResponse<List<Map<String, Object>>> getSalesPerformanceLeaderboard() {
        return ApiResponse.success(reportService.getSalesPerformanceLeaderboard());
    }

    @GetMapping("/top-models")
    public ApiResponse<List<Map<String, Object>>> getTopSellingModels() {
        return ApiResponse.success(reportService.getTopSellingModels());
    }

    @GetMapping("/monthly")
    public ApiResponse<MonthlyReportVO> getMonthlyReport(@RequestParam Integer year, @RequestParam Integer month) {
        return ApiResponse.success(reportService.getMonthlyReport(year, month));
    }
}
