<template>
  <div class="inventory-container">
    <el-tabs v-model="activeTab" type="border-card">
      <!-- 车辆入库 -->
      <el-tab-pane label="车辆入库" name="inbound">
        <el-card shadow="never">
          <el-form :model="inboundForm" :rules="inboundRules" ref="inboundFormRef" label-width="130px" style="max-width:600px">

            <el-form-item label="车型" prop="modelId">
              <el-select
                v-model="inboundForm.modelId"
                placeholder="请选择车型"
                filterable
                style="width:100%"
                :loading="modelsLoading"
              >
                <el-option
                  v-for="m in models"
                  :key="m.modelId"
                  :label="m.displayName"
                  :value="m.modelId"
                />
              </el-select>
            </el-form-item>

            <el-form-item label="车架号(VIN)" prop="vin">
              <el-input v-model="inboundForm.vin" placeholder="请输入车架号" maxlength="50" show-word-limit />
            </el-form-item>

            <el-form-item label="颜色" prop="color">
              <el-select v-model="inboundForm.color" placeholder="请选择颜色" style="width:100%">
                <el-option label="白色" value="白色" />
                <el-option label="黑色" value="黑色" />
                <el-option label="银色" value="银色" />
                <el-option label="红色" value="红色" />
                <el-option label="蓝色" value="蓝色" />
                <el-option label="灰色" value="灰色" />
                <el-option label="棕色" value="棕色" />
                <el-option label="橙色" value="橙色" />
                <el-option label="绿色" value="绿色" />
                <el-option label="黄色" value="黄色" />
              </el-select>
            </el-form-item>

            <el-form-item label="生产日期" prop="productionDate">
              <el-date-picker
                v-model="inboundForm.productionDate"
                type="date"
                placeholder="请选择生产日期"
                value-format="YYYY-MM-DD"
                style="width:100%"
              />
            </el-form-item>

            <el-form-item label="采购价格" prop="purchaseCost">
              <el-input-number v-model="inboundForm.purchaseCost" :min="0" :precision="2" :step="1000" style="width:100%" placeholder="请输入采购价格" />
            </el-form-item>

            <el-form-item label="建议零售价" prop="suggestedRetailPrice">
              <el-input-number v-model="inboundForm.suggestedRetailPrice" :min="0" :precision="2" :step="1000" style="width:100%" placeholder="请输入建议零售价（可选）" />
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleInbound" :loading="inboundLoading">确认入库</el-button>
              <el-button @click="resetInboundForm">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>
      </el-tab-pane>

      <!-- 查询车辆库存 -->
      <el-tab-pane label="查询车辆库存" name="search">
        <el-card shadow="never">
          <el-form :model="searchForm" inline style="margin-bottom: 16px">
            <el-form-item label="车型">
              <el-select v-model="searchForm.modelId" placeholder="选择车型" filterable clearable style="width:220px" :loading="modelsLoading">
                <el-option v-for="m in models" :key="m.modelId" :label="m.displayName" :value="m.modelId" />
              </el-select>
            </el-form-item>

            <el-form-item label="颜色">
              <el-select v-model="searchForm.color" placeholder="选择颜色" clearable style="width:120px">
                <el-option label="白色" value="白色" />
                <el-option label="黑色" value="黑色" />
                <el-option label="银色" value="银色" />
                <el-option label="红色" value="红色" />
                <el-option label="蓝色" value="蓝色" />
                <el-option label="灰色" value="灰色" />
                <el-option label="棕色" value="棕色" />
                <el-option label="橙色" value="橙色" />
                <el-option label="绿色" value="绿色" />
                <el-option label="黄色" value="黄色" />
              </el-select>
            </el-form-item>

            <el-form-item label="状态">
              <el-select v-model="searchForm.status" placeholder="选择状态" clearable style="width:120px">
                <el-option label="在库" value="在库" />
                <el-option label="已锁定" value="已锁定" />
                <el-option label="在途" value="在途" />
                <el-option label="已售出" value="已售出" />
              </el-select>
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleSearch" :loading="searchLoading">
                <el-icon><Search /></el-icon>
                查询
              </el-button>
              <el-button @click="resetSearch">重置</el-button>
              <el-button @click="handleRefresh" :loading="searchLoading">
                <el-icon><Refresh /></el-icon>
                刷新库存
              </el-button>
            </el-form-item>
          </el-form>

          <el-table :data="vehicles" border stripe v-loading="searchLoading">
            <el-table-column prop="vehicleId" label="车辆ID" width="100" />
            <el-table-column prop="modelName" label="车型名称" min-width="150" />
            <el-table-column prop="brandName" label="品牌" width="120" />
            <el-table-column prop="vin" label="车架号" width="180" />
            <el-table-column prop="color" label="颜色" width="100" />
            <el-table-column prop="purchaseCost" label="采购价格" width="120">
              <template #default="{ row }">
                ¥{{ row.purchaseCost?.toLocaleString() }}
              </template>
            </el-table-column>
            <el-table-column prop="inStockDate" label="入库日期" width="120">
              <template #default="{ row }">
                {{ row.inStockDate ? new Date(row.inStockDate).toLocaleDateString() : '-' }}
              </template>
            </el-table-column>
            <el-table-column prop="currentStatus" label="状态" width="100">
              <template #default="{ row }">
                <el-tag :type="row.currentStatus === '在库' ? 'success' : row.currentStatus === '在途' ? 'warning' : 'info'">
                  {{ row.currentStatus }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="120" fixed="right">
              <template #default="{ row }">
                <el-button
                  v-if="row.currentStatus === '在途'"
                  type="primary"
                  size="small"
                  @click="handleConfirmArrival(row)"
                  :loading="row._confirming"
                >
                  确认入库
                </el-button>
              </template>
            </el-table-column>
          </el-table>

          <div v-if="vehicles.length === 0 && !searchLoading" class="empty-state">
            <el-empty description="暂无库存数据" />
          </div>
        </el-card>
      </el-tab-pane>

      <!-- 库存预警报表 -->
      <el-tab-pane label="库存预警报表" name="warnings">
        <el-card shadow="never">
          <el-button type="primary" @click="loadWarnings" :loading="warningsLoading" style="margin-bottom: 16px">
            <el-icon><Refresh /></el-icon>
            刷新预警
          </el-button>

          <el-table :data="warnings" border stripe v-loading="warningsLoading">
            <el-table-column prop="modelId" label="车型ID" width="100" />
            <el-table-column prop="modelName" label="车型名称" min-width="200" />
            <el-table-column prop="brandName" label="品牌" width="120" />
            <el-table-column prop="seriesName" label="系列" width="120" />
            <el-table-column label="库存状态" width="300">
              <template #default="{ row }">
                <div style="font-size: 12px; line-height: 1.5">
                  <div>在库: <el-tag size="small" type="success">{{ row.inStockCount }}</el-tag></div>
                  <div>已锁定: <el-tag size="small" type="warning">{{ row.lockedCount }}</el-tag></div>
                  <div>在途: <el-tag size="small" type="info">{{ row.inTransitCount }}</el-tag></div>
                </div>
              </template>
            </el-table-column>
            <el-table-column prop="safetyStockThreshold" label="安全库存" width="100" align="center">
              <template #default="{ row }">
                <el-tag type="info">{{ row.safetyStockThreshold }}</el-tag>
              </template>
            </el-table-column>
            <el-table-column label="预警级别" width="120">
              <template #default="{ row }">
                <el-tag type="danger" v-if="row.inStockCount === 0">严重缺货</el-tag>
                <el-tag type="warning" v-else>库存不足</el-tag>
              </template>
            </el-table-column>
          </el-table>

          <div v-if="warnings.length === 0 && !warningsLoading" class="empty-state">
            <el-empty description="暂无预警信息，库存充足" />
          </div>
        </el-card>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { Search, Refresh } from '@element-plus/icons-vue'
import { inventoryApi } from '../../api/inventory'

const activeTab = ref('inbound')
const inboundFormRef = ref()
const inboundLoading = ref(false)
const modelsLoading = ref(false)
const searchLoading = ref(false)
const warningsLoading = ref(false)
const vehicles = ref<any[]>([])
const warnings = ref<any[]>([])
const models = ref<any[]>([])

const inboundForm = reactive({
  modelId: null as number | null,
  vin: '',
  color: '',
  productionDate: '',
  purchaseCost: null as number | null,
  suggestedRetailPrice: null as number | null
})

const searchForm = reactive({
  modelId: null as number | null,
  color: '',
  status: ''
})

const inboundRules = {
  modelId: [{ required: true, message: '请选择车型', trigger: 'change' }],
  vin: [{ required: true, message: '请输入车架号', trigger: 'blur' }],
  color: [{ required: true, message: '请选择颜色', trigger: 'change' }],
  purchaseCost: [{ required: true, message: '请输入采购价格', trigger: 'blur' }]
}

const handleInbound = async () => {
  try {
    await inboundFormRef.value.validate()
    inboundLoading.value = true

    const payload: any = {
      modelId: inboundForm.modelId,
      vin: inboundForm.vin,
      color: inboundForm.color,
      purchaseCost: inboundForm.purchaseCost
    }
    if (inboundForm.productionDate) payload.productionDate = inboundForm.productionDate
    if (inboundForm.suggestedRetailPrice) payload.suggestedRetailPrice = inboundForm.suggestedRetailPrice

    const response = await inventoryApi.inboundVehicle(payload)
    if (response.success) {
      ElMessage.success('车辆入库成功！')
    } else {
      ElMessage.error(response.message || '入库失败')
    }
  } catch (error: any) {
    if (error.response?.data?.message) {
      ElMessage.error(error.response.data.message)
    } else if (error !== false) {
      ElMessage.error('入库失败，请稍后重试')
    }
  } finally {
    inboundLoading.value = false
  }
}

const handleSearch = async () => {
  try {
    searchLoading.value = true
    const params: any = {}
    if (searchForm.modelId) params.modelId = searchForm.modelId
    if (searchForm.color) params.color = searchForm.color
    if (searchForm.status) params.currentStatus = searchForm.status

    const response = await inventoryApi.searchVehicles(params)
    if (response.success) {
      vehicles.value = response.data || []
    } else {
      ElMessage.error(response.message || '查询失败')
    }
  } catch (error: any) {
    ElMessage.error('查询失败，请稍后重试')
  } finally {
    searchLoading.value = false
  }
}

const loadWarnings = async () => {
  try {
    warningsLoading.value = true
    const response = await inventoryApi.getInventoryWarnings()
    if (response.success) {
      warnings.value = response.data || []
      if (warnings.value.length > 0) {
        ElMessage.warning(`发现 ${warnings.value.length} 个库存预警`)
      } else {
        ElMessage.success('库存充足，无预警信息')
      }
    } else {
      ElMessage.error(response.message || '加载失败')
    }
  } catch (error: any) {
    ElMessage.error('加载失败，请稍后重试')
  } finally {
    warningsLoading.value = false
  }
}

const resetInboundForm = () => {
  inboundFormRef.value?.resetFields()
  inboundForm.productionDate = ''
  inboundForm.suggestedRetailPrice = null
}

const loadModels = async () => {
  modelsLoading.value = true
  try {
    const res = await inventoryApi.getModelsForDropdown()
    if (res.success) models.value = res.data || []
  } finally {
    modelsLoading.value = false
  }
}

const resetSearch = () => {
  searchForm.modelId = null
  searchForm.color = ''
  searchForm.status = ''
  vehicles.value = []
}

const handleRefresh = async () => {
  await handleSearch()
  ElMessage.success('库存已刷新')
}

const handleConfirmArrival = async (row: any) => {
  try {
    row._confirming = true
    const res = await inventoryApi.confirmArrival(row.vehicleId)
    if (res.success) {
      ElMessage.success('车辆已确认入库')
      await handleSearch()
    } else {
      ElMessage.error(res.message || '操作失败')
    }
  } catch (e: any) {
    ElMessage.error(e.response?.data?.message || '操作失败')
  } finally {
    row._confirming = false
  }
}

onMounted(() => {
  loadModels()
  handleSearch()
  loadWarnings()
})
</script>

<style scoped>
.inventory-container {
  height: 100%;
}

.empty-state {
  padding: 40px 0;
}
</style>
