package com.wuxi.app_backend.service;

import com.wuxi.app_backend.dto.VehicleInboundRequest;
import com.wuxi.app_backend.dto.VehicleQueryRequest;

import java.util.List;
import java.util.Map;

public interface InventoryService {

    Integer inboundVehicle(VehicleInboundRequest request);

    List<Map<String, Object>> searchVehicles(VehicleQueryRequest request);

    List<Map<String, Object>> getInventoryWarnings();

    List<Map<String, Object>> getModelsForDropdown();

    void confirmArrival(Integer vehicleId);
}
