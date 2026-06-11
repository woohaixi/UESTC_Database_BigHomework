# 汽车销售管理系统

## 项目说明

本项目是一个前后端分离的汽车销售管理系统，覆盖销售、库存和报表三个核心业务场景。

主要功能包括：

- 销售模块：销售顾问登录、创建意向客户、按手机号查询客户、查询在库车辆、创建销售订单、查看我的订单、交车、取消订单。
- 库存模块：车辆入库、库存查询、在途车辆确认到库、库存预警查看。
- 报表模块：销售业绩排行榜、畅销车型排行、月度销售统计。

项目结构：

```text
db_app_homework/
├─ app_backend/   # Spring Boot + MyBatis 后端
└─ app_frontend/  # Vue 3 + TypeScript + Element Plus 前端
```

## 技术栈

### 前端

- Vue 3
- TypeScript
- Vite
- Vue Router
- Element Plus
- Axios

### 后端

- Java 17
- Spring Boot 4.0.5
- MyBatis
- MySQL
- Maven Wrapper

## 需要安装的软件

这一节按前端和后端分开写，避免一次性装一堆其实用不到的软件。

### 前端需要安装的软件

前端目录是 `app_frontend`，实际运行依赖写在 `package.json` 中。要启动前端，你至少需要安装：

1. Node.js
2. npm

说明：

- `npm` 通常会跟随 Node.js 一起安装，不需要单独下载。
- 该项目要求的 Node.js 版本是：`^20.19.0` 或 `>=22.12.0`
- 建议直接安装 Node.js `22.12.0` 或更高的 LTS 版本，兼容性更省事。

安装完成后，可在终端检查：

```powershell
node -v
npm -v
```

如果能看到版本号，说明前端环境已经装好。

前端不需要额外安装：

- Vue CLI
- Vite 全局命令
- pnpm
- yarn

因为这个项目已经在本地 `package.json` 中声明了依赖，直接 `npm install` 即可。

### 后端需要安装的软件

后端目录是 `app_backend`。要启动后端，你至少需要安装：

1. JDK 17
2. MySQL 8.x

说明：

- 后端 `pom.xml` 指定了 `java.version` 为 `17`，所以 JDK 版本不要低于 17。
- 后端使用了 `mvnw.cmd` 和 `mvnw`，也就是 Maven Wrapper。
- 这意味着：正常启动项目时，不需要单独安装 Maven。

安装完成后，可在终端检查：

```powershell
java -version
mysql --version
```

如果 `java -version` 能正常输出，但 `mysql --version` 提示找不到命令，也不一定代表 MySQL 没装，有可能只是 MySQL 没加到环境变量。这种情况下，只要 MySQL 服务能正常启动、你也能用 Workbench/Navicat 连接数据库，项目仍然可以运行。

后端可选但常用的软件：

- IntelliJ IDEA：便于看后端代码和调试
- MySQL Workbench / Navicat：便于建库、导入 SQL、查看表数据

后端不需要额外安装：

- Maven
- Tomcat

因为 Spring Boot 自带内嵌服务器，使用 `mvnw.cmd spring-boot:run` 就能直接启动。

## 默认端口和连接关系

- 前端开发服务器：`5173`
- 后端服务端口：`8080`
- 前端接口前缀：`/api`

开发环境下，前端已经配置好了代理：

- 浏览器访问前端：`http://localhost:5173`
- 前端会把 `/api` 请求转发到：`http://localhost:8080`

所以开发阶段不需要额外处理跨域。

## 启动前必须准备的内容

在运行项目之前，不是只安装软件就够了，数据库内容也要准备好。

### 1. 先启动 MySQL 服务

请先确认本机 MySQL 服务已经启动。

如果你是 Windows，通常可以通过以下任一方式确认：

- 在“服务”里查看 MySQL 服务是否正在运行
- 在 Workbench / Navicat 中尝试连接本地数据库

### 2. 创建数据库

后端默认连接的数据库名是：

```text
big_homework_db
```

如果你还没有这个数据库，可以先创建：

```sql
CREATE DATABASE big_homework_db
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_general_ci;
```

### 3. 导入表结构、基础数据和存储过程

根据后端代码，数据库至少需要具备以下核心对象：

- 数据库：`big_homework_db`
- 主要表：`Employee`、`Customer`、`Intention`、`Vehicle`、`SaleOrder`、`Model`、`Series`、`Brand`
- 存储过程：`sp_create_sales_order`

特别注意：

