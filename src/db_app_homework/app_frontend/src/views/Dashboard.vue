<template>
  <div class="dashboard-container">
    <el-container>
      <el-aside width="250px" class="sidebar">
        <div class="logo">
          <h2>🚗 销售管理</h2>
        </div>

        <el-menu
          :default-active="activeMenu"
          class="sidebar-menu"
          @select="handleMenuSelect"
        >
          <el-menu-item index="/dashboard/sales">
            <el-icon><ShoppingCart /></el-icon>
            <span>销售前台</span>
          </el-menu-item>

          <el-menu-item index="/dashboard/inventory">
            <el-icon><Box /></el-icon>
            <span>库存管理</span>
          </el-menu-item>

          <el-menu-item index="/dashboard/reports">
            <el-icon><DataAnalysis /></el-icon>
            <span>报表中心</span>
          </el-menu-item>
        </el-menu>
      </el-aside>

      <el-container>
        <el-header class="header">
          <div class="header-left">
            <span class="welcome-text">欢迎，{{ userInfo?.employeeName || '用户' }}</span>
          </div>
          <div class="header-right">
            <el-button type="danger" plain @click="handleLogout">
              <el-icon><SwitchButton /></el-icon>
              退出登录
            </el-button>
          </div>
        </el-header>

        <el-main class="main-content">
          <router-view />
        </el-main>
      </el-container>
    </el-container>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessageBox } from 'element-plus'
import { ShoppingCart, Box, DataAnalysis, SwitchButton } from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()

const userInfo = ref<any>(null)

const activeMenu = computed(() => route.path)

onMounted(() => {
  const userInfoStr = localStorage.getItem('userInfo')
  if (userInfoStr) {
    userInfo.value = JSON.parse(userInfoStr)
  }
})

const handleMenuSelect = (index: string) => {
  router.push(index)
}

const handleLogout = async () => {
  try {
    await ElMessageBox.confirm('确定要退出登录吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })

    localStorage.removeItem('userInfo')
    router.push('/login')
  } catch {
    // 用户取消
  }
}
</script>

<style scoped>
.dashboard-container {
  height: 100vh;
  overflow: hidden;
}

.sidebar {
  background: #001529;
  height: 100vh;
  overflow-y: auto;
}

.logo {
  height: 64px;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(255, 255, 255, 0.05);
}

.logo h2 {
  color: white;
  margin: 0;
  font-size: 20px;
}

.sidebar-menu {
  border: none;
  background: #001529;
}

.sidebar-menu .el-menu-item {
  color: rgba(255, 255, 255, 0.65);
}

.sidebar-menu .el-menu-item:hover {
  color: white;
  background: rgba(255, 255, 255, 0.08);
}

.sidebar-menu .el-menu-item.is-active {
  color: white;
  background: #1890ff;
}

.header {
  background: white;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 24px;
  box-shadow: 0 1px 4px rgba(0, 21, 41, 0.08);
}

.header-left .welcome-text {
  font-size: 16px;
  color: #333;
  font-weight: 500;
}

.main-content {
  background: #f0f2f5;
  padding: 24px;
  overflow-y: auto;
  height: calc(100vh - 60px);
}
</style>
