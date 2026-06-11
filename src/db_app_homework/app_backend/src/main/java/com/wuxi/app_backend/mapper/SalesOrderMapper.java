package com.wuxi.app_backend.mapper;

import com.wuxi.app_backend.dto.SalesOrderCreateRequest;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Options;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;
import org.apache.ibatis.mapping.StatementType;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Mapper
public interface SalesOrderMapper {

    @Select("""
            {CALL sp_create_sales_order(
                #{customerId, mode=IN, jdbcType=INTEGER},
                #{salesAdvisorId, mode=IN, jdbcType=INTEGER},
                #{vehicleId, mode=IN, jdbcType=INTEGER},
                #{paymentMethod, mode=IN, jdbcType=VARCHAR},
                #{depositAmount, mode=IN, jdbcType=DECIMAL},
                #{orderStatus, mode=IN, jdbcType=VARCHAR},
                #{createTime, mode=IN, jdbcType=TIMESTAMP},
                #{deliveryTime, mode=IN, jdbcType=TIMESTAMP},
                #{vehicleAmount, mode=IN, jdbcType=DECIMAL},
                #{insuranceAmount, mode=IN, jdbcType=DECIMAL},
                #{accessoryAmount, mode=IN, jdbcType=DECIMAL},
                #{licenseAmount, mode=IN, jdbcType=DECIMAL},
                #{discountAmount, mode=IN, jdbcType=DECIMAL},
                #{newOrderId, mode=OUT, jdbcType=INTEGER}
            )}
            """)
    @Options(statementType = StatementType.CALLABLE)
    void callCreateSalesOrder(SalesOrderCreateRequest request);

    @Select("""
            SELECT
                so.order_id AS orderId,
                c.customer_name AS customerName,
                v.vin AS vin,
                CONCAT(m.model_year, ' ', m.config_name) AS modelName,
                so.total_amount AS totalAmount,
                so.deposit_amount AS depositAmount,
                so.payment_method AS paymentMethod,
                so.order_status AS orderStatus,
                so.create_time AS createTime,
                so.delivery_time AS deliveryTime,
                so.vehicle_id AS vehicleId
            FROM SaleOrder so
            JOIN Customer c ON so.customer_id = c.customer_id
            JOIN Vehicle v ON so.vehicle_id = v.vehicle_id
            JOIN Model m ON v.model_id = m.model_id
            WHERE so.sales_advisor_id = #{advisorId}
            ORDER BY so.create_time DESC, so.order_id DESC
            """)
    List<Map<String, Object>> getOrdersByAdvisor(Integer advisorId);

    @Select("SELECT order_status AS orderStatus, vehicle_id AS vehicleId, sales_advisor_id AS salesAdvisorId FROM SaleOrder WHERE order_id = #{orderId}")
    Map<String, Object> findById(Integer orderId);

    @Update("UPDATE SaleOrder SET order_status = #{status}, delivery_time = #{deliveryTime} WHERE order_id = #{orderId}")
    int updateStatusAndDeliveryTime(@Param("orderId") Integer orderId,
                                    @Param("status") String status,
                                    @Param("deliveryTime") LocalDateTime deliveryTime);

    @Update("UPDATE SaleOrder SET order_status = #{status}, cancel_time = #{cancelTime} WHERE order_id = #{orderId}")
    int updateStatusAndCancelTime(@Param("orderId") Integer orderId,
                                  @Param("status") String status,
                                  @Param("cancelTime") LocalDateTime cancelTime);
}