- 创建销售订单依赖存储过程 `sp_create_sales_order`
- 如果该存储过程不存在，下单功能会失败
- 登录、库存、报表、车型下拉等页面也都依赖数据库中的基础数据

### 4. 本仓库没有附带 SQL 文件

当前仓库里没有 `.sql` 初始化脚本，所以你需要自己准备数据库脚本，或者导入老师/课程提供的数据库文件。

如果你手里已经有 SQL 文件，可以用类似方式导入：

```powershell
mysql -u root -p big_homework_db < 你的SQL文件.sql
```

如果你习惯图形界面工具，也可以直接用 Workbench 或 Navicat 导入。

### 5. 测试账号依赖数据库数据

前端登录页里写了测试提示：

- 用户名：`user1` / `user2` / `user3`
- 密码：`123456`

但这些账号是否真的能登录，取决于你的 `Employee` 表里是否已经存在对应数据。

如果数据库里没有这些测试账号，就需要你自己插入一批销售顾问数据，或者改成你数据库中已有的用户名和密码。

## 后端启动步骤

### 1. 进入后端目录

```powershell
cd app_backend
```

### 2. 如有需要，设置数据库环境变量

后端 `application.properties` 支持通过环境变量覆盖默认配置：

- `DB_URL`
- `DB_USERNAME`
- `DB_PASSWORD`
- `SERVER_PORT`

默认配置等价于：

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/big_homework_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai
spring.datasource.username=root
spring.datasource.password=Qwertyuiop12
server.port=8080
```

如果你的本地数据库用户名、密码、端口和默认值不一致，建议先设置环境变量再启动：

```powershell
$env:DB_URL="jdbc:mysql://localhost:3306/big_homework_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai"
$env:DB_USERNAME="root"
$env:DB_PASSWORD="你的数据库密码"
$env:SERVER_PORT="8080"
```

说明：

- 上面的环境变量只对当前 PowerShell 窗口生效
- 关闭当前窗口后，环境变量会失效
- 下次启动如果还需要覆盖配置，需要重新设置一次

### 3. 启动后端

```powershell
.\mvnw.cmd spring-boot:run
```

第一次启动时，Maven Wrapper 可能会自动下载依赖，所以需要联网。

如果启动成功，通常会看到类似以下结果：

- 应用启动完成
- 端口为 `8080`

后端服务地址：

```text
http://localhost:8080
```

接口基地址：

```text
http://localhost:8080/api
```

### 4. 后端常用命令

```powershell
.\mvnw.cmd spring-boot:run
.\mvnw.cmd test
.\mvnw.cmd clean package
```

### 5. 在 IntelliJ IDEA 中启动后端

如果你平时主要用 IDEA，也可以不走命令行，直接在 IDEA 里启动后端。

#### 第一步：打开项目

有两种常见打开方式：

- 直接打开整个项目根目录 `db_app_homework`
- 只打开后端目录 `app_backend`

如果你是第一次打开，IDEA 通常会自动识别这是一个 Maven 项目，并提示导入依赖。等它把依赖加载完再运行。

#### 第二步：确认 JDK 版本是 17

后端要求 `Java 17`，所以需要在 IDEA 里确认项目 SDK。

可检查的位置：

- `File -> Project Structure -> Project`
- `Project SDK` 选择 `JDK 17`
- `Project language level` 也尽量跟着 JDK 17

如果这里选成了更低版本，项目可能会直接编译失败。

#### 第三步：如果 Lombok 报错，处理注解支持

这个后端项目用了 Lombok，例如 `@Data`、`@RequiredArgsConstructor`。

如果你在 IDEA 里看到这类现象：

- getter / setter 报红
- 构造器报红
- 明明代码没问题却编译不过

优先检查这两项：

1. IDEA 是否启用了 Lombok 插件
2. 是否开启了注解处理

注解处理开关位置通常在：

- `File -> Settings -> Build, Execution, Deployment -> Compiler -> Annotation Processors`
- 勾选 `Enable annotation processing`

很多新版 IDEA 会自动处理，但如果你本地报错，先看这一项。

#### 第四步：找到后端入口类

后端启动入口类是：

- `app_backend/src/main/java/com/wuxi/app_backend/AppBackendApplication.java`

你可以直接打开这个类，然后在类名左侧或 `main` 方法左侧点击绿色运行按钮。

#### 第五步：如有需要，先配置环境变量

如果你本地数据库配置和默认值不一致，建议先在 IDEA 运行配置里设置环境变量。

打开方式：

- `Run -> Edit Configurations`

然后在运行配置中找到：

- `Environment variables`

填入类似下面的内容：

```text
DB_URL=jdbc:mysql://localhost:3306/big_homework_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai;DB_USERNAME=root;DB_PASSWORD=你的数据库密码;SERVER_PORT=8080
```

说明：

- Windows 下 IDEA 的环境变量通常可以用分号 `;` 分隔
- 如果你不配这几个环境变量，程序就会使用 `application.properties` 里的默认值

#### 第六步：运行后端

配置完成后，可以用以下任一方式启动：

1. 在 `AppBackendApplication` 上点击绿色三角运行
2. 在右上角选中运行配置后点击运行

启动成功后，控制台通常会看到类似信息：

- Spring Boot 启动完成
- Tomcat started on port(s): `8080`

此时后端地址就是：

```text
http://localhost:8080
```

#### 第七步：如果 IDEA 里启动失败，优先检查这些地方

- JDK 是否真的是 17
- MySQL 是否已经启动
- 数据库名 `big_homework_db` 是否存在
- 数据库账号密码是否正确
- 环境变量是否填错
- Lombok / annotation processing 是否正常
- Maven 依赖是否已经导入完成

## 前端启动步骤

### 1. 打开新的终端窗口

前端和后端需要同时运行，所以不要关闭后端终端。请再开一个新的 PowerShell 窗口。

### 2. 进入前端目录

```powershell
cd app_frontend
```

### 3. 安装依赖

```powershell
npm install
```

说明：

- 第一次运行必须先执行 `npm install`
- 如果 `node_modules` 已存在，但你怀疑依赖不完整，仍然可以重新执行一次 `npm install`

### 4. 启动前端开发服务器

```powershell
npm run dev
```

如果启动成功，通常会看到本地访问地址：

```text
http://localhost:5173
```

浏览器打开该地址即可进入系统。

### 5. 前端常用命令

```powershell
npm run dev
npm run build
npm run preview
```

## 推荐启动顺序

建议每次都按下面的顺序启动：

1. 启动 MySQL
2. 确认 `big_homework_db`、表、基础数据、存储过程已经准备好
3. 启动后端 `app_backend`
4. 启动前端 `app_frontend`
5. 浏览器访问 `http://localhost:5173`

