import api from './index'

export interface VehicleInboundRequest {
  modelId: number
  vin: string
  color: string
  productionDate?: string
  purchaseCost: number
  suggestedRetailPrice?: number
}

export interface VehicleQueryRequest {
  modelId?: number
  color?: string
  status?: string
}

export const inventoryApi = {
  // 车辆入库
  inboundVehicle(data: VehicleInboundRequest) {
    return api.post('/inventory/vehicles/inbound', data)
  },

  // 查询车辆库存
  searchVehicles(params: VehicleQueryRequest) {
    return api.get('/inventory/vehicles', { params })
  },

  // 查看库存预警报表
  getInventoryWarnings() {
    return api.get('/inventory/warnings')
  },

  // 获取车型下拉列表
  getModelsForDropdown() {
    return api.get('/inventory/models')
  },

  // 确认在途车辆入库
  confirmArrival(vehicleId: number) {
    return api.post(`/inventory/vehicles/${vehicleId}/confirm-arrival`)
  }
}
