package com.wuxi.app_backend.mapper;

import com.wuxi.app_backend.dto.VehicleInboundRequest;
import com.wuxi.app_backend.dto.VehicleQueryRequest;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Options;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;
import java.util.Map;

@Mapper
public interface VehicleMapper {

    @Insert("""
            INSERT INTO Vehicle (
                vin,
                color,
                production_date,
                in_stock_date,
                purchase_cost,
                suggested_retail_price,
                current_status,
                model_id
            ) VALUES (
                #{vin},
                #{color},
                #{productionDate},
                #{inStockDate},
                #{purchaseCost},
                #{suggestedRetailPrice},
                #{currentStatus},
                #{modelId}
            )
            """)
    @Options(useGeneratedKeys = true, keyProperty = "vehicleId", keyColumn = "vehicle_id")
    int insertVehicle(VehicleInboundRequest request);

    // SQL defined in resources/mapper/VehicleMapper.xml
    //这里的报错是正常的，不必理会
    List<Map<String, Object>> searchVehicles(VehicleQueryRequest request);

    @Update("UPDATE Vehicle SET current_status = #{status} WHERE vehicle_id = #{vehicleId}")
    int updateStatus(@Param("vehicleId") Integer vehicleId, @Param("status") String status);

    @Select("""
            SELECT
                m.model_id AS modelId,
                b.brand_name AS brandName,
                s.series_name AS seriesName,
                m.model_year AS modelYear,
                m.config_name AS configName,
                CONCAT(b.brand_name, ' ', s.series_name, ' ', m.model_year, '款 ', m.config_name) AS displayName,
                m.guide_price AS guidePrice
            FROM Model m
            JOIN Series s ON m.series_id = s.series_id
            JOIN Brand b ON s.brand_id = b.brand_id
            ORDER BY b.brand_name, s.series_name, m.model_year DESC, m.config_name
            """)
    List<Map<String, Object>> getModelsForDropdown();

    @Select("""
            SELECT
                m.model_id AS modelId,
                b.brand_name AS brandName,
                s.series_name AS seriesName,
                CONCAT(m.model_year, ' ', m.config_name) AS modelName,
                m.safety_stock_threshold AS safetyStockThreshold,
                SUM(CASE WHEN v.current_status = '\u5728\u5e93' THEN 1 ELSE 0 END) AS inStockCount,
                SUM(CASE WHEN v.current_status = '\u5df2\u9501\u5b9a' THEN 1 ELSE 0 END) AS lockedCount,
                SUM(CASE WHEN v.current_status = '\u5728\u9014' THEN 1 ELSE 0 END) AS inTransitCount,
                'warning' AS inventoryStatus
            FROM Model m
            JOIN Series s ON m.series_id = s.series_id
            JOIN Brand b ON s.brand_id = b.brand_id
            LEFT JOIN Vehicle v ON m.model_id = v.model_id
            GROUP BY m.model_id, b.brand_name, s.series_name, m.model_year, m.config_name, m.safety_stock_threshold
            HAVING SUM(CASE WHEN v.current_status = '\u5728\u5e93' THEN 1 ELSE 0 END) < m.safety_stock_threshold
            ORDER BY inStockCount ASC, b.brand_name, s.series_name, m.model_year, m.config_name
            """)
    List<Map<String, Object>> getInventoryWarnings();
}
