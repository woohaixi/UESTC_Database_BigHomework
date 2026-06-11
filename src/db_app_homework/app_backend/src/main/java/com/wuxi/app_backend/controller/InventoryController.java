package com.wuxi.app_backend.controller;

import com.wuxi.app_backend.common.ApiResponse;
import com.wuxi.app_backend.dto.VehicleInboundRequest;
import com.wuxi.app_backend.dto.VehicleQueryRequest;
import com.wuxi.app_backend.service.InventoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/inventory")
public class InventoryController {

    private final InventoryService inventoryService;

    @PostMapping("/vehicles/inbound")
    public ApiResponse<Integer> inboundVehicle(@RequestBody VehicleInboundRequest request) {
        return ApiResponse.success("vehicle inbound success", inventoryService.inboundVehicle(request));
    }

    @GetMapping("/vehicles")
    public ApiResponse<List<Map<String, Object>>> searchVehicles(@ModelAttribute VehicleQueryRequest request) {
        return ApiResponse.success(inventoryService.searchVehicles(request));
    }

    @GetMapping("/warnings")
    public ApiResponse<List<Map<String, Object>>> getInventoryWarnings() {
        return ApiResponse.success(inventoryService.getInventoryWarnings());
    }

    @GetMapping("/models")
    public ApiResponse<List<Map<String, Object>>> getModelsForDropdown() {
        return ApiResponse.success(inventoryService.getModelsForDropdown());
    }

    @PostMapping("/vehicles/{vehicleId}/confirm-arrival")
    public ApiResponse<Void> confirmArrival(@PathVariable Integer vehicleId) {
        inventoryService.confirmArrival(vehicleId);
        return ApiResponse.success("车辆已确认入库", null);
    }
}
