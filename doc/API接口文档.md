# 工业软件系统 — 接口文档（按功能分类）

> 生成日期：2026-05-30  
> 项目：`com.scut.industrial_software`  
> 框架：Spring Boot + MyBatis-Plus + Redis + MySQL

---

## 目录

1. [用户认证与授权](#1-用户认证与授权)
2. [用户管理](#2-用户管理)
3. [组织管理](#3-组织管理)
4. [项目管理](#4-项目管理)
5. [任务管理](#5-任务管理)
6. [许可证管理](#6-许可证管理)
7. [文件管理](#7-文件管理)
8. [组件管理](#8-组件管理)
9. [服务器与监控](#9-服务器与监控)
10. [仿真属性管理](#10-仿真属性管理)
11. [视图查询](#11-视图查询)
12. [外部程序接口](#12-外部程序接口)
13. [公共基础设施](#13-公共基础设施)
14. [系统配置](#14-系统配置)
15. [过滤器与拦截器](#15-过滤器与拦截器)

---

## 1. 用户认证与授权

### 1.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `LoginController` | `controller/User/LoginController.java` | 用户登录 |
| `VerifyCodeController` | `controller/Common/VerifyCodeController.java` | 验证码生成 |

#### LoginController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/auth/jsonLogin` | `login(UserLoginDTO dto)` → `LoginResponseVO` | 用户登录认证，使用分布式锁防并发，生成JWT令牌存入Redis |

#### VerifyCodeController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/auth/verifyCode` | `getVerifyCode(String key)` → `String` | 生成图形验证码，存入Redis（key为传入参数，5分钟有效），返回Base64图片 |

### 1.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IAuthService` | `service/IAuthService.java` | 认证服务接口 |
| `AuthServiceImpl` | `service/impl/AuthServiceImpl.java` | 认证服务实现 |
| `IPermissionService` | `service/IPermissionService.java` | 权限服务接口 |
| `PermissionServiceImpl` | `service/impl/PermissionServiceImpl.java` | 权限服务实现 |
| `TokenBlacklistService` | `service/impl/TokenBlacklistService.java` | JWT令牌黑名单管理 |

#### IAuthService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `login(UserLoginDTO loginDTO)` | `LoginResponseVO` | 登录认证，使旧令牌失效，生成新JWT令牌 |
| `verifyCode(String key, String code)` | `boolean` | 校验验证码（不区分大小写），校验后删除 |

#### IPermissionService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `hasPermission(Integer userId, Integer requiredPermission)` | `boolean` | 检查用户是否具有指定最低权限级别 |
| `isCurrentUserAdmin()` | `boolean` | 检查当前用户是否具有管理员权限 |
| `isCurrentUserSystemAdmin()` | `boolean` | 同 `isCurrentUserAdmin`，系统管理员别名 |
| `hasOrganizationAdminPermission(Integer userId, Integer orgId)` | `boolean` | 检查用户是否为指定组织的组管理员 |
| `canManageOrganization(Integer orgId)` | `boolean` | 检查当前用户是否可管理指定组织（系统管理员或组管理员） |
| `changeUserPermissionSafely(Integer targetUserId, Integer newPermission)` | `ApiResult<Object>` | 使用分布式锁安全修改用户权限 |
| `invalidateUserTokenOnPermissionChange(Integer userId, String reason)` | `void` | 权限变更后将令牌加入黑名单并删除Redis条目 |
| `getUserPermission(Integer userId)` | `Integer` | 获取用户权限级别 |
| `validatePermissionChange(Integer operatorUserId, Integer targetUserId, Integer newPermission)` | `boolean` | 验证权限更改请求是否合法 |

#### TokenBlacklistService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `addToBlacklist(String token)` | `void` | 将令牌加入Redis黑名单（TTL=令牌过期时间） |
| `kickOutDevice(String token, String reason)` | `void` | 踢出设备，记录原因 |
| `isTokenBlacklisted(String token)` | `boolean` | 检查令牌是否在黑名单中 |
| `removeFromBlacklist(String token)` | `void` | 从Redis删除黑名单条目 |

### 1.3 Model/DTO 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `UserLoginDTO` | `model/dto/UserLoginDTO.java` | 登录请求体：username, password, verificationCode, key |
| `UserRegisterDTO` | `model/dto/UserRegisterDTO.java` | 注册请求体：username, password, permission, phone |
| `LoginInfoDTO` | `model/dto/LoginInfoDTO.java` | 登录信息：username, token |
| `LoginResponseVO` | `model/vo/LoginResponseVO.java` | 登录响应：userId, username, token, permission, taskPermission, phone |
| `UserPermissionDTO` | `model/dto/UserPermissionDTO.java` | 权限修改请求：userId, permission |
| `ChangePasswordDTO` | `model/dto/ChangePasswordDTO.java` | 密码修改请求：oldPassword, newPassword |

### 1.4 Constant 常量

| 类名 | 路径 | 关键常量 |
|------|------|----------|
| `JwtConstants` | `model/constant/JwtConstants.java` | `SECRET_KEY`(HS256), `EXPIRATION_TIME`(30min) |
| `PermissionConstants` | `model/constant/PermissionConstants.java` | `PERMISSION_USER`(0), `PERMISSION_ADMIN`(1) |
| `RedisConstants` | `model/constant/RedisConstants.java` | `USER_TOKEN_KEY_PREFIX`, `VERIFY_CODE_PREFIX`, `TOKEN_TTL`, 等 |

---

## 2. 用户管理

### 2.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `ModUsersController` | `controller/User/ModUsersController.java` | 用户注册/信息/密码修改 |
| `AdminUsersController` | `controller/Admin/AdminUsersController.java` | 管理员用户管理 |
| `PermissionController` | `controller/Admin/PermissionController.java` | 管理员权限/组织分配 |
| `UserOrganizationController` | `controller/User/UserOrganizationController.java` | 当前用户所属组织查询 |
| `ModUserAuthorizationsController` | `controller/User/ModUserAuthorizationsController.java` | 用户授权（空桩） |

#### ModUsersController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/modUsers` | `getAllUsers()` → `List<ModUsers>` | 获取所有用户（测试用） |
| `POST` | `/modUsers/register` | `registerUser(UserRegisterDTO)` → `ModUsers` | 注册新用户，校验用户名唯一性，BCrypt加密密码 |
| `GET` | `/modUsers/info` | `getCurrentUserInfo()` → `UserInfoVO` | 获取当前登录用户信息 |
| `POST` | `/modUsers/changePassword` | `changePassword(ChangePasswordDTO)` → `ApiResult` | 当前用户修改密码 |

#### AdminUsersController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/admin/users/{userId}/info` | `updateUserInfo(Integer userId, AdminUpdateUserInfoDTO)` | 管理员更新用户基本信息 |
| `POST` | `/admin/users/{userId}/resetPassword` | `resetUserPassword(Integer userId)` | 管理员重置用户密码为"123456" |
| `POST` | `/admin/users/page` | `pageUsersPost(UserPageQueryDTO)` → `PageVO<UserInfoVO>` | 分页查询用户列表 |
| `DELETE` | `/admin/users/{userId}` | `deleteUser(Integer userId)` | 管理员删除用户（令牌加入黑名单） |
| `POST` | `/admin/users/{userId}/changePermission` | `changePermission(Integer userId, Integer permission)` | 管理员修改用户权限级别 |

#### PermissionController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/user/page` | `getUserPage(UserPageQueryDTO)` → `PageVO<UserInfoVO>` | 分页用户列表 |
| `POST` | `/user/permission` | `changeUserPermission(UserPermissionDTO)` | 修改用户权限 |
| `POST` | `/user/organization` | `changeUserOrganization(UserOrganizationDTO)` | 修改用户所属组织 |

#### UserOrganizationController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/user/organization` | `getUserOrganization()` → `UserOrganizationVO` | 获取当前用户所属组织（无组织时返回-1标识） |

### 2.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IModUsersService` | `service/IModUsersService.java` | 用户服务接口 |
| `ModUsersServiceImpl` | `service/impl/ModUsersServiceImpl.java` | 用户服务实现（MyBatis-Plus基类） |
| `IModUserAuthorizationsService` | `service/IModUserAuthorizationsService.java` | 用户授权服务接口（空） |
| `ModUserAuthorizationsServiceImpl` | `service/impl/ModUserAuthorizationsServiceImpl.java` | 用户授权实现（空） |

#### IModUsersService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getAllUsers()` | `List<ModUsers>` | 获取所有用户 |
| `executeRegister(UserRegisterDTO)` | `ModUsers` | 执行注册，密码BCrypt加密 |
| `login(UserLoginDTO)` | `ModUsers` | 按用户名查用户并验证密码 |
| `pageUsers(UserPageQueryDTO)` | `PageVO<UserInfoVO>` | 分页查询用户，支持关键词模糊搜索 |
| `getCurrentUserInfo()` | `UserInfoVO` | 获取当前用户信息（含组织） |
| `changePassword(Integer userId, ChangePasswordDTO)` | `ApiResult<Object>` | 修改密码（需验证旧密码，乐观锁更新） |
| `updateUserInfoByAdmin(Integer userId, AdminUpdateUserInfoDTO)` | `ApiResult<Object>` | 管理员修改用户信息 |
| `resetPasswordByAdmin(Integer userId)` | `ApiResult<Object>` | 管理员重置密码 |
| `deleteUserByAdmin(Integer userId)` | `ApiResult<Object>` | 管理员删除用户（禁止自删） |
| `changePermissionByAdmin(Integer userId, Integer permission)` | `ApiResult<Object>` | 管理员修改权限 |
| `changeUserOrganization(UserOrganizationDTO)` | `ApiResult<Object>` | 修改用户组织归属 |
| `updateUserOrganizationRelation(Integer userId, Integer orgId, Integer taskPermission)` | `ApiResult<Object>` | 更新用户组织关系（迁移、权限同步、组管理员保护） |
| `getUserOrganizationRelation(Integer userId)` | `UserOrganization` | 获取用户组织关联 |
| `getCurrentUserOrganization()` | `UserOrganizationVO` | 获取当前用户组织详情 |

### 2.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `ModUsersMapper` | 用户表 Mapper |
| `ModUserAuthorizationsMapper` | 用户授权表 Mapper |
| `UserOrganizationMapper` | 用户-组织关联表 Mapper |

### 2.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `ModUsers` | Entity | 用户实体：userId, username, password, permission, taskPermission, phone, version |
| `ModUserAuthorizations` | Entity | 用户授权实体：authorizationId, userId, role, permittedTables, CRUD权限 |
| `UserOrganization` | Entity | 用户-组织关联：userId, orgId |
| `AdminUpdateUserInfoDTO` | DTO | 管理员更新用户信息：username, phone |
| `UserOrganizationDTO` | DTO | 用户-组织绑定：userId, orgId |
| `UserPageQueryDTO` | DTO | 用户分页查询：pageNum, pageSize, keyword |
| `UserDTO` | DTO | 用户简要信息：id, name |
| `UserInfoVO` | VO | 用户详情视图：userId, username, phone, permission, taskPermission, organization, orgId |
| `UserOrganizationVO` | VO | 用户组织视图：orgId, orgName, taskPermission |

---

## 3. 组织管理

### 3.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `OrganizationController` | `controller/Organization/OrganizationController.java` | 组织CRUD及成员管理 |

#### OrganizationController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/organizations` | `getOrganizationList(OrganizationPageQueryDTO)` → `PageVO<OrganizationVO>` | 分页查询组织列表 |
| `POST` | `/organizations` | `createOrganization(CreateOrganizationDTO)` → `ApiResult` | 创建新组织（创建者自动成为组管理员） |
| `POST` | `/organizations/{orgId}/members` | `addMembersToOrganization(Integer orgId, AddMembersDTO)` → `ApiResult` | 向组织添加成员 |
| `DELETE` | `/organizations/{orgId}/members/{memberId}` | `removeMemberFromOrganization(Integer orgId, Integer memberId)` → `ApiResult` | 从组织移除成员 |
| `PUT` | `/organizations/{orgId}/members/{memberId}/group-admin` | `updateMemberTaskPermission(Integer orgId, Integer memberId, UpdateGroupAdminDTO)` → `ApiResult` | 更新成员组管理员身份 |
| `GET` | `/organizations/{orgId}/members` | `getOrganizationMembers(Integer orgId, MemberPageQueryDTO)` → `PageVO<MemberVO>` | 分页查看组织成员 |
| `GET` | `/organizations/unassigned-members` | `getUnassignedMembers(MemberPageQueryDTO)` → `PageVO<MemberVO>` | 分页查看未分配组织的用户 |

### 3.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IOrganizationService` | `service/IOrganizationService.java` | 组织服务接口 |
| `OrganizationServiceImpl` | `service/impl/OrganizationServiceImpl.java` | 组织服务实现 |

#### IOrganizationService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `pageOrganizations(OrganizationPageQueryDTO)` | `PageVO<OrganizationVO>` | 分页查询组织 |
| `createOrganization(CreateOrganizationDTO)` | `ApiResult<Object>` | 创建组织 |
| `addMembersToOrganization(Integer orgId, AddMembersDTO)` | `ApiResult<Object>` | 批量添加成员 |
| `removeMemberFromOrganization(Integer orgId, Integer memberId)` | `ApiResult<Object>` | 移除成员（至少保留一个组管理员） |
| `updateMemberTaskPermission(Integer orgId, Integer memberId, UpdateGroupAdminDTO)` | `ApiResult<Object>` | 切换组管理员 |
| `getOrganizationMembers(Integer orgId, MemberPageQueryDTO)` | `PageVO<MemberVO>` | 查询组织成员 |
| `getUnassignedMembers(MemberPageQueryDTO)` | `PageVO<MemberVO>` | 查询未分配成员 |

### 3.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `OrganizationMapper` | 组织表 Mapper，含自定义分页查询：`selectOrganizationPage`, `selectOrganizationMembers`, `selectUnassignedMembers` |

### 3.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `Organization` | Entity | 组织实体：orgId, orgName, createUserId, createTime |
| `CreateOrganizationDTO` | DTO | 创建组织请求：orgName |
| `OrganizationPageQueryDTO` | DTO | 组织分页查询：pageNum, pageSize, keyword |
| `AddMembersDTO` | DTO | 添加成员请求：userIds(List) |
| `MemberPageQueryDTO` | DTO | 成员分页查询：pageNum, pageSize |
| `UpdateGroupAdminDTO` | DTO | 组管理员更新：taskPermission |
| `OrganizationVO` | VO | 组织视图：orgId, orgName, creator, createTime |
| `MemberVO` | VO | 成员视图：userId, userName, taskPermission |

---

## 4. 项目管理

### 4.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `ModProjectsController` | `controller/Project/ModProjectsController.java` | 项目CRUD |

#### ModProjectsController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/modProjects/shared/page` | `getSharedProjectsPage(PageRequestDTO)` → `ApiResult` | 分页查询共享项目 |
| `POST` | `/modProjects/private/page` | `getPrivateProjectsPage(PageRequestDTO)` → `ApiResult` | 分页查询私人项目 |
| `POST` | `/modProjects/accessible/page` | `getAccessibleProjectsPage(PageRequestDTO)` → `ApiResult` | 分页查询当前用户可访问的所有项目 |
| `POST` | `/modProjects/shared/create` | `createSharedProject(ProjectCreateDTO)` → `ApiResult` | 创建共享项目 |
| `POST` | `/modProjects/private/create` | `createPrivateProject(ProjectCreateDTO)` → `ApiResult` | 创建私人项目 |
| `POST` | `/modProjects/shared/{projectId}/encrypt` | `encryptProject(Integer projectId)` → `ApiResult` | 将共享项目转为私人项目 |
| `POST` | `/modProjects/private/{projectId}/decrypt` | `decryptProject(Integer projectId)` → `ApiResult` | 将私人项目转为共享项目 |
| `DELETE` | `/modProjects/delete/{projectId}` | `deleteProject(Integer projectId)` → `ApiResult` | 删除项目（需先删除所有任务，有文件则拒绝） |

### 4.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IModProjectsService` | `service/IModProjectsService.java` | 项目服务接口 |
| `ModProjectsServiceImpl` | `service/impl/ModProjectsServiceImpl.java` | 项目服务实现 |

#### IModProjectsService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getSharedProjectsPage(PageRequestDTO)` | `ApiResult<?>` | 按组织查询共享项目 |
| `getPrivateProjectsPage(PageRequestDTO, Integer userId)` | `ApiResult<?>` | 按用户查询私人项目 |
| `getAccessibleProjectsPage(PageRequestDTO)` | `ApiResult<?>` | 查询可访问项目（共享+个人） |
| `createSharedProject(ProjectCreateDTO)` | `ApiResult<?>` | 创建共享项目（需组织归属） |
| `createPrivateProject(ProjectCreateDTO)` | `ApiResult<?>` | 创建私人项目 |
| `encryptProject(Integer projectId)` | `ApiResult<?>` | 项目加密（共享→私人） |
| `decryptProject(Integer projectId)` | `ApiResult<?>` | 项目解密（私人→共享） |
| `deleteProject(Integer projectId)` | `ApiResult<?>` | 删除项目（级联删除任务） |

### 4.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `ModProjectsMapper` | 项目表 Mapper，自定义查询：`selectSharedProjectsByPage`, `selectPrivateProjectsByPage`, `selectAccessibleProjectsByPage` |

### 4.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `ModProjects` | Entity | 项目实体：projectId, projectName, creator, simulationType, creationTime, organizationId, projectStatus |
| `ProjectCreateDTO` | DTO | 项目创建请求：projectName, simulationType, creator, organization |
| `PageRequestDTO` | DTO | 通用分页请求：pageNum, pageSize, keyword |

---

## 5. 任务管理

### 5.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `ModTasksController` | `controller/Project/ModTasksController.java` | 任务CRUD及生命周期管理 |

#### ModTasksController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/modTasks/{accessType}/{projectId}/page` | `getTasksPage(String accessType, Integer projectId, PageRequestDTO)` → `ApiResult` | 分页查询任务（shared/private） |
| `POST` | `/modTasks/{accessType}/{projectId}/create` | `createTask(String accessType, Integer projectId, TaskCreateDTO)` → `ApiResult` | 创建任务（自动初始化任务目录） |
| `DELETE` | `/modTasks/delete/{taskId}` | `deleteTask(String taskId)` → `ApiResult` | 删除任务 |
| `PUT` | `/modTasks/start/remote/{taskId}` | `startRemoteTask(String taskId, RemoteTaskStartDTO)` → `ApiResult` | 远程启动任务（指定优先级，触发调度） |
| `PUT` | `/modTasks/client/status/{taskId}` | `updateClientTaskStatus(String taskId, ClientTaskStatusUpdateDTO)` → `ApiResult` | 客户端上报任务状态 |
| `GET` | `/modTasks/status/{taskId}` | `getTaskStatus(String taskId)` → `ApiResult` | 查询任务状态（轮询用） |
| `PUT` | `/modTasks/stop/{taskId}` | `stopTask(String taskId)` → `ApiResult` | 停止运行中的任务 |

### 5.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IModTasksService` | `service/IModTasksService.java` | 任务服务接口 |
| `ModTasksServiceImpl` | `service/impl/ModTasksServiceImpl.java` | 任务服务实现 |

#### IModTasksService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getSharedTasksPage(Integer projectId, PageRequestDTO)` | `ApiResult<?>` | 分页查询共享项目任务（状态转中文） |
| `getPrivateTasksPage(Integer projectId, PageRequestDTO)` | `ApiResult<?>` | 分页查询私人项目任务 |
| `createSharedTask(Integer projectId, TaskCreateDTO)` | `ApiResult<?>` | 创建共享任务（验证阶段/类型组合，初始化目录） |
| `createPrivateTask(Integer projectId, TaskCreateDTO)` | `ApiResult<?>` | 创建私人任务 |
| `deleteTask(String taskId)` | `ApiResult<?>` | 删除任务 |
| `startRemoteTask(String taskId, RemoteTaskStartDTO)` | `ApiResult<?>` | 标记远程待调度并触发调度 |
| `updateClientTaskStatus(String taskId, ClientTaskStatusUpdateDTO)` | `ApiResult<?>` | 客户端状态上报（条件状态转换） |
| `getTaskStatus(String taskId)` | `ApiResult<?>` | 获取任务状态（委托MonitorService） |
| `stopTask(String taskId)` | `ApiResult<?>` | 停止任务（委托MonitorService） |

### 5.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `ModTasksMapper` | 任务表 Mapper，大量自定义SQL：`selectSharedTasksByPage`, `selectPrivateTasksByPage`, `countRunningByType`, `selectPendingTasksForSchedule`, `markTaskRemotePending`, `markTaskRunning/Completed/Failed/Stopped`, `countTasksByStatus`, `failRunningTasksOnStartup`, 等 |

### 5.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `ModTasks` | Entity | 任务实体：taskId, taskName, creatorId, creator, creationTime, projectId, simulationStage, type, status, serverId, serverName, priority, cpuCoreNeed, memoryNeed, progress, startTime, endTime, errorMsg, computeResource |
| `TaskCreateDTO` | DTO | 任务创建请求：taskName, simulationStage, type, creator, computeResource |
| `RemoteTaskStartDTO` | DTO | 远程启动请求：priority |
| `ClientTaskStatusUpdateDTO` | DTO | 客户端状态上报：status, progress, errorMsg |
| `ModTasksVO` | VO | 任务视图：taskId, task_name, creator, simulationStage, type, computerResource, priority, creation_time, status |

---

## 6. 许可证管理

### 6.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `LicenseCreatorController` | `controller/License/LicenseCreatorController.java` | 许可证生成/申请/审批 |

#### LicenseCreatorController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/license/create` | `createLicense()` → `ApiResult` | 创建求解器许可证（当前硬编码Structure类型） |
| `GET` | `/license/categories` | `getModuleCategories()` → `Map<String, String>` | 获取模块类别列表 |
| `GET` | `/license/modules` | `getModulesByCategory(String categoryId)` → `Map<String, String>` | 按类别获取模块列表 |
| `POST` | `/license/requests` | `approveLicense(LicenseApplyDTO)` → `ApiResult` | 用户提交许可证申请 |
| `GET` | `/license/requests` | `getApplyRequests(String moduleKeyword, String status, Integer page, Integer size)` → `ApiResult` | 管理员查询所有待审批申请 |
| `POST` | `/license/requests/{requestId}/approve` | `approveApplyRequest(String requestId)` → `ApiResult` | 管理员批准申请 |
| `POST` | `/license/requests/{requestId}/reject` | `rejectApplyRequest(String requestId)` → `ApiResult` | 管理员拒绝申请 |
| `POST` | `/license/requests/{requestId}/upload` | `uploadLicenseFile(String requestId, MultipartFile file)` → `ApiResult` | 上传许可证文件 |
| `GET` | `/license/requests/{requestId}/download` | `downloadLicenseFile(String requestId)` → `ResponseEntity<byte[]>` | 下载许可证文件 |
| `GET` | `/license/requests/user/{userId}` | `getApplyRequestsByUserId(Integer userId, Integer page, Integer size)` → `ApiResult` | 按用户ID查询申请记录 |

### 6.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `ILicenseService` | `service/ILicenseService.java` | 许可证服务接口 |
| `LicenseServiceImpl` | `service/impl/LicenseServiceImpl.java` | 许可证服务实现 |
| `ILicenseStrategy` | `service/ILicenseStrategy.java` | 许可证生成策略接口 |
| `LicenseFactory` | `service/impl/LicenseFactory.java` | 策略工厂（根据工具类型选择策略） |
| `StructureLicenseStrategy` | `service/impl/LicenseStrategy/StructureLicenseStrategy.java` | Structure求解器许可证策略 |
| `ImpactSolverLicenseStrategy` | `service/impl/LicenseStrategy/ImpactSolverLicenseStrategy.java` | Impact求解器许可证策略 |
| `ImpactTreatmentLicenseStrategy` | `service/impl/LicenseStrategy/ImpactTreatmentLicenseStrategy.java` | Impact后处理许可证策略 |
| `MultipleTreatmentLicenseStrategy` | `service/impl/LicenseStrategy/MultipleTreatmentLicenseStrategy.java` | Multiple后处理许可证策略 |
| `IPlatformLicenseService` | `service/IPlatformLicenseService.java` | 平台许可证服务接口 |
| `PlatformLicenseCreateServiceImpl` | `service/impl/PlatformLicenseCreateServiceImpl.java` | 平台证书生成实现（LicenseManager） |
| `LicenseApplyStatusAsyncService` | `service/impl/LicenseApplyStatusAsyncService.java` | 异步许可证过期标记服务 |

#### ILicenseService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `createLicense(String toolType)` | `ApiResult<?>` | 生成许可证（分布式锁保证幂等，检查已有有效许可证） |
| `approveLicense(LicenseApplyDTO)` | `ApiResult<?>` | 提交许可证申请（状态PENDING，雪花ID） |
| `getApplyRequests(String moduleKeyword, String status, long page, long size)` | `ApiResult<?>` | 分页查询申请列表 |
| `approveApplyRequest(String requestId)` | `ApiResult<?>` | 批准申请（PENDING→VALID/OVERDUE） |
| `rejectApplyRequest(String requestId)` | `ApiResult<?>` | 拒绝申请（PENDING→REJECTED） |
| `uploadLicenseFile(String requestId, MultipartFile file)` | `ApiResult<?>` | 上传许可证文件（生成证书编号） |
| `downloadLicenseFile(String requestId)` | `ResponseEntity<byte[]>` | 下载许可证文件 |
| `getApplyRequestsByUserId(Integer userId, long page, long size)` | `ApiResult<?>` | 按用户ID查询申请记录 |

#### ILicenseStrategy — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getLicenseCreateType()` | `String` | 返回策略对应工具类型标识 |
| `generateLicense()` | `LicenseResult` | 执行外部exe生成许可证 |

#### IPlatformLicenseService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `create()` | `void` | 生成平台许可证证书（当前为存根） |
| `generateLicense(PlatformLicenseCreatorParam param, File licenseFile)` | `boolean` | 使用LicenseManager私钥存储生成许可证证书 |

### 6.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `LicenseApplyMapper` | 许可证申请表 Mapper：`selectByModuleAndStatus`, `markExpiredValidAsOverdue`, `selectNextValidToAfter`, `updateLicenseFileInfo`, `selectByUserId` |
| `LicenseResultMapper` | 许可证结果表 Mapper：`selectActiveByUserIdAndToolType`, `deactivateByUserIdAndToolType` |

### 6.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `LicenseApply` | Entity | 许可证申请实体：requestId, macAddress, status, licensePath, moduleId, categoryId, licenseNo, validFrom, validTo, usageCount, 等 |
| `LicenseResultInfo` | Entity | 许可证结果实体：licenseId, toolType, licensePath, licenseName, userId, createTime, expireTime, status |
| `LicenseResult` | Entity | 许可证生成结果：licensePath, licenseName, createTime, expireTime, rawSecretKey, licenseData |
| `CustomKeyStoreParam` | Entity | 自定义密钥库参数（继承AbstractKeyStoreParam） |
| `PlatformLicenseCreatorParam` | Entity | 平台证书参数：subject, issuedTime, expiryTime, userType, userCount, description, properties |
| `LicenseApplyDTO` | DTO | 许可证申请请求：customerName, macAddress, categoryId, moduleId, validFrom, validTo, usageCount |
| `ApplyLicenseVO` | VO | 申请记录视图：requestId, userId, userName, 状态/时间信息 |
| `LicenseResultVO` | VO | 许可证结果视图：licenseId, licenseData |

---

## 7. 文件管理

### 7.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `FileController` | `controller/File/FileController.java` | 仿真/子程序文件上传下载 |
| `FileMetaController` | `controller/File/FileMetaController.java` | 文件元数据管理（含分块上传） |
| `UpLoadController` | `controller/File/UpLoadController.java` | 阿里云OSS上传 |

#### FileController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/file/upload/subprogram` | `uploadSubprogramFile(MultipartFile file)` → `ApiResult<String>` | 上传子程序文件 |
| `POST` | `/file/upload/simulation` | `uploadSimulationFile(MultipartFile file)` → `ApiResult<String>` | 上传仿真输入文件 |
| `GET` | `/file/download/subprogram/{fileName}` | `downloadSubprogramFile(String fileName)` → `ResponseEntity<byte[]>` | 下载子程序文件（404如果不存在） |
| `GET` | `/file/download/simulation/{fileName}` | `downloadSimulationFile(String fileName)` → `ResponseEntity<byte[]>` | 下载仿真输入文件（404如果不存在） |

#### FileMetaController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/dataManagement/upload` | `uploadFile(String dbType, String fileName, Integer projectId, MultipartFile file, MultipartFile previewImage)` → `FileMetaVO` | 上传文件及预览图片 |
| `POST` | `/dataManagement/upload/stream` | `uploadFileStream(String dbType, String fileName, Integer projectId, MultipartHttpServletRequest)` → `FileMetaVO` | 流式上传文件 |
| `GET` | `/dataManagement/download` | `downloadFile(String dbType, String field, Integer projectId)` → `byte[]` | 下载文件 |
| `GET` | `/dataManagement/files` | `getMyFiles(String dbType, Integer projectId, Integer pageNum, Integer pageSize, String keyword)` → `PageVO<FileMetaVO>` | 分页查询当前用户文件 |
| `GET` | `/dataManagement/preview` | `previewFile(String dbType, String fileId, Integer projectId)` → `byte[]` | 预览文件缩略图 |
| `DELETE` | `/dataManagement/delete` | `deleteFile(String dbType, String fileId, Integer projectId)` → `boolean` | 删除文件（含磁盘文件） |
| `PUT` | `/dataManagement/files/{fileId}` | `updateFileMeta(String fileId, Integer projectId, FileMetaUpdateDTO)` → `FileMetaVO` | 更新文件元数据（名称、描述） |
| `GET` | `/dataManagement/check` | `checkFile(String md5, Long totalChunks)` → `ApiResult` | 检查大文件是否已存在（秒传/断点续传） |
| `POST` | `/dataManagement/chunk` | `uploadChunk(String md5, Integer chunkIndex, MultipartFile file)` → `ApiResult` | 上传分块（大文件分块上传） |
| `POST` | `/dataManagement/merge` | `mergeChunk(String md5, String fileName, Long totalChunks)` → `ApiResult` | 合并分块（大文件合并） |

#### UpLoadController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/upload` | `upload(MultipartFile zip)` → `String` | 上传ZIP到阿里云OSS并返回URL |

### 7.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IFileMetaService` | `service/IFileMetaService.java` | 文件元数据服务接口 |
| `FileMetaServiceImpl` | `service/impl/FileMetaServiceImpl.java` | 文件元数据服务实现（8KB缓冲区流式I/O） |
| `ISimulationFileService` | `service/ISimulationFileService.java` | 仿真文件服务接口 |
| `SimulationFileServiceImpl` | `service/impl/SimulationFileServiceImpl.java` | 仿真文件服务实现 |
| `ISubprogramFileService` | `service/ISubprogramFileService.java` | 子程序文件服务接口 |
| `SubprogramFileServiceImpl` | `service/impl/SubprogramFileServiceImpl.java` | 子程序文件服务实现 |

#### IFileMetaService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `uploadFile(String dbType, String fileName, Integer projectId, MultipartFile file, MultipartFile previewImage)` | `FileMetaVO` | 上传文件及预览图（校验项目权限） |
| `uploadFileStream(String dbType, String fileName, Integer projectId, MultipartFile file)` | `FileMetaVO` | 流式上传 |
| `downloadFile(String field, Integer projectId)` | `byte[]` | 下载文件字节 |
| `getFileInfo(String field, Integer projectId)` | `FileMetaVO` | 获取文件元信息 |
| `getPreviewContentType(String field, Integer projectId)` | `String` | 获取预览图MIME类型 |
| `downloadPreview(String field, Integer projectId)` | `byte[]` | 下载预览图字节 |
| `getMyFiles(FileQueryDTO)` | `PageVO<FileMetaVO>` | 分页查询文件 |
| `deleteFile(String id, Integer projectId)` | `boolean` | 删除文件及磁盘文件 |
| `updateFileMeta(String id, Integer projectId, FileMetaUpdateDTO)` | `FileMetaVO` | 更新文件名与描述 |
| `checkFiles(String md5, Long totalChunks)` | `ApiResult<Object>` | 断点续传检查（Redis位图） |
| `uploadChunk(String md5, Integer chunkIndex, MultipartFile file)` | `ApiResult<Object>` | 上传分块（骨架） |
| `mergeChunk(String md5, String fileName, Long totalChunks)` | `ApiResult<Object>` | 合并分块（骨架） |

#### ISimulationFileService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `uploadFile(MultipartFile file)` | `ApiResult<String>` | 上传仿真文件到 `uploadPath/simulations/{uuid}.ext` |
| `downloadFile(String fileName)` | `String` | 按名返回文件路径 |

#### ISubprogramFileService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `uploadFile(MultipartFile file)` | `ApiResult<String>` | 上传子程序文件到 `uploadPath/subprograms/{uuid}.ext` |
| `downloadFile(String fileName)` | `String` | 按名返回文件路径 |

### 7.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `FileMetaMapper` | 文件元数据表 Mapper：`selectPageByCreatorId`, `selectPageByCreatorIdAndDbType`, `selectPageByProjectIdAndDbType`, `selectPageByKeyword` |
| `SimulationFileMapper` | 仿真文件表 Mapper |
| `SubprogramFileMapper` | 子程序文件表 Mapper |

### 7.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `FileMeta` | Entity | 文件元数据实体：fileUuid, fileName, filePath, fileSize, fileType, description, creatorId, creatorName, dbType, projectId, previewImageId, previewImagePath, 等 |
| `SimulationFile` | Entity | 仿真文件实体：inpName, filePath, uploadTime |
| `SubprogramFile` | Entity | 子程序文件实体：fileName, filePath, uploadTime |
| `FileMetaUpdateDTO` | DTO | 文件更新请求：fileName, description |
| `FileQueryDTO` | DTO | 文件查询请求：dbType, projectId, pageNum, pageSize, keyword |
| `FileMetaVO` | VO | 文件元数据视图：id, fileName, fileSize, description, projectId, updateTime, hasPreview, previewImageId |

---

## 8. 组件管理

### 8.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `ComponentController` | `controller/Component/ComponentController.java` | 组件/模块下载 |

#### ComponentController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/components/install/{componentId}/download-token` | `createInstallModuleToken(Integer componentId)` → `ApiResult` | 创建单组件下载令牌 |
| `GET` | `/components/install/{componentId}/download` | `installModuleByToken(Integer componentId, String token, String rangeHeader)` → `ResponseEntity<Resource>` | 令牌下载组件（支持Range断点续传） |
| `POST` | `/components/install/batch/stream-token` | `createBatchInstallModulesToken(ComponentBatchDownloadRequestDTO)` → `ApiResult` | 创建批量下载令牌 |
| `GET` | `/components/install/batch/stream` | `installModulesByToken(String token)` → `ResponseEntity<StreamingResponseBody>` | 令牌批量流式下载（ZIP流，一次性令牌） |
| `GET` | `/components` | `getModuleList()` → `ApiResult` | 获取可用模块/组件列表 |

### 8.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IComponentService` | `service/IComponentService.java` | 组件服务接口 |
| `ComponentServiceImpl` | `service/impl/ComponentServiceImpl.java` | 组件服务实现 |

#### IComponentService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `createSingleDownloadToken(Integer componentId)` | `ApiResult<?>` | 为单组件创建Redis临时下载令牌 |
| `downloadModuleByToken(Integer componentId, String token, String rangeHeader)` | `ResponseEntity<Resource>` | 令牌下载单组件（支持Range头） |
| `createBatchStreamToken(ComponentBatchDownloadRequestDTO)` | `ApiResult<?>` | 为批量下载创建Redis临时令牌 |
| `downloadModulesByToken(String token)` | `ResponseEntity<StreamingResponseBody>` | 批量流式下载（ZIP格式） |
| `getModuleList()` | `ApiResult<?>` | 获取所有可用组件列表 |

### 8.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `ComponentsMapper` | 组件表 Mapper |

### 8.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `Components` | Entity | 组件实体：name, version, size, description, dynamicsDirection, moduleType, resourceType |
| `ComponentBatchDownloadRequestDTO` | DTO | 批量下载请求：componentIds(List) |

---

## 9. 服务器与监控

### 9.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `MonitorServerController` | `controller/Monitor/MonitorServerController.java` | 服务器资源管理 |
| `MonitorTaskController` | `controller/Monitor/MonitorTaskController.java` | 监控任务管理 |
| `MonitorProgramController` | `controller/Monitor/MonitorProgramController.java` | 程序监控（方法已注释） |
| `ServerManagementController` | `controller/Server/ServerManagementController.java` | 服务器管理（整个类已注释，被MonitorServerController替代） |

#### MonitorServerController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/monitoring/servers` | `getServerPage(MonitorServersPageRequestDTO)` → `ApiResult` | 分页查询服务器列表（可按关键词/状态/类型筛选） |
| `GET` | `/monitoring/servers/{serverId}/specifications` | `getAvailableSpecifications(String serverId)` → `ApiResult` | 获取服务器可调整的目标规格 |
| `PUT` | `/monitoring/servers/{serverId}/resources` | `adjustServerResources(String serverId, String specification)` → `ApiResult` | 调整服务器资源（CPU/内存变配，要求实例停止） |
| `POST` | `/monitoring/servers/synchronize` | `synchronizeDatabase()` → `ApiResult` | 从阿里云ECS同步服务器数据到本地数据库 |
| `POST` | `/monitoring/servers/allocate` | `allocateResources(Integer[] serverIds)` → `ApiResult` | 分配服务器资源（当前返回空成功） |

#### MonitorTaskController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `GET` | `/monitoring/tasks` | `getTasksPage(MonitorTasksPageRequestDTO)` → `ApiResult` | 分页查询任务列表（可按关键词/状态/服务器筛选） |
| `PUT` | `/monitoring/tasks/{taskId}/priority` | `updateTaskPriority(String taskId, Integer priority)` → `ApiResult` | 更新待处理任务的优先级（1/2/3） |
| `GET` | `/monitoring/tasks/summary` | `getTaskSummary()` → `ApiResult` | 获取本地任务状态统计摘要 |

### 9.2 Service 层

| 接口/实现 | 路径 | 说明 |
|-----------|------|------|
| `IMonitorServerService` | `service/IMonitorServerService.java` | 监控服务器服务接口 |
| `MonitorServerServiceImpl` | `service/impl/MonitorServerServiceImpl.java` | 监控服务器服务实现 |
| `IMonitorService` | `service/IMonitorService.java` | 核心监控/调度服务接口 |
| `MonitorServiceImpl` | `service/impl/MonitorServiceImpl.java` | 核心监控/调度服务实现 |
| `IMonitorTaskService` | `service/IMonitorTaskService.java` | 监控任务服务接口 |
| `MonitorTaskServiceImpl` | `service/impl/MonitorTaskServiceImpl.java` | 监控任务服务实现 |

#### IMonitorServerService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getServerPage(MonitorServersPageRequestDTO)` | `ApiResult<?>` | 分页查询服务器 |
| `synchronizeDatabase()` | `ApiResult<?>` | 从阿里云ECS同步实例数据（IP回退：公网IP→EIP→VPC私网IP→经典网络内网IP） |
| `getAvailableSpecifications(String serverId)` | `ApiResult<?>` | 获取ECS实例可调整规格列表 |
| `adjustServerResources(String serverId, String specification)` | `ApiResult<?>` | 调整ECS实例规格（仅已停止状态可变更） |

#### IMonitorService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `dispatchPendingTasks()` | `boolean` | 扫描待处理任务并按资源可用性调度运行 |
| `recoverRunningTasksOnStartup()` | `void` | 启动时将遗留"running"任务标记为"failed" |
| `scheduledMonitor()` | `void` | `@Scheduled` 定时监控（每1秒），调度新任务、监控运行中进程 |
| `stopProgram(String taskId)` | `ApiResult<MonitorVO>` | 终止系统进程，更新DB状态，触发重新调度 |
| `getProgramStatus(String taskId)` | `ApiResult<MonitorVO>` | 查询任务当前状态（进程或数据库） |
| `getRuntimeSnapshots()` | `Map<String, TaskRuntimeSnapshotDTO>` | 获取所有运行中任务快照映射 |
| `getRuntimeSnapshot(String taskId)` | `TaskRuntimeSnapshotDTO` | 获取单个任务运行时快照 |
| `startProgram(String taskId)` | `ApiResult<MonitorVO>` | 兼容旧启动接口（触发调度扫描） |

#### IMonitorTaskService — 方法列表

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `getTasksPage(MonitorTasksPageRequestDTO)` | `ApiResult<?>` | 分页查询监控任务（丰富运行时快照数据） |
| `updateTaskPriority(String taskId, Integer priority)` | `ApiResult<?>` | 更新待处理任务优先级（仅PENDING状态） |
| `getTaskSummary()` | `ApiResult<?>` | 获取按状态分组的任务统计摘要 |

### 9.3 Mapper 层

| 类名 | 说明 |
|------|------|
| `MonitorServerMapper` | 服务器表 Mapper：`selectServerPage` |
| `MonitorTaskMapper` | 监控任务表 Mapper：`selectTaskPage` |

### 9.4 Entity/DTO 层

| 类名 | 类别 | 说明 |
|------|------|------|
| `Server` | Entity | 服务器实体：name, instanceId, ip, specification, status, cpuCores, memory, cpuUsage, memoryUsage |
| `Task` | Entity | 监控任务实体：name, serverId, serverName, type, priority, cpuCoreNeed, memoryNeed, progress, status |
| `ProcessInfoDTO` | DTO | 进程信息：process, pid, exitCode, status, progress, serverId, serverName, errorMsg, startTime, endTime |
| `TaskRuntimeSnapshotDTO` | DTO | 任务运行时快照：taskId, status, progress, serverId, serverName, startTime, errorMsg |
| `MonitorServersPageRequestDTO` | DTO | 服务器分页查询：status, type + 继承 PageRequestDTO |
| `MonitorTasksPageRequestDTO` | DTO | 任务分页查询：status, serverId + 继承 PageRequestDTO |
| `MonitorVO` | VO | 监控状态：taskId, status |
| `MonitorTaskItemVO` | VO | 监控任务项：taskId, taskName, serverId, serverName, type, priority, cpuCoreNeed, memoryNeed, status, progress, startTime, errorMsg |
| `TaskSummaryVO` | VO | 任务摘要统计：pendingCount, runningCount, completedCount, failedCount, stoppedCount |
| `AliEcsSpecificationVO` | VO | 阿里云ECS规格：specification, cpuCore, memory |

---

## 10. 仿真属性管理

> 所有属性Controller和Service均为MyBatis-Plus自动生成的空桩，仅提供基础CRUD。以下按子类别列出。

### 10.1 基础属性 (Base Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `ModBaseAttributesController` | `IModBaseAttributesService` | `ModBaseAttributesServiceImpl` | `ModBaseAttributesMapper` | `ModBaseAttributes` |

**Entity 字段**：baseId, deviceName, deviceDescription, creator

### 10.2 设备属性 (Device Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `ModDevicesController` | `IModDevicesService` | `ModDevicesServiceImpl` | `ModDevicesMapper` | `ModDevices` |

**Entity 字段**：deviceId, deviceType, baseId, taskId

### 10.3 文件属性 (File Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `ModFilesController` | `IModFilesService` | `ModFilesServiceImpl` | `ModFilesMapper` | `ModFiles` |

**Entity 字段**：fileId, fileName, fileCategory, stage, fileAddress, creationTime, modificationTime, projectId

### 10.4 需求属性 (Requirement Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `ModRequirementsController` | `IModRequirementsService` | `ModRequirementsServiceImpl` | `ModRequirementsMapper` | `ModRequirements` |

**Entity 字段**：requirementId, requirementType, requirementParameters, taskId

### 10.5 材料属性 (Material Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `MaterialAttributesController` | `IMaterialAttributesService` | `MaterialAttributesServiceImpl` | `MaterialAttributesMapper` | `MaterialAttributes` |

**Entity 字段**：materialAttributesId, density, youngsModulus, poissonRatio, yieldStrength, tensileStrength, fractureToughness

### 10.6 网格属性 (Mesh Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `MeshAttributesController` | `IMeshAttributesService` | `MeshAttributesServiceImpl` | `MeshAttributesMapper` | `MeshAttributes` |

**Entity 字段**：meshAttributesId, meshType, nodeCoordinates, materialAttributesId

### 10.7 载荷谱属性 (Load Spectrum Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `LoadSpectrumAttributesController` | `ILoadSpectrumAttributesService` | `LoadSpectrumAttributesServiceImpl` | `LoadSpectrumAttributesMapper` | `LoadSpectrumAttributes` |

**Entity 字段**：loadSpectrumId, loadSpectrumName, loadSpectrumFilePath, loadSpectrumDescription, loadSpectrumType

### 10.8 内力求属性 (Internal Force Solution Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `InternalForceSolutionAttributesController` | `IInternalForceSolutionAttributesService` | `InternalForceSolutionAttributesServiceImpl` | `InternalForceSolutionAttributesMapper` | `InternalForceSolutionAttributes` |

**Entity 字段**：internalForceSolutionId, internalForceSolutionName, op2FilePath, internalForceSolutionDescription, internalForceSolutionType

### 10.9 刚体属性 (Rigid Body Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `RigidBodyAttributesController` | `IRigidBodyAttributesService` | `RigidBodyAttributesServiceImpl` | `RigidBodyAttributesMapper` | `RigidBodyAttributes` |

**Entity 字段**：rigidBodyAttributesId, rigidBodyShape, centerOfMass, connectionInformation, materialAttributesId, move

### 10.10 算子属性 (Operator Attributes)

| Controller | Service 接口 | Service 实现 | Mapper | Entity |
|------------|-------------|-------------|--------|--------|
| `OperatorAttributesController` | `IOperatorAttributesService` | `OperatorAttributesServiceImpl` | `OperatorAttributesMapper` | `OperatorAttributes` |

**Entity 字段**：operatorId, operatorName, algorithmRealize, calculateObject, operatorDescription, applicationType, materialType, algorithmType

---

## 11. 视图查询

> 所有ViewController均为MyBatis-Plus自动生成的空桩，对应数据库视图，无自定义接口。

| Controller | Service 接口 | Service 实现 | Mapper | Entity（表名） | 说明 |
|------------|-------------|-------------|--------|----------------|------|
| `DeviceTaskViewController` | `IDeviceTaskViewService` | `DeviceTaskViewServiceImpl` | `DeviceTaskViewMapper` | `device_task_view` | 设备-任务视图 |
| `ProjectDetailsViewController` | `IProjectDetailsViewService` | `ProjectDetailsViewServiceImpl` | `ProjectDetailsViewMapper` | `project_details_view` | 项目详情视图 |
| `ProjectListViewController` | `IProjectListViewService` | `ProjectListViewServiceImpl` | `ProjectListViewMapper` | `project_list_view` | 项目列表视图 |
| `TaskProjectViewController` | `ITaskProjectViewService` | `TaskProjectViewServiceImpl` | `TaskProjectViewMapper` | `task_project_view` | 任务-项目视图 |
| `UserPermissionsViewController` | `IUserPermissionsViewService` | `UserPermissionsViewServiceImpl` | `UserPermissionsViewMapper` | `user_permissions_view` | 用户权限视图 |

---

## 12. 外部程序接口

### 12.1 Controller 层

| 类名 | 路径 | 说明 |
|------|------|------|
| `ExternalProgramController` | `controller/External/ExternalProgramController.java` | 外部程序批量脚本生成 |

#### ExternalProgramController — 接口列表

| HTTP 方法 | 路径 | 方法签名 | 说明 |
|-----------|------|----------|------|
| `POST` | `/external/generateBat` | `generateRunBat(Map<String, String> params)` | 生成 `run_task_{taskId}.bat` 批处理脚本（参数：taskId, insPath, outputDir） |

---

## 13. 公共基础设施

### 13.1 API 层 (`common/api/`)

| 类名 | 路径 | 说明 |
|------|------|------|
| `IErrorCode` | `common/api/IErrorCode.java` | 错误码接口：`getCode()`, `getMessage()` |
| `ApiErrorCode` | `common/api/ApiErrorCode.java` | 错误码枚举：SUCCESS(200), FAILED(-1), VALIDATE_FAILED(400), UNAUTHORIZED(401), FORBIDDEN(403), RESOURCE_NOT_FOUND(404), INTERNAL_SERVER_ERROR(500), FILE_UPLOAD/DOWNLOAD_FAILED(1001/1002), INVALID_DATABASE_TYPE(1003), STORAGE_SPACE_INSUFFICIENT(1005), UNSUPPORTED_FILE_TYPE(1006), CERTIFICATE_GENERATION_FAILED(1007), TASK_CREATION/DELETION/START/STOP_FAILED(2001-2004), PROJECT_NOT_FOUND(2005), INVALID_TASK_STATUS(2006) |
| `ApiResult<T>` | `common/api/ApiResult.java` | 统一响应体：code, data, message；含`success()`, `failed()`, `resourceNotFound()`, `unauthorized()`, `forbidden()`, `internalServerError()` 等静态工厂方法 |

### 13.2 异常处理 (`common/exception/`)

| 类名 | 路径 | 说明 |
|------|------|------|
| `ApiException` | `common/exception/ApiException.java` | 业务异常（RuntimeException），携带 IErrorCode |
| `ApiAsserts` | `common/exception/ApiAsserts.java` | 断言工具类：`fail(String)`, `fail(IErrorCode)` |
| `CertificateGenerationException` | `common/exception/CertificateGenerationException.java` | 证书生成异常（继承ApiException） |
| `GlobalExceptionHandler` | `common/exception/GlobalExceptionHandler.java` | `@RestControllerAdvice` 全局异常处理器，捕获ApiException和CertificateGenerationException，返回统一ApiResult |

### 13.3 常量 (`common/constant/`)

| 类名 | 说明 |
|------|------|
| `Constant` | 通用常量：`dbTypes`（simulationResult, exampleLibrary, materialConstitutive, connectionPerformance, modelLibrary, aircraftDummy）, `moduleCategories`（pre/solver/post）, `moduleLibrary`（嵌套映射） |

### 13.4 状态常量 (`model/constant/`)

| 类名 | 说明 |
|------|------|
| `TaskStatusConstants` | 任务状态常量：`PENDING`, `RUNNING`, `COMPLETED`, `FAILED`, `STOPPED` |

---

## 14. 系统配置

### 14.1 Spring/Web 配置

| 类名 | 路径 | 说明 |
|------|------|------|
| `MvcConfig` | `config/MvcConfig.java` | 拦截器注册：RefreshInterceptor(0), AuthInterceptor(1)，排除路径：`/auth/verifyCode`, `/auth/jsonLogin`, `/modUsers/register`, `/components/install/**` |
| `SecurityConfig` | `config/SecurityConfig.java` | 安全配置：允许所有请求，禁用CSRF，启用CORS（支持所有源、GET/POST/PUT/DELETE/OPTIONS，凭证，3600s max-age） |
| `AsyncConfig` | `config/AsyncConfig.java` | 异步任务配置：corePoolSize=5, maxPoolSize=10, queueCapacity=20, 线程前缀"ExeAsync-" |
| `FilterConfig` | `config/FilterConfig.java` | 过滤器注册：XssFilter(order=0), QuitApiFilter(order=1)，均作用于`/*` |

### 14.2 数据层配置

| 类名 | 路径 | 说明 |
|------|------|------|
| `MybatisPlusConfig` | `config/MybatisPlusConfig.java` | MyBatis-Plus配置：分页插件（MySQL方言）+ 乐观锁插件，扫描`com.scut.industrial_software.mapper` |
| `RedisConfig` | `config/RedisConfig.java` | Redis配置：JSON序列化RedisTemplate + 带事务的StringRedisTemplate + 单机RedissonClient |

### 14.3 第三方服务配置

| 类名 | 路径 | 说明 |
|------|------|------|
| `AliOssProperties` | `config/AliOssProperties.java` | 阿里云OSS配置：endpoint, bucketName, accessKeyId, accessKeySecret |
| `AliyunEcsConfig` | `config/AliyunEcsConfig.java` | 阿里云ECS配置：accessKeyId/Secret, regionId, endpoint, connectionTimeout, readTimeout |
| `KaptchaConfig` | `config/KaptchaConfig.java` | 验证码配置：无边框，黑色文字，150x40，字号30，字符间距5 |

### 14.4 业务配置

| 类名 | 路径 | 说明 |
|------|------|------|
| `ComponentDownloadProperties` | `config/ComponentDownloadProperties.java` | 组件下载配置：sourceRoot(D:/resources)，publicBaseUrl，tokenExpireMinutes(10) |
| `ComponentStoreProperties` | `config/ComponentStoreProperties.java` | 组件存储路径映射：`Map<String, String> store` + `getPath(key)` |
| `LicenseStoreProperties` | `config/LicenseStoreProperties.java` | 许可证存储路径：impactTreatment/Solver/multipleTreatment/structure四种 |
| `PlatformLicenseProperties` | `config/PlatformLicenseProperties.java` | 平台许可证配置：公私钥别名/密码/路径等 |

---

## 15. 过滤器与拦截器

| 类名 | 路径 | 说明 |
|------|------|------|
| `XssFilter` | `filter/XssFilter.java` | XSS过滤器（order=0）：包装HttpServletRequest，通过`XssFilterCoreUtil.clean()`清理参数/请求头，支持白名单排除 |
| `QuitApiFilter` | `filter/QuitApiFilter.java` | API前缀过滤器（order=1）：去除请求URI中的`/api`前缀，转发到实际的Spring端点 |
| `RefreshInterceptor` | `filter/RefreshInterceptor.java` | 令牌刷新拦截器（order=0），preHandle中：
1. 提取`Authorization`头
2. 通过`TokenBlacklistService`检查黑名单  
3. 使用`JwtUtils.parseTokenAllowExpired()`解析JWT（允许过期解析）
4. 执行Lua原子脚本 `validateAndRefreshToken(username, token)` 验证并续期
5. 将用户DTO存入`UserHolder` |
| `AuthInterceptor` | `filter/AuthInterceptor.java` | 鉴权拦截器（order=1），preHandle中：
1. 从`UserHolder.getUser()`获取用户
2. 如果为null返回401
3. `afterCompletion`中调用`UserHolder.removeUser()`清理 |

### 拦截器执行链

```
请求 → XssFilter → QuitApiFilter(/api前缀移除) → RefreshInterceptor(令牌校验+续期) → AuthInterceptor(用户鉴权) → Controller
```

---

## 附录 A：全部类清单（按功能分类汇总）

| 功能分类 | Controller | Service接口 | Service实现 | Mapper | Entity | DTO/VO/Const |
|----------|-----------|-------------|-------------|--------|--------|--------------|
| 认证授权 | 2 | 2 | 3 | 0 | 0 | 6 |
| 用户管理 | 5 | 2 | 2 | 3 | 3 | 9 |
| 组织管理 | 1 | 1 | 1 | 1 | 1 | 6 |
| 项目管理 | 1 | 1 | 1 | 1 | 1 | 2 |
| 任务管理 | 1 | 1 | 1 | 1 | 1 | 4 |
| 许可证管理 | 1 | 6 | 10 | 2 | 5 | 3 |
| 文件管理 | 3 | 3 | 3 | 3 | 3 | 3 |
| 组件管理 | 1 | 1 | 1 | 1 | 1 | 1 |
| 服务器与监控 | 4(2废弃) | 3 | 3 | 2 | 2 | 8 |
| 仿真属性 | 10 | 10 | 10 | 10 | 10 | 0 |
| 视图查询 | 5 | 5 | 5 | 5 | 5 | 0 |
| 外部程序 | 1 | 0 | 0 | 0 | 0 | 0 |
| 公共基础设施 | 0 | 0 | 0 | 0 | 0 | 10 |
| 系统配置 | 0 | 0 | 0 | 0 | 0 | 13 |
| 过滤器/拦截器 | 0 | 0 | 0 | 0 | 0 | 4 |
| **合计** | **35** | **35** | **40** | **29** | **32** | **69** |

## 附录 B：实现状态统计

| 状态 | 数量 | 说明 |
|------|------|------|
| ✅ 已实现（含业务逻辑） | ~25 个Controller | 含17个活跃Controller + 24个ServiceImpl |
| ⚠️ 空桩（MyBatis-Plus自动生成） | ~26 个类 | 10个Attributes Controller + 10个ServiceImpl + 5个View Controller + 1个UserAuthorization Controller |
| ❌ 已废弃（注释/替代） | 2 个类 | ServerManagementController, MonitorProgramController |
| 🔧 骨架（待完成） | 3 个方法 | FileMetaService的分块上传/合并方法 |
