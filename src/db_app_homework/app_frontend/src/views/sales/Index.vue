<template>
  <div class="sales-container">
    <el-tabs v-model="activeTab" type="border-card">
      <!-- 创建意向客户 -->
      <el-tab-pane label="创建意向客户" name="intention">
        <el-card shadow="never">
          <el-form :model="intentionForm" :rules="intentionRules" ref="intentionFormRef" label-width="120px">
            <el-divider content-position="left">客户基本信息</el-divider>

            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="客户电话" prop="phone">
                  <el-input
                    v-model="intentionForm.phone"
                    placeholder="请输入客户电话（自动识别老客户）"
                    @blur="handlePhoneBlur"
                    :suffix-icon="checkingPhone ? 'Loading' : undefined"
                  />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="客户姓名" prop="customerName">
                  <el-input v-model="intentionForm.customerName" placeholder="请输入客户姓名" :disabled="isExistingCustomer" />
                </el-form-item>
              </el-col>
            </el-row>

            <el-alert
              v-if="isExistingCustomer"
              title="已识别为老客户，基本信息已自动填入，可直接添加新意向"
              type="success"
              :closable="false"
              show-icon
              style="margin-bottom:16px"
            />

            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="性别" prop="gender">
                  <el-select v-model="intentionForm.gender" placeholder="请选择性别" clearable :disabled="isExistingCustomer">
                    <el-option label="男" value="男" />
                    <el-option label="女" value="女" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="身份证号" prop="idCard">
                  <el-input v-model="intentionForm.idCard" placeholder="请输入身份证号" :disabled="isExistingCustomer" />
                </el-form-item>
              </el-col>
            </el-row>

            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="家庭住址" prop="homeAddress">
                  <el-input v-model="intentionForm.homeAddress" placeholder="请输入家庭住址" :disabled="isExistingCustomer" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="客户来源" prop="customerSource">
                  <el-select v-model="intentionForm.customerSource" placeholder="请选择客户来源" clearable :disabled="isExistingCustomer">
                    <el-option label="网络推广" value="网络推广" />
                    <el-option label="朋友推荐" value="朋友推荐" />
                    <el-option label="展厅来访" value="展厅来访" />
                    <el-option label="电话咨询" value="电话咨询" />
                    <el-option label="其他" value="其他" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>

            <el-divider content-position="left">购车意向信息</el-divider>

            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="意向车型" prop="intentionModelId">
                  <el-select v-model="intentionForm.intentionModelId" placeholder="请选择意向车型" filterable clearable style="width:100%" :loading="modelsLoading">
                    <el-option v-for="m in models" :key="m.modelId" :label="m.displayName" :value="m.modelId" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="意向级别" prop="intentionLevel">
                  <el-select v-model="intentionForm.intentionLevel" placeholder="请选择意向级别" clearable>
                    <el-option label="A-高意向" value="A" />
                    <el-option label="B-中意向" value="B" />
                    <el-option label="C-低意向" value="C" />
                  </el-select>
                </el-form-item>
              </el-col>
            </el-row>

            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="预算金额" prop="budget">
                  <el-input-number
                    v-model="intentionForm.budget"
                    :min="0"
                    :precision="2"
                    placeholder="请输入预算金额"
                    style="width: 100%"
                  />
                </el-form-item>
              </el-col>
            </el-row>

            <el-form-item label="备注" prop="remark">
              <el-input
                v-model="intentionForm.remark"
                type="textarea"
                :rows="3"
                placeholder="请输入备注信息"
                maxlength="255"
                show-word-limit
              />
            </el-form-item>

            <el-form-item>
              <el-button type="primary" @click="handleCreateIntention" :loading="intentionLoading">
                创建意向客户
              </el-button>
              <el-button @click="resetIntentionForm">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>
      </el-tab-pane>

      <!-- 创建销售订单 -->
      <el-tab-pane label="创建销售订单" name="order">
        <el-card shadow="never">
          <el-form :model="orderForm" :rules="orderRules" ref="orderFormRef" label-width="120px">

            <el-divider content-position="left">客户信息</el-divider>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="客户电话" prop="searchPhone">
                  <el-input v-model="searchPhone" placeholder="输入电话查询客户">
                    <template #append>
                      <el-button @click="handleSearchCustomer" :loading="searchCustomerLoading">查询</el-button>
                    </template>
                  </el-input>
                </el-form-item>
              </el-col>
              <el-col :span="12" v-if="selectedCustomer">
                <el-descriptions :column="2" border size="small">
                  <el-descriptions-item label="客户ID">{{ selectedCustomer.customerId }}</el-descriptions-item>
                  <el-descriptions-item label="姓名">{{ selectedCustomer.customerName }}</el-descriptions-item>
                  <el-descriptions-item label="性别">{{ selectedCustomer.gender }}</el-descriptions-item>
                  <el-descriptions-item label="来源">{{ selectedCustomer.customerSource }}</el-descriptions-item>
                </el-descriptions>
              </el-col>
            </el-row>

            <el-divider content-position="left">车辆信息</el-divider>
            <el-row :gutter="20">
              <el-col :span="8">
                <el-form-item label="VIN关键字">
                  <el-input v-model="vehicleQuery.vinKeyword" placeholder="VIN关键字" clearable />
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label="颜色">
                  <el-select v-model="vehicleQuery.color" placeholder="颜色" clearable style="width:100%">
                    <el-option label="白色" value="白色" />
                    <el-option label="黑色" value="黑色" />
                    <el-option label="银色" value="银色" />
                    <el-option label="红色" value="红色" />
                    <el-option label="蓝色" value="蓝色" />
                    <el-option label="灰色" value="灰色" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="8">
                <el-form-item label=" ">
                  <el-button @click="handleSearchVehicles" :loading="searchVehicleLoading">查询在库车辆</el-button>
                </el-form-item>
              </el-col>
            </el-row>

            <el-table
              v-if="availableVehicles.length > 0"
              :data="availableVehicles"
              border
              size="small"
              highlight-current-row
              @current-change="handleSelectVehicle"
              style="margin-bottom: 16px"
            >
              <el-table-column prop="vehicleId" label="ID" width="70" />
              <el-table-column prop="brandName" label="品牌" width="100" />
              <el-table-column prop="modelName" label="车型" min-width="160" />
              <el-table-column prop="color" label="颜色" width="80" />
              <el-table-column prop="vin" label="VIN" width="160" />
              <el-table-column prop="suggestedRetailPrice" label="建议零售价" width="120">
                <template #default="{ row }">¥{{ row.suggestedRetailPrice?.toLocaleString() }}</template>
              </el-table-column>
              <el-table-column label="操作" width="80">
                <template #default="{ row }">
                  <el-button size="small" type="primary" @click="handleSelectVehicle(row)">选择</el-button>
                </template>
              </el-table-column>
            </el-table>

            <el-alert v-if="selectedVehicle" type="success" :closable="false" style="margin-bottom: 16px">
              已选车辆：{{ selectedVehicle.brandName }} {{ selectedVehicle.modelName }}（{{ selectedVehicle.color }}）
              VIN: {{ selectedVehicle.vin }}，建议零售价：¥{{ selectedVehicle.suggestedRetailPrice?.toLocaleString() }}
            </el-alert>

            <el-divider content-position="left">订单信息</el-divider>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="付款方式" prop="paymentMethod">
                  <el-select v-model="orderForm.paymentMethod" placeholder="请选择付款方式" style="width:100%">
                    <el-option label="全款" value="全款" />
                    <el-option label="贷款" value="贷款" />
                    <el-option label="融资租赁" value="融资租赁" />
                  </el-select>
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="预计交车时间">
                  <el-date-picker v-model="orderForm.deliveryTime" type="datetime" placeholder="请选择预计交车时间" style="width:100%" />
                </el-form-item>
              </el-col>
            </el-row>

            <el-divider content-position="left">费用明细</el-divider>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="车辆金额" prop="vehicleAmount">
                  <el-input-number v-model="orderForm.vehicleAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="定金金额">
                  <el-input-number v-model="orderForm.depositAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="保险金额">
                  <el-input-number v-model="orderForm.insuranceAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="配件金额">
                  <el-input-number v-model="orderForm.accessoryAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
            </el-row>
            <el-row :gutter="20">
              <el-col :span="12">
                <el-form-item label="上牌金额">
                  <el-input-number v-model="orderForm.licenseAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
              <el-col :span="12">
                <el-form-item label="优惠金额">
                  <el-input-number v-model="orderForm.discountAmount" :min="0" :precision="2" style="width:100%" />
                </el-form-item>
              </el-col>
            </el-row>

            <el-divider />
            <el-descriptions :column="1" border size="small" style="max-width: 300px; margin-bottom: 20px">
              <el-descriptions-item label="预计总金额">
                <span style="color: #f56c6c; font-weight: bold; font-size: 18px">
                  ¥{{ totalAmount.toLocaleString('zh-CN', { minimumFractionDigits: 2 }) }}
                </span>
              </el-descriptions-item>
            </el-descriptions>

            <el-form-item>
              <el-button type="primary" @click="handleCreateOrder" :loading="orderLoading">创建销售订单</el-button>
              <el-button @click="resetOrderForm">重置</el-button>
            </el-form-item>
          </el-form>
        </el-card>
      </el-tab-pane>

      <!-- 我的订单 -->
      <el-tab-pane label="我的订单" name="myOrders">
        <el-card shadow="never">
          <el-button type="primary" @click="loadMyOrders" :loading="ordersLoading" style="margin-bottom: 16px">
            <el-icon><Refresh /></el-icon>
            刷新订单
          </el-button>

          <el-table :data="myOrders" border stripe v-loading="ordersLoading">
            <el-table-column prop="orderId" label="订单ID" width="90" />
            <el-table-column prop="customerName" label="客户姓名" width="110" />
            <el-table-column prop="modelName" label="车型" min-width="160" />
            <el-table-column prop="vin" label="车架号" width="150" />
            <el-table-column prop="totalAmount" label="订单金额" width="120">
              <template #default="{ row }">
                ¥{{ row.totalAmount?.toLocaleString() }}
              </template>
            </el-table-column>
            <el-table-column prop="depositAmount" label="定金" width="100">
              <template #default="{ row }">
                ¥{{ row.depositAmount?.toLocaleString() }}
              </template>
            </el-table-column>
            <el-table-column prop="paymentMethod" label="付款方式" width="100" />
            <el-table-column prop="createTime" label="下单时间" width="160">
              <template #default="{ row }">
                {{ row.createTime ? new Date(row.createTime).toLocaleString() : '-' }}
              </template>
            </el-table-column>
            <el-table-column prop="orderStatus" label="状态" width="100">
              <template #default="{ row }">
                <el-tag
                  :type="row.orderStatus === '已完成' ? 'success' :
                         row.orderStatus === '已取消' ? 'danger' : 'warning'">
                  {{ row.orderStatus }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="160" fixed="right">
              <template #default="{ row }">
                <template v-if="row.orderStatus === '已付定金'">
                  <el-button
                    size="small" type="success"
                    @click="handleDeliver(row)"
                    :loading="row._delivering"
                  >交车</el-button>
                  <el-button
                    size="small" type="danger"
                    @click="handleCancel(row)"
                    :loading="row._cancelling"
                  >取消</el-button>
                </template>
                <span v-else style="color: #999; font-size: 12px">—</span>
              </template>
            </el-table-column>
          </el-table>

          <div v-if="myOrders.length === 0 && !ordersLoading" class="empty-state">
            <el-empty description="暂无订单数据" />
          </div>
        </el-card>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { salesApi } from '../../api/sales'
import { inventoryApi } from '../../api/inventory'

const activeTab = ref('intention')
const intentionFormRef = ref()
const orderFormRef = ref()
const intentionLoading = ref(false)
const orderLoading = ref(false)
const ordersLoading = ref(false)
const myOrders = ref<any[]>([])
const models = ref<any[]>([])
const modelsLoading = ref(false)
const isExistingCustomer = ref(false)
const checkingPhone = ref(false)

const userInfo = JSON.parse(localStorage.getItem('userInfo') || '{}')

const intentionForm = reactive({
  customerName: '',
  phone: '',
  gender: '',
  idCard: '',
  homeAddress: '',
  customerSource: '',
  intentionModelId: null as number | null,
  followUpAdvisorId: userInfo.employeeId,
  intentionLevel: '',
  budget: null as number | null,
  remark: ''
})

const orderForm = reactive({
  customerId: null as number | null,
  vehicleId: null as number | null,
  salesAdvisorId: userInfo.employeeId,
  vehicleAmount: null as number | null,
  depositAmount: null as number | null,
  insuranceAmount: null as number | null,
  accessoryAmount: null as number | null,
  licenseAmount: null as number | null,
  discountAmount: null as number | null,
  paymentMethod: '',
  deliveryTime: null as Date | null
})

// 计算总金额
const totalAmount = computed(() => {
  const vehicle = orderForm.vehicleAmount || 0
  const insurance = orderForm.insuranceAmount || 0
  const accessory = orderForm.accessoryAmount || 0
  const license = orderForm.licenseAmount || 0
  const discount = orderForm.discountAmount || 0
  return vehicle + insurance + accessory + license - discount
})

const searchPhone = ref('')
const searchCustomerLoading = ref(false)
const searchVehicleLoading = ref(false)
const selectedCustomer = ref<any>(null)
const selectedVehicle = ref<any>(null)
const availableVehicles = ref<any[]>([])
const vehicleQuery = reactive({ vinKeyword: '', color: '' })

const handleSearchCustomer = async () => {
  if (!searchPhone.value) { ElMessage.warning('请输入电话号码'); return }
  try {
    searchCustomerLoading.value = true
    const res = await salesApi.searchCustomerByPhone(searchPhone.value)
    if (res.success) {
      selectedCustomer.value = res.data
      orderForm.customerId = res.data.customerId
      ElMessage.success(`找到客户：${res.data.customerName}`)
    } else {
      ElMessage.error(res.message || '未找到客户')
      selectedCustomer.value = null
    }
  } catch { ElMessage.error('查询失败') }
  finally { searchCustomerLoading.value = false }
}

const handleSearchVehicles = async () => {
  try {
    searchVehicleLoading.value = true
    const res = await salesApi.getAvailableVehicles({
      vinKeyword: vehicleQuery.vinKeyword || undefined,
      color: vehicleQuery.color || undefined
    })
    if (res.success) {
      availableVehicles.value = res.data || []
      if (availableVehicles.value.length === 0) ElMessage.warning('没有符合条件的在库车辆')
    }
  } catch { ElMessage.error('查询失败') }
  finally { searchVehicleLoading.value = false }
}

const handleSelectVehicle = (row: any) => {
  if (!row) return
  selectedVehicle.value = row
  orderForm.vehicleId = row.vehicleId
  if (row.suggestedRetailPrice) orderForm.vehicleAmount = row.suggestedRetailPrice
}

const handlePhoneBlur = async () => {
  const phone = intentionForm.phone
  if (!/^1[3-9]\d{9}$/.test(phone)) return
  checkingPhone.value = true
  try {
    const res = await salesApi.searchCustomerByPhone(phone)
    if (res.success && res.data) {
      const c = res.data
      isExistingCustomer.value = true
      intentionForm.customerName = c.customerName || ''
      intentionForm.gender = c.gender || ''
      intentionForm.idCard = c.idCard || ''
      intentionForm.homeAddress = c.homeAddress || ''
      intentionForm.customerSource = c.customerSource || ''
      ElMessage.success(`已找到老客户：${c.customerName}，可直接添加新意向`)
    } else {
      isExistingCustomer.value = false
    }
  } catch {
    isExistingCustomer.value = false
  } finally {
    checkingPhone.value = false
  }
}

const intentionRules = computed(() => ({
  customerName: isExistingCustomer.value ? [] : [
    { required: true, message: '请输入客户姓名', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入客户电话', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号码', trigger: 'blur' }
  ],
  idCard: [
    { pattern: /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/, message: '请输入正确的身份证号', trigger: 'blur' }
  ],
  intentionModelId: [{ required: true, message: '请选择意向车型', trigger: 'change' }]
}))

const orderRules = {
  paymentMethod: [{ required: true, message: '请选择付款方式', trigger: 'change' }],
  vehicleAmount: [{ required: true, message: '请输入车辆金额', trigger: 'blur' }]
}

const handleCreateIntention = async () => {
  try {
    await intentionFormRef.value.validate()
    intentionLoading.value = true

    const response = await salesApi.createIntention(intentionForm)
    if (response.success) {
      ElMessage.success('意向客户创建成功！')
    } else {
      ElMessage.error(response.message || '创建失败')
    }
  } catch (error: any) {
    if (error.response?.data?.message) {
      ElMessage.error(error.response.data.message)
    } else if (error !== false) {
      ElMessage.error('创建失败，请稍后重试')
    }
  } finally {
    intentionLoading.value = false
  }
}

const handleCreateOrder = async () => {
  if (!orderForm.customerId) { ElMessage.error('请先查询并选择客户'); return }
  if (!orderForm.vehicleId) { ElMessage.error('请先查询并选择车辆'); return }
  try {
    await orderFormRef.value.validate()
    orderLoading.value = true
    const response = await salesApi.createOrder(orderForm)
    if (response.success) {
      ElMessage.success('销售订单创建成功！')
      loadMyOrders()
    } else {
      ElMessage.error(response.message || '创建失败')
    }
  } catch (error: any) {
    if (error.response?.data?.message) {
      ElMessage.error(error.response.data.message)
    } else if (error !== false) {
      ElMessage.error('创建失败，请稍后重试')
    }
  } finally {
    orderLoading.value = false
  }
}

const loadMyOrders = async () => {
  try {
    ordersLoading.value = true
    const response = await salesApi.getMyOrders(userInfo.employeeId)
    if (response.success) {
      myOrders.value = response.data || []
    }
  } catch (error) {
    ElMessage.error('加载订单失败')
  } finally {
    ordersLoading.value = false
  }
}

const handleDeliver = async (row: any) => {
  try {
    await ElMessageBox.confirm(`确认为客户【${row.customerName}】办理交车？`, '交车确认', {
      confirmButtonText: '确认交车',
      cancelButtonText: '取消',
      type: 'success'
    })
    row._delivering = true
    const res = await salesApi.deliverOrder(row.orderId, userInfo.employeeId)
    if (res.success) {
      ElMessage.success('交车成功！')
      loadMyOrders()
    } else {
      ElMessage.error(res.message || '操作失败')
    }
  } catch (e: any) {
    if (e !== 'cancel') ElMessage.error(e.response?.data?.message || '操作失败')
  } finally {
    row._delivering = false
  }
}

const handleCancel = async (row: any) => {
  try {
    await ElMessageBox.confirm(`确认取消客户【${row.customerName}】的订单？取消后车辆将重新入库。`, '取消确认', {
      confirmButtonText: '确认取消',
      cancelButtonText: '返回',
      type: 'warning'
    })
    row._cancelling = true
    const res = await salesApi.cancelOrder(row.orderId, userInfo.employeeId)
    if (res.success) {
      ElMessage.success('订单已取消，车辆已释放回库')
      loadMyOrders()
    } else {
      ElMessage.error(res.message || '操作失败')
    }
  } catch (e: any) {
    if (e !== 'cancel') ElMessage.error(e.response?.data?.message || '操作失败')
  } finally {
    row._cancelling = false
  }
}

const resetIntentionForm = () => {
  intentionFormRef.value?.resetFields()
  isExistingCustomer.value = false
}

const resetOrderForm = () => {
  orderFormRef.value?.resetFields()
  searchPhone.value = ''
  selectedCustomer.value = null
  selectedVehicle.value = null
  availableVehicles.value = []
  vehicleQuery.vinKeyword = ''
  vehicleQuery.color = ''
}

onMounted(async () => {
  modelsLoading.value = true
  try {
    const res = await inventoryApi.getModelsForDropdown()
    if (res.success) models.value = res.data || []
  } finally {
    modelsLoading.value = false
  }
  loadMyOrders()
})
</script>

<style scoped>
.sales-container {
  max-width: 1200px;
}

.empty-state {
  padding: 40px 0;
}
</style>
