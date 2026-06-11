import api from './index'

export const reportApi = {
  // 查询销售业绩榜
  getSalesPerformance() {
    return api.get('/reports/sales-performance')
  },

  // 查询畅销车型排行
  getTopModels() {
    return api.get('/reports/top-models')
  },

  // 生成月度销售统计
  getMonthlyReport(year: number, month: number) {
    return api.get('/reports/monthly', { params: { year, month } })
  }
}
