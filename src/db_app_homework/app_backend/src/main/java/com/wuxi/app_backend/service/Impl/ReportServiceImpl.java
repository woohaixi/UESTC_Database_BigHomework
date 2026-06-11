package com.wuxi.app_backend.service.Impl;

import com.wuxi.app_backend.mapper.ReportMapper;
import com.wuxi.app_backend.service.ReportService;
import com.wuxi.app_backend.vo.MonthlyReportVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final ReportMapper reportMapper;

    @Override
    public List<Map<String, Object>> getSalesPerformanceLeaderboard() {
        return reportMapper.getSalesPerformanceLeaderboard();
    }

    @Override
    public List<Map<String, Object>> getTopSellingModels() {
        return reportMapper.getTopSellingModels();
    }

    @Override
    public MonthlyReportVO getMonthlyReport(Integer year, Integer month) {
        if (year == null || month == null) {
            throw new IllegalArgumentException("year and month can not be null");
        }
        if (month < 1 || month > 12) {
            throw new IllegalArgumentException("month must be between 1 and 12");
        }

        LocalDate startDate = LocalDate.of(year, month, 1);
        LocalDateTime startTime = startDate.atStartOfDay();
        LocalDateTime endTime = startDate.plusMonths(1).atStartOfDay();

        MonthlyReportVO reportVO = new MonthlyReportVO();
        reportVO.setOverview(reportMapper.getMonthlyOverview(startTime, endTime));
        reportVO.setAdvisorRanking(reportMapper.getMonthlyAdvisorRanking(startTime, endTime));
        reportVO.setModelRanking(reportMapper.getMonthlyModelRanking(startTime, endTime));
        return reportVO;
    }
}
