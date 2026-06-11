package com.wuxi.app_backend.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Mapper
public interface ReportMapper {

    @Select("""
            SELECT
                e.employee_id AS advisorId,
                e.employee_name AS advisorName,
                e.employee_no AS employeeNo,
                COUNT(CASE WHEN so.order_status = '\u5df2\u5b8c\u6210' THEN so.order_id END) AS completedOrderCount,
                COALESCE(SUM(CASE WHEN so.order_status = '\u5df2\u5b8c\u6210' THEN so.total_amount ELSE 0 END), 0) AS salesAmount,
                COALESCE(SUM(CASE WHEN so.order_status = '\u5df2\u5b8c\u6210' THEN so.total_amount - v.purchase_cost ELSE 0 END), 0) AS grossProfit,
                COALESCE(AVG(CASE WHEN so.order_status = '\u5df2\u5b8c\u6210' THEN so.total_amount END), 0) AS averageOrderAmount
            FROM Employee e
            LEFT JOIN SaleOrder so ON e.employee_id = so.sales_advisor_id
            LEFT JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            WHERE e.role_name LIKE '\u9500\u552e%'
            GROUP BY e.employee_id, e.employee_name, e.employee_no
            ORDER BY salesAmount DESC, completedOrderCount DESC, e.employee_id
            """)
    List<Map<String, Object>> getSalesPerformanceLeaderboard();

    @Select("""
            SELECT
                b.brand_name AS brandName,
                s.series_name AS seriesName,
                CONCAT(m.model_year, ' ', m.config_name) AS modelName,
                COUNT(*) AS salesCount,
                COALESCE(SUM(so.total_amount), 0) AS salesAmount
            FROM SaleOrder so
            JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            JOIN Model m ON v.model_id = m.model_id
            JOIN Series s ON m.series_id = s.series_id
            JOIN Brand b ON s.brand_id = b.brand_id
            WHERE so.order_status = '\u5df2\u5b8c\u6210'
            GROUP BY b.brand_name, s.series_name, m.model_year, m.config_name
            ORDER BY salesCount DESC, salesAmount DESC, b.brand_name, s.series_name
            LIMIT 5
            """)
    List<Map<String, Object>> getTopSellingModels();

    @Select("""
            SELECT
                COUNT(*) AS completedOrderCount,
                COALESCE(SUM(so.total_amount), 0) AS salesAmount,
                COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS grossProfit,
                COALESCE(AVG(so.total_amount), 0) AS averageOrderAmount
            FROM SaleOrder so
            JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            WHERE so.order_status = '\u5df2\u5b8c\u6210'
              AND so.delivery_time >= #{startTime}
              AND so.delivery_time < #{endTime}
            """)
    List<Map<String, Object>> getMonthlyOverview(@Param("startTime") LocalDateTime startTime,
                                                 @Param("endTime") LocalDateTime endTime);

    @Select("""
            SELECT
                e.employee_id AS advisorId,
                e.employee_name AS advisorName,
                COUNT(*) AS orderCount,
                COALESCE(SUM(so.total_amount), 0) AS salesAmount,
                COALESCE(SUM(so.total_amount - v.purchase_cost), 0) AS grossProfit
            FROM SaleOrder so
            JOIN Employee e ON so.sales_advisor_id = e.employee_id
            JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            WHERE so.order_status = '\u5df2\u5b8c\u6210'
              AND so.delivery_time >= #{startTime}
              AND so.delivery_time < #{endTime}
            GROUP BY e.employee_id, e.employee_name
            ORDER BY salesAmount DESC, orderCount DESC, e.employee_id
            """)
    List<Map<String, Object>> getMonthlyAdvisorRanking(@Param("startTime") LocalDateTime startTime,
                                                       @Param("endTime") LocalDateTime endTime);

    @Select("""
            SELECT
                b.brand_name AS brandName,
                s.series_name AS seriesName,
                CONCAT(m.model_year, ' ', m.config_name) AS modelName,
                COUNT(*) AS salesCount,
                COALESCE(SUM(so.total_amount), 0) AS salesAmount
            FROM SaleOrder so
            JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            JOIN Model m ON v.model_id = m.model_id
            JOIN Series s ON m.series_id = s.series_id
            JOIN Brand b ON s.brand_id = b.brand_id
            WHERE so.order_status = '\u5df2\u5b8c\u6210'
              AND so.delivery_time >= #{startTime}
              AND so.delivery_time < #{endTime}
            GROUP BY b.brand_name, s.series_name, m.model_year, m.config_name
            ORDER BY salesCount DESC, salesAmount DESC, b.brand_name, s.series_name
            """)
    List<Map<String, Object>> getMonthlyModelRanking(@Param("startTime") LocalDateTime startTime,
                                                     @Param("endTime") LocalDateTime endTime);
}
