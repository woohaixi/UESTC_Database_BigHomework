package com.wuxi.app_backend.service;

import com.wuxi.app_backend.dto.IntentionCreateRequest;
import com.wuxi.app_backend.dto.SalesLoginRequest;
import com.wuxi.app_backend.dto.SalesOrderCreateRequest;
import com.wuxi.app_backend.vo.EmployeeLoginVO;

import java.util.List;
import java.util.Map;

public interface SalesService {

    EmployeeLoginVO salesAdvisorLogin(Integer employeeId);

    EmployeeLoginVO salesAdvisorLoginByUsernamePassword(SalesLoginRequest request);

    Map<String, Object> createIntentionCustomer(IntentionCreateRequest request);

    Integer createSalesOrder(SalesOrderCreateRequest request);

    List<Map<String, Object>> getMyOrders(Integer advisorId);

    void deliverOrder(Integer orderId, Integer advisorId);

    void cancelOrder(Integer orderId, Integer advisorId);
}
