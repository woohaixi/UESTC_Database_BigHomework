import api from './index'

export interface SalesLoginRequest {
  username: string
  password: string
}

export interface IntentionCreateRequest {
  customerName: string
  phone: string
  gender?: string
  idCard?: string
  homeAddress?: string
  customerSource?: string
  intentionModelId: number
  followUpAdvisorId: number
  intentionLevel?: string
  budget?: number | null
  remark?: string
}

export interface SalesOrderCreateRequest {
  customerId: number | null
  vehicleId: number | null
  salesAdvisorId: number
  vehicleAmount: number | null
  depositAmount?: number | null
  insuranceAmount?: number | null
  accessoryAmount?: number | null
  licenseAmount?: number | null
  discountAmount?: number | null
  paymentMethod: string
  deliveryTime?: Date | null
}

export const salesApi = {
  // 销售顾问登录
  login(data: SalesLoginRequest) {
    return api.post('/sales/login', data)
  },

  // 按电话查询客户
  searchCustomerByPhone(phone: string) {
    return api.get('/sales/customers/search', { params: { phone } })
  },

  // 查询在库车辆
  getAvailableVehicles(params?: { modelId?: number; color?: string; vinKeyword?: string }) {
    return api.get('/sales/vehicles/available', { params })
  },
  // 创建意向客户
  createIntention(data: IntentionCreateRequest) {
    return api.post('/sales/intentions', data)
  },

  // 创建销售订单
  createOrder(data: SalesOrderCreateRequest) {
    return api.post('/sales/orders', data)
  },

  // 查询我的订单
  getMyOrders(advisorId: number) {
    return api.get('/sales/orders/my', { params: { advisorId } })
  },

  // 交车
  deliverOrder(orderId: number, advisorId: number) {
    return api.post(`/sales/orders/${orderId}/deliver`, null, { params: { advisorId } })
  },

  // 取消订单
  cancelOrder(orderId: number, advisorId: number) {
    return api.post(`/sales/orders/${orderId}/cancel`, null, { params: { advisorId } })
  }
}
