package com.wuxi.app_backend.controller;

import com.wuxi.app_backend.common.ApiResponse;
import com.wuxi.app_backend.dto.IntentionCreateRequest;
import com.wuxi.app_backend.dto.SalesLoginRequest;
import com.wuxi.app_backend.dto.SalesOrderCreateRequest;
import com.wuxi.app_backend.dto.VehicleQueryRequest;
import com.wuxi.app_backend.mapper.CustomerMapper;
import com.wuxi.app_backend.mapper.VehicleMapper;
import com.wuxi.app_backend.service.SalesService;
import com.wuxi.app_backend.vo.EmployeeLoginVO;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/sales")
public class SalesController {

    private final SalesService salesService;
    private final CustomerMapper customerMapper;
    private final VehicleMapper vehicleMapper;

    @PostMapping("/login")
    public ApiResponse<EmployeeLoginVO> salesAdvisorLogin(@RequestBody SalesLoginRequest request) {
        return ApiResponse.success("登录成功", salesService.salesAdvisorLoginByUsernamePassword(request));
    }

    @PostMapping("/intentions")
    public ApiResponse<Map<String, Object>> createIntentionCustomer(@RequestBody IntentionCreateRequest request) {
        return ApiResponse.success("intention customer created", salesService.createIntentionCustomer(request));
    }

    @PostMapping("/orders")
    public ApiResponse<Integer> createSalesOrder(@RequestBody SalesOrderCreateRequest request) {
        return ApiResponse.success("sales order created", salesService.createSalesOrder(request));
    }

    @GetMapping("/orders/my")
    public ApiResponse<List<Map<String, Object>>> getMyOrders(@RequestParam Integer advisorId) {
        return ApiResponse.success(salesService.getMyOrders(advisorId));
    }

    @PostMapping("/orders/{orderId}/deliver")
    public ApiResponse<Void> deliverOrder(@PathVariable Integer orderId, @RequestParam Integer advisorId) {
        salesService.deliverOrder(orderId, advisorId);
        return ApiResponse.success("交车成功", null);
    }

    @PostMapping("/orders/{orderId}/cancel")
    public ApiResponse<Void> cancelOrder(@PathVariable Integer orderId, @RequestParam Integer advisorId) {
        salesService.cancelOrder(orderId, advisorId);
        return ApiResponse.success("订单已取消", null);
    }

    @GetMapping("/customers/search")
    public ApiResponse<Map<String, Object>> searchCustomerByPhone(@RequestParam String phone) {
        Map<String, Object> customer = customerMapper.findByPhone(phone);
        if (customer == null) {
            return ApiResponse.fail("未找到该电话对应的客户");
        }
        return ApiResponse.success(customer);
    }

    @GetMapping("/vehicles/available")
    public ApiResponse<List<Map<String, Object>>> getAvailableVehicles(
            @RequestParam(required = false) Integer modelId,
            @RequestParam(required = false) String color,
            @RequestParam(required = false) String vinKeyword) {
        VehicleQueryRequest req = new VehicleQueryRequest();
        req.setCurrentStatus("在库");
        req.setModelId(modelId);
        req.setColor(color);
        req.setVinKeyword(vinKeyword);
        return ApiResponse.success(vehicleMapper.searchVehicles(req));
    }
}
