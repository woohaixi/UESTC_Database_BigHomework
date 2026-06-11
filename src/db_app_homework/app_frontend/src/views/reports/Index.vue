<template>
  <div class="reports-container">
    <el-row :gutter="20">
      <!-- 销售业绩榜 -->
      <el-col :span="24" style="margin-bottom: 20px">
        <el-card shadow="hover">
          <template #header>
            <div class="card-header">
              <span>🏆 销售业绩排行榜</span>
              <el-button type="primary" size="small" @click="loadSalesPerformance" :loading="performanceLoading">
                <el-icon><Refresh /></el-icon>
                刷新
              </el-button>
            </div>
          </template>

          <el-table :data="salesPerformance" border stripe v-loading="performanceLoading">
            <el-table-column label="排名" width="80" align="center">
              <template #default="{ $index }">
                <el-tag v-if="$index === 0" type="danger" effect="dark">🥇</el-tag>
                <el-tag v-else-if="$index === 1" type="warning" effect="dark">🥈</el-tag>
                <el-tag v-else-if="$index === 2" type="success" effect="dark">🥉</el-tag>
                <span v-else>{{ $index + 1 }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="advisorId" label="员工ID" width="100" />
            <el-table-column prop="advisorName" label="销售顾问" width="150" />
            <el-table-column prop="completedOrderCount" label="销售数量" width="120" align="center">
              <template #default="{ row }">
                <el-tag type="primary">{{ row.completedOrderCount }} 台</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="salesAmount" label="销售总额" width="180">
              <template #default="{ row }">
                <span style="color: #f56c6c; font-weight: bold; font-size: 16px">
                  ¥{{ row.salesAmount?.toLocaleString() }}
                </span>
              </template>
            </el-table-column>
            <el-table-column prop="averageOrderAmount" label="平均单价" width="150">
              <template #default="{ row }">
                ¥{{ row.averageOrderAmount?.toLocaleString() }}
              </template>
            </el-table-column>
          </el-table>

          <div v-if="salesPerformance.length === 0 && !performanceLoading" class="empty-state">
            <el-empty description="暂无销售数据" />
          </div>
        </el-card>
      </el-col>

      <!-- 畅销车型排行 -->
      <el-col :span="24" style="margin-bottom: 20px">
        <el-card shadow="hover">
          <template #header>
            <div class="card-header">
              <span>🚗 畅销车型排行榜</span>
              <el-button type="primary" size="small" @click="loadTopModels" :loading="modelsLoading">
                <el-icon><Refresh /></el-icon>
                刷新
              </el-button>
            </div>
          </template>

          <el-table :data="topModels" border stripe v-loading="modelsLoading">
            <el-table-column label="排名" width="80" align="center">
              <template #default="{ $index }">
                <el-tag v-if="$index === 0" type="danger" effect="dark">TOP1</el-tag>
                <el-tag v-else-if="$index === 1" type="warning" effect="dark">TOP2</el-tag>
                <el-tag v-else-if="$index === 2" type="success" effect="dark">TOP3</el-tag>
                <span v-else>{{ $index + 1 }}</span>
              </template>
            </el-table-column>
            <el-table-column prop="modelName" label="车型名称" min-width="200" />
            <el-table-column prop="brandName" label="品牌" width="150" />
            <el-table-column prop="seriesName" label="系列" width="150" />
            <el-table-column prop="salesCount" label="销售数量" width="120" align="center">
              <template #default="{ row }">
                <el-tag type="success">{{ row.salesCount }} 台</el-tag>
              </template>
            </el-table-column>
            <el-table-column prop="salesAmount" label="销售总额" width="180">
              <template #default="{ row }">
                <span style="color: #67c23a; font-weight: bold; font-size: 16px">
                  ¥{{ row.salesAmount?.toLocaleString() }}
                </span>
              </template>
            </el-table-column>
          </el-table>

          <div v-if="topModels.length === 0 && !modelsLoading" class="empty-state">
            <el-empty description="暂无销售数据" />
          </div>
        </el-card>
      </el-col>

      <!-- 月度销售统计 -->
      <el-col :span="24">
        <el-card shadow="hover">
          <template #header>
            <div class="card-header">
              <span>📊 月度销售统计</span>
              <div>
                <el-date-picker
                  v-model="selectedMonth"
                  type="month"
                  placeholder="选择月份"
                  format="YYYY-MM"
                  value-format="YYYY-MM"
                  style="margin-right: 10px"
                />
                <el-button type="primary" size="small" @click="loadMonthlyReport" :loading="monthlyLoading">
                  <el-icon><Search /></el-icon>
                  查询
                </el-button>
              </div>
            </div>
          </template>

          <div v-if="monthlyReport" v-loading="monthlyLoading">
            <el-row :gutter="20" style="margin-bottom: 20px">
              <el-col :span="6">
                <el-statistic title="总销售数量" :value="monthlyReport.overview?.[0]?.completedOrderCount || 0">
                  <template #suffix>台</template>
                </el-statistic>
              </el-col>
              <el-col :span="6">
                <el-statistic title="总销售额" :value="monthlyReport.overview?.[0]?.salesAmount || 0" :precision="2">
                  <template #prefix>¥</template>
                </el-statistic>
              </el-col>
              <el-col :span="6">
                <el-statistic title="平均单价" :value="monthlyReport.overview?.[0]?.averageOrderAmount || 0" :precision="2">
                  <template #prefix>¥</template>
                </el-statistic>
              </el-col>
              <el-col :span="6">
                <el-statistic title="总利润" :value="monthlyReport.overview?.[0]?.grossProfit || 0" :precision="2">
                  <template #prefix>¥</template>
                </el-statistic>
              </el-col>
            </el-row>

            <el-divider />

            <h4 style="margin-bottom: 16px">🏆 销售顾问排行</h4>
            <el-table :data="monthlyReport.advisorRanking" border stripe style="margin-bottom: 20px">
              <el-table-column label="排名" width="80" align="center">
                <template #default="{ $index }">
                  <el-tag v-if="$index === 0" type="danger">1</el-tag>
                  <el-tag v-else-if="$index === 1" type="warning">2</el-tag>
                  <el-tag v-else-if="$index === 2" type="success">3</el-tag>
                  <span v-else>{{ $index + 1 }}</span>
                </template>
              </el-table-column>
              <el-table-column prop="advisorName" label="销售顾问" width="150" />
              <el-table-column prop="orderCount" label="订单数" width="100" align="center" />
              <el-table-column prop="salesAmount" label="销售额" width="150">
                <template #default="{ row }">
                  ¥{{ row.salesAmount?.toLocaleString() }}
                </template>
              </el-table-column>
              <el-table-column prop="grossProfit" label="毛利润" width="150">
                <template #default="{ row }">
                  ¥{{ row.grossProfit?.toLocaleString() }}
                </template>
              </el-table-column>
            </el-table>

            <el-divider />

            <h4 style="margin-bottom: 16px">🚗 车型销售明细</h4>
            <el-table :data="monthlyReport.modelRanking" border stripe>
              <el-table-column prop="modelName" label="车型名称" min-width="200" />
              <el-table-column prop="brandName" label="品牌" width="120" />
              <el-table-column prop="seriesName" label="系列" width="120" />
              <el-table-column prop="salesCount" label="销售数量" width="120" align="center">
                <template #default="{ row }">
                  <el-tag type="success">{{ row.salesCount }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column prop="salesAmount" label="销售额" width="180">
                <template #default="{ row }">
                  ¥{{ row.salesAmount?.toLocaleString() }}
                </template>
              </el-table-column>
            </el-table>
          </div>

          <div v-else class="empty-state">
            <el-empty description="请选择月份查询统计数据" />
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { Refresh, Search } from '@element-plus/icons-vue'
import { reportApi } from '../../api/report'

const performanceLoading = ref(false)
const modelsLoading = ref(false)
const monthlyLoading = ref(false)
const salesPerformance = ref<any[]>([])
const topModels = ref<any[]>([])
const monthlyReport = ref<any>(null)
const selectedMonth = ref('')

const loadSalesPerformance = async () => {
  try {
    performanceLoading.value = true
    const response = await reportApi.getSalesPerformance()
    if (response.success) {
      salesPerformance.value = response.data || []
    } else {
      ElMessage.error(response.message || '加载失败')
    }
  } catch (error: any) {
    ElMessage.error('加载失败，请稍后重试')
  } finally {
    performanceLoading.value = false
  }
}

const loadTopModels = async () => {
  try {
    modelsLoading.value = true
    const response = await reportApi.getTopModels()
    if (response.success) {
      topModels.value = response.data || []
    } else {
      ElMessage.error(response.message || '加载失败')
    }
  } catch (error: any) {
    ElMessage.error('加载失败，请稍后重试')
  } finally {
    modelsLoading.value = false
  }
}

const loadMonthlyReport = async () => {
  if (!selectedMonth.value) {
    ElMessage.warning('请选择月份')
    return
  }

  try {
    monthlyLoading.value = true
    const [year, month] = selectedMonth.value.split('-')
    const response = await reportApi.getMonthlyReport(parseInt(year), parseInt(month))
    if (response.success) {
      monthlyReport.value = response.data
    } else {
      ElMessage.error(response.message || '加载失败')
    }
  } catch (error: any) {
    ElMessage.error('加载失败，请稍后重试')
  } finally {
    monthlyLoading.value = false
  }
}

onMounted(() => {
  loadSalesPerformance()
  loadTopModels()

  // 默认查询当前月份
  const now = new Date()
  selectedMonth.value = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`
  loadMonthlyReport()
})
</script>

<style scoped>
.reports-container {
  height: 100%;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-weight: bold;
  font-size: 16px;
}

.empty-state {
  padding: 40px 0;
}

:deep(.el-statistic__head) {
  font-size: 14px;
  color: #909399;
}

:deep(.el-statistic__content) {
  font-size: 28px;
  font-weight: bold;
  color: #303133;
}
</style>