这样最不容易遇到“页面能打开但接口报错”的情况。

## 首次运行后的验证方法

启动完成后，可以按下面顺序检查项目是否正常：

1. 打开浏览器访问 `http://localhost:5173`
2. 进入登录页
3. 使用数据库中已有的销售顾问账号登录
4. 登录后进入销售、库存、报表页面
5. 尝试查询库存或查看报表，确认前后端和数据库已经联通

## 常见问题

### 1. `npm` 不是内部或外部命令

说明 Node.js 没装好，或者安装后没有重新打开终端。

处理方式：

- 重新安装 Node.js
- 关闭当前 PowerShell，再打开一个新窗口
- 重新执行 `node -v` 和 `npm -v`

### 2. `java` 不是内部或外部命令

说明 JDK 17 没装好，或者环境变量没有配置正确。

处理方式：

- 重新安装 JDK 17
- 检查 `JAVA_HOME`
- 检查系统 `Path`

### 3. 前端页面能打开，但没有数据

通常优先检查以下几点：

- 后端是否已经启动
- MySQL 是否已经启动
- 数据库连接配置是否正确
- 表和基础数据是否已经导入
- 存储过程 `sp_create_sales_order` 是否存在

### 4. 登录失败

通常有以下几种原因：

- `Employee` 表中没有对应账号
- 用户名或密码和数据库数据不一致
- 数据库里销售顾问的角色数据不符合后端查询条件

### 5. 创建订单失败

优先检查：

- `sp_create_sales_order` 是否存在
- 车辆、客户、销售顾问数据是否完整
- 数据库表名和字段名是否与后端代码一致

### 6. 端口被占用

如果 `8080` 被占用，可以改后端端口：

```powershell
$env:SERVER_PORT="8081"
.\mvnw.cmd spring-boot:run
```

如果你把后端改成了 `8081`，还需要同步修改前端代理配置文件 `app_frontend/vite.config.ts` 中的 `target`。

## 补充说明

- 前端通过 Vite 代理访问后端接口，开发阶段默认代理到 `http://localhost:8080`
- 后端统一接口前缀为 `/api`
- 后端数据库配置默认写在 `app_backend/src/main/resources/application.properties`
- 如果只是想运行项目，重点准备好 `Node.js`、`JDK 17`、`MySQL 8.x` 即可
- 如果只是想启动后端，不需要单独安装 Maven
