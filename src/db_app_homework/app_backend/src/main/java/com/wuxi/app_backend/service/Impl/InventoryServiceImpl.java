package com.wuxi.app_backend.service.Impl;

import com.wuxi.app_backend.common.DbStatus;
import com.wuxi.app_backend.dto.VehicleInboundRequest;
import com.wuxi.app_backend.dto.VehicleQueryRequest;
import com.wuxi.app_backend.mapper.VehicleMapper;
import com.wuxi.app_backend.service.InventoryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class InventoryServiceImpl implements InventoryService {

    private final VehicleMapper vehicleMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Integer inboundVehicle(VehicleInboundRequest request) {
        if (request.getVin() == null || request.getVin().isBlank()) {
            throw new IllegalArgumentException("vin can not be blank");
        }
        if (request.getModelId() == null) {
            throw new IllegalArgumentException("modelId can not be null");
        }
        if (request.getInStockDate() == null) {
            request.setInStockDate(LocalDate.now());
        }
        if (request.getCurrentStatus() == null || request.getCurrentStatus().isBlank()) {
            request.setCurrentStatus(DbStatus.VEHICLE_IN_STOCK);
        }

        vehicleMapper.insertVehicle(request);
        return request.getVehicleId();
    }

    @Override
    public List<Map<String, Object>> searchVehicles(VehicleQueryRequest request) {
        return vehicleMapper.searchVehicles(request);
    }

    @Override
    public List<Map<String, Object>> getInventoryWarnings() {
        return vehicleMapper.getInventoryWarnings();
    }

    @Override
    public List<Map<String, Object>> getModelsForDropdown() {
        return vehicleMapper.getModelsForDropdown();
    }

    @Override
    public void confirmArrival(Integer vehicleId) {
        vehicleMapper.updateStatus(vehicleId, "\u5728\u5e93");
    }
}
