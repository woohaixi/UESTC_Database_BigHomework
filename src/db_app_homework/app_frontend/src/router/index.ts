import { createRouter, createWebHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/login'
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/Login.vue')
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: () => import('../views/Dashboard.vue'),
    children: [
      {
        path: 'sales',
        name: 'Sales',
        component: () => import('../views/sales/Index.vue')
      },
      {
        path: 'inventory',
        name: 'Inventory',
        component: () => import('../views/inventory/Index.vue')
      },
      {
        path: 'reports',
        name: 'Reports',
        component: () => import('../views/reports/Index.vue')
      }
    ]
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 路由守卫
router.beforeEach((to, from, next) => {
  const userInfo = localStorage.getItem('userInfo')
  if (to.path !== '/login' && !userInfo) {
    next('/login')
  } else {
    next()
  }
})

export default router
