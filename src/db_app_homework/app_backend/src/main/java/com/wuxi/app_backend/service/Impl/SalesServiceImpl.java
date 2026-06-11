package com.wuxi.app_backend.service.Impl;

import com.wuxi.app_backend.common.DbStatus;
import com.wuxi.app_backend.dto.IntentionCreateRequest;
import com.wuxi.app_backend.dto.SalesLoginRequest;
import com.wuxi.app_backend.dto.SalesOrderCreateRequest;
import com.wuxi.app_backend.mapper.CustomerMapper;
import com.wuxi.app_backend.mapper.EmployeeMapper;
import com.wuxi.app_backend.mapper.IntentionMapper;
import com.wuxi.app_backend.mapper.SalesOrderMapper;
import com.wuxi.app_backend.mapper.VehicleMapper;
import com.wuxi.app_backend.service.SalesService;
import com.wuxi.app_backend.vo.EmployeeLoginVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class SalesServiceImpl implements SalesService {

    private final EmployeeMapper employeeMapper;
    private final CustomerMapper customerMapper;
    private final IntentionMapper intentionMapper;
    private final SalesOrderMapper salesOrderMapper;
    private final VehicleMapper vehicleMapper;

    @Override
    public EmployeeLoginVO salesAdvisorLogin(Integer employeeId) {
        if (employeeId == null) {
            throw new IllegalArgumentException("employeeId can not be null");
        }

        EmployeeLoginVO employee = employeeMapper.findSalesAdvisorById(employeeId);
        if (employee == null) {
            throw new IllegalArgumentException("employee does not exist or is not a sales advisor");
        }
        return employee;
    }

    @Override
    public EmployeeLoginVO salesAdvisorLoginByUsernamePassword(SalesLoginRequest request) {
        if (request.getUsername() == null || request.getUsername().isBlank()) {
            throw new IllegalArgumentException("用户名不能为空");
        }
        if (request.getPassword() == null || request.getPassword().isBlank()) {
            throw new IllegalArgumentException("密码不能为空");
        }

        // 使用参数化查询防止SQL注入
        EmployeeLoginVO employee = employeeMapper.findSalesAdvisorByUsernameAndPassword(
            request.getUsername(),
            request.getPassword()
        );

        if (employee == null) {
            throw new IllegalArgumentException("用户名或密码错误，或您不是销售顾问");
        }
        return employee;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> createIntentionCustomer(IntentionCreateRequest request) {
        if (request.getPhone() == null || request.getPhone().isBlank()) {
            throw new IllegalArgumentException("phone can not be blank");
        }
        if (request.getIntentionModelId() == null) {
            throw new IllegalArgumentException("intentionModelId can not be null");
        }
        if (request.getFollowUpAdvisorId() == null) {
            throw new IllegalArgumentException("followUpAdvisorId can not be null");
        }
        if (request.getNextContactTime() == null) {
            request.setNextContactTime(LocalDateTime.now());
        }
        if (request.getFirstVisitDate() == null) {
            request.setFirstVisitDate(LocalDate.now());
        }

        Map<String, Object> existingCustomer = customerMapper.findByPhone(request.getPhone());
        if (existingCustomer != null) {
            request.setCustomerId(((Number) existingCustomer.get("customerId")).intValue());
        } else {
            if (request.getCustomerName() == null || request.getCustomerName().isBlank()) {
                throw new IllegalArgumentException("customerName can not be blank for a new customer");
            }
            customerMapper.insertCustomer(request);
        }

        intentionMapper.insertIntention(request);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("customerId", request.getCustomerId());
        result.put("intentionId", request.getIntentionId());
        return result;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Integer createSalesOrder(SalesOrderCreateRequest request) {
        if (request.getCustomerId() == null || request.getSalesAdvisorId() == null || request.getVehicleId() == null) {
            throw new IllegalArgumentException("customerId, salesAdvisorId and vehicleId can not be null");
        }
        if (request.getVehicleAmount() == null || request.getVehicleAmount().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("vehicleAmount must be greater than 0");
        }
        if (request.getCreateTime() == null) {
            request.setCreateTime(LocalDateTime.now());
        }
        if (request.getOrderStatus() == null || request.getOrderStatus().isBlank()) {
            request.setOrderStatus(DbStatus.ORDER_DEPOSIT_PAID);
        }
        if (request.getDepositAmount() == null) {
            request.setDepositAmount(BigDecimal.ZERO);
        }
        if (request.getInsuranceAmount() == null) {
            request.setInsuranceAmount(BigDecimal.ZERO);
        }
        if (request.getAccessoryAmount() == null) {
            request.setAccessoryAmount(BigDecimal.ZERO);
        }
        if (request.getLicenseAmount() == null) {
            request.setLicenseAmount(BigDecimal.ZERO);
        }
        if (request.getDiscountAmount() == null) {
            request.setDiscountAmount(BigDecimal.ZERO);
        }

        salesOrderMapper.callCreateSalesOrder(request);
        if (request.getNewOrderId() == null) {
            throw new IllegalStateException("stored procedure did not return a new order id");
        }
        return request.getNewOrderId();
    }

    @Override
    public List<Map<String, Object>> getMyOrders(Integer advisorId) {
        if (advisorId == null) {
            throw new IllegalArgumentException("advisorId can not be null");
        }
        return salesOrderMapper.getOrdersByAdvisor(advisorId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deliverOrder(Integer orderId, Integer advisorId) {
        Map<String, Object> order = salesOrderMapper.findById(orderId);
        if (order == null) throw new IllegalArgumentException("订单不存在");
        if (!advisorId.equals(((Number) order.get("salesAdvisorId")).intValue()))
            throw new IllegalArgumentException("无权操作此订单");
        if (!DbStatus.ORDER_DEPOSIT_PAID.equals(order.get("orderStatus")))
            throw new IllegalStateException("只有【已付定金】的订单才能交车");

        salesOrderMapper.updateStatusAndDeliveryTime(orderId, DbStatus.ORDER_COMPLETED, LocalDateTime.now());
        vehicleMapper.updateStatus(((Number) order.get("vehicleId")).intValue(), DbStatus.VEHICLE_SOLD);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void cancelOrder(Integer orderId, Integer advisorId) {
        Map<String, Object> order = salesOrderMapper.findById(orderId);
        if (order == null) throw new IllegalArgumentException("订单不存在");
        if (!advisorId.equals(((Number) order.get("salesAdvisorId")).intValue()))
            throw new IllegalArgumentException("无权操作此订单");
        if (!DbStatus.ORDER_DEPOSIT_PAID.equals(order.get("orderStatus")))
            throw new IllegalStateException("只有【已付定金】的订单才能取消");

        salesOrderMapper.updateStatusAndCancelTime(orderId, DbStatus.ORDER_CANCELLED, LocalDateTime.now());
        vehicleMapper.updateStatus(((Number) order.get("vehicleId")).intValue(), DbStatus.VEHICLE_IN_STOCK);
    }
}
