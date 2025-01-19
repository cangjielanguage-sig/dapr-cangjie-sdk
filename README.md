<div align="center">
<h1>Dapr Cangjie SDK</h1>
</div>

<p align="center">
<img alt="" src="https://img.shields.io/badge/release-v0.1.0-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjc-v0.53.13-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/cjcov-87.9%25-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/state-孵化-brightgreen" style="display: inline-block;" />
<img alt="" src="https://img.shields.io/badge/domain-Cloud-brightgreen" style="display: inline-block;" />
</p>

## 介绍

**Dapr** 是一个可移植的、事件驱动的运行时，它使任何开发人员能够轻松构建出弹性的、无状态和有状态的应用程序，并可运行在云平台或边缘计算中。

**Dapr Cangjie SDK**是**Dapr SDK**的**仓颉**实现，实现了一个支持使用 HTTP 协议访问 Dapr 边车的客户端。

[点击此链接了解 Dapr](https://learn.microsoft.com/zh-cn/shows/open-at-microsoft/introduction-to-dapr?wt.mc_id=studentamb_401116)

### 项目特性

- 支持通过 `HTTP` 协议调用 Dapr 边车

### 项目计划

- 2025年2月 - 发布 `0.1.0` 版本

## 项目架构

`dapr_cangjie_sdk.client.http.DaprHttpClient` 实现了 `HTTP` 协议的 `Dapr` 客户端。

### 源码目录

```shell
.
├── build.bat               # windows 构建脚本
├── build.sh                # linux 构建脚本
├── CHANGELOG.md            # 变更日志
├── README.md               # 整体介绍
└── src                     # 源码目录
    ├── client              # Dapr Client
    │   ├── exception       # Dapr Client 相关异常
    │   ├── http            # Dapr Client HTTP 客户端实现
    │   └── dapr_client.cj  # Dapr Client 接口定义
    └── test                # 测试
```

### 接口说明

#### `dapr_cangjie_sdk.client.DaprClient`

```cangjie
public interface DaprClient {

    /**
     * 远程调用 Dapr 应用上的方法
     *
     * @param appId 远程应用的 App ID
     * @param methodName 待调用远程应用的方法或 URL
     * @param request 传递给被调用方法的请求
     * @return 远程应用方法的响应
     */
    func invokeMethod(
        appId: String,
        methodName: String,
        request: Request
    ): Response

    /**
     * 向给出的主题发布一个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     */
    func publishEvent(
        pubsubName: String,
        topic: String
    ): Unit    

    /**
     * 向给出的主题发布一个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param meta 可选的元数据. 可以是以下内容:
     *   ttlInSeconds - 消息过期秒数
     *   rawPayload - 决定 Dapr 是否不将待发布的事件封装为云事件 CloudEvent 的布尔值
     * @note 额外的元数据参数取决于不同的 pubsub 组件
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        meta: Map<String, String>
    )

    /**
     * 向给出的主题发布一个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param data 事件数据，可以是一个可序列化的对象或者一个云事件
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: DataModel
    ): Unit

    /**
     * 向给出的主题发布一个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param data 事件数据，可以是一个可序列化的对象或者一个云事件
     * @param meta 可选的元数据. 可以是以下内容:
     *   ttlInSeconds - 消息过期秒数
     *   rawPayload - 决定 Dapr 是否不将待发布的事件封装为云事件 CloudEvent 的布尔值
     * @note 额外的元数据参数取决于不同的 pubsub 组件
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: DataModel,
        meta: Map<String, String>
    ): Unit

    /**
     * 向给出的主题发布一个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param data 事件数据，可以是一个可序列化的对象或者一个云事件
     * @param dataContentType 数据的 MIME 类型，如 application/json.
     * @param meta 可选的元数据. 可以是以下内容:
     *   ttlInSeconds - 消息过期秒数
     *   rawPayload - 决定 Dapr 是否不将待发布的事件封装为云事件 CloudEvent 的布尔值
     * @note 额外的元数据参数取决于不同的 pubsub 组件
     */
    func publishEvent(
        pubsubName: String,
        topic: String,
        data: Array<Byte>,
        dataContentType: String,
        meta: Map<String, String>
    ): Unit

    /**
     * 向给定的主题发布多个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param data 事件数据序列，可以是一个可序列化的对象或者一个云事件的序列
     * @return 批量发布响应对象，事件序列中发布失败的信息会包含在其中
     */
    func bulkPublishEvent(
        pubsubName: String,
        topic: String,
        data: Array<DataModel>
    ): BulkPublishResponse

    /**
     * 向给定的主题发布多个消息
     *
     * @param pubsubName pubsub 组件名称
     * @param topic 主题名称
     * @param data 事件数据序列，可以是一个可序列化的对象或者一个云事件的序列
     * @param meta 可选的元数据. 可以是以下内容:
     *   rawPayload - 决定 Dapr 是否不将待发布的事件封装为云事件 CloudEvent 的布尔值
     *   maxBulkPubBytes - 一个批量发布事件中的最大字节数
     * @return 批量发布响应对象，事件序列中发布失败的信息会包含在其中
     */
    func bulkPublishEvent(
        pubsubName: String,
        topic: String,
        data: Array<DataModel>,
        meta: Map<String, String>
    ): BulkPublishResponse

    /**
     * 调用一个 Dapr 输出 Binding
     *
     * @param bindingName binding 组件名称
     * @param operation Dapr bindings 支持多种操作，比如 `create`。查看不同的[组件支持](https://docs.dapr.io/reference/components-reference/supported-bindings/)。
     * @param data 被发送到输出 Binding 的载荷
     * @return 服务器返回响应
     */
    func invokeBinding(
        bindingName: String,
        operation: String,
        data: DataModel
    ): Response

    /**
     * 调用一个 Dapr 输出 Binding
     *
     * @param bindingName binding 组件名称
     * @param operation Dapr bindings 支持多种操作，比如 `create`。查看不同的[组件支持](https://docs.dapr.io/reference/components-reference/supported-bindings/)。
     * @param data 被发送到输出 Binding 的载荷
     * @param meta 可选的元数据
     * @return 服务器返回响应
     */
    func invokeBinding(
        bindingName: String,
        operation: String,
        data: DataModel,
        meta: Map<String, String>
    ): Response

    /**
     * 通过 Dapr 调用一个 Actor 方法
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param method 要调用的方法名
     * @param request 需要传递给 Actor 方法的请求
     * @return 被调用的远程应用上 Actor 的响应
     */
    func invokeActor(
        actorType: String,
        actorId: String,
        method: String,
        request: Request
    ): Response

    /**
     * 以事务的方式对 Actor 的状态进行修改
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param operations 操作序列。在 `ActorStateTTL` 特性启用的情况下，Actor 客户端可以设置 `ttlInSeconds` 属性作为元数据，使得状态在一段时间后失效。未设置 `ttlInSeconds` 属性，状态将不会过期。
     */
    func saveActorStateTransactionally(
        actorType: String,
        actorId: String,
        operations: Array<ActorStateOperation>
    ): Unit

    /**
     * 使用一个特定的键获取一个 Actor 的状态
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param key 状态的键
     * @return 状态的值
     */
    func getActorState(
        actorType: String,
        actorId: String,
        key: String
    ): DataModel

    /**
     * 为 Actor 创建一个持久化的提醒器
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param name 提醒器名称
     * @param reminder 待创建的提醒器
     */
    func registerActorReminder(
        actorType: String,
        actorId: String,
        name: String,
        reminder: ActorReminder
    ): Unit

    /**
     * 获取 Actor 的提醒器
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param name 提醒器名称
     * @return 获取的提醒器.
     */
    func getActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): ?ActorReminder

    /**
     * 删除 Actor 的一个提醒器
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param name 提醒器名称
     */
    func unregisterActorReminder(
        actorType: String,
        actorId: String,
        name: String
    ): Unit

    /**
     * 为 Actor 创建一个定时器
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param name 定时器名称
     * @param timer 待创建的定时器
     */
    func registerActorTimer(
        actorType: String,
        actorId: String,
        name: String,
        timer: ActorTimer
    ): Unit

    /**
     * 为 Actor 删除一个定时器
     *
     * @param actorType Actor 类
     * @param actorId Actor ID
     * @param name 定时器名称
     */
    func unregisterActorTimer(
        actorType: String,
        actorId: String,
        name: String
    ): Unit

    /**
     * 从秘密存储中获取值
     * 
     * @param storeName 秘密存储组件名称
     * @param key 秘密对应的键
     * @return 获取到秘密的键值对
     */
    func getSecret(
        storeName: String,
        key: String
    ): Map<String, String>

    /**
     * 从秘密存储中获取值
     * 
     * @param storeName 秘密存储组件名称
     * @param key 秘密对应的键
     * @param meta 可选的元数据
     * @return 获取到秘密的键值对
     */
    func getSecret(
        storeName: String,
        key: String,
        meta: Map<String, String>
    ): Map<String, String>

    /**
     * 获取秘密存储中的所有秘密
     * 
     * @param storeName 秘密存储组件名称
     * @return 一个键为秘密名称，值为秘密键值对的 Map
     */
    func getBulkSecret(
        storeName: String
    ): Map<String, Map<String, String>>

    /**
     * 获取秘密存储中的所有秘密
     * 
     * @param storeName 秘密存储组件名称
     * @param meta 可选的元数据
     * @return 一个键为秘密名称，值为秘密键值对的 Map
     */
    func getBulkSecret(
        storeName: String,
        meta: Map<String, String>
    ): Map<String, Map<String, String>>
    
    
    /**
     * 从配置组件中获取所有配置项
     *
     * @param storeName 配置组件的名称
     * @return 一个包含所有配置项的 Map
     */
    func getConfiguration(
        storeName: String
    ): Map<String, ConfigurationItem>

    /**
     * 从配置组件中获取配置项
     *
     * @param storeName 配置组件的名称
     * @param keys 指定要订阅的配置项键名列表
     * @return 一个包含配置项的 Map
     */
    func getConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): Map<String, ConfigurationItem>

    /**
     * 订阅配置组件中的所有配置项
     *
     * @param storeName 配置组件的名称
     * @return 返回的 ID 可被用于取消配置项的订阅，需要被应用程序自行持有。
     */
    func subscribeConfiguration(
        storeName: String
    ): String

    /**
     * 订阅配置组件中的一些配置项
     *
     * @param storeName 配置组件的名称
     * @param keys 指定要订阅的配置项键名列表
     * @return 返回的 ID 可被用于取消配置项的订阅，需要被应用程序自行持有。
     */
    func subscribeConfiguration(
        storeName: String,
        keys: Iterable<String>
    ): String

    /**
     * 取消配置订阅
     *
     * @param storeName 配置组件的名称
     * @param subscriptionId 订阅 API 返回的订阅 ID
     */
    func unsubscribeConfiguration(
        storeName: String,
        subscriptionId: String
    ): Unit

    /**
     * 通过提供一个命名的锁拥有者和要锁定的资源 ID 来获取锁
     *
     * @param storeName 锁组件名称
     * @param resourceId 指定需要锁定的资源 ID
     * @param lockOwner 锁的所有者，应为每次请求设置唯一值。
     * @param expiryInSeconds 过期前持有锁的秒数
     * @return 如果成功上锁，则返回真
     */
    func lock(
        storeName: String,
        resourceId: String,
        lockOwner: String,
        expiryInSeconds: Int
    ): Bool

    /**
     * 通过提供一个命名的锁拥有者和要锁定的资源 ID 来解开锁
     * 
     * @param storeName 锁组件名称
     * @param resourceId 指定需要锁定的资源 ID
     * @param lockOwner 锁的所有者，应为每次请求设置唯一值。
     * @return 解锁结果
     */
    func unlock(
        storeName: String,
        resourceId: String,
        lockOwner: String
    ): UnlockResponseStatus

    /**
     * 执行 Dapr 边车健康检查
     *
     * @return 如果健康则返回真
     */
    func checkHealth(): Bool

    /**
     * 执行 Dapr 边车出站 API 的健康检查
     * 
     * @return 如果健康则返回真
     */
    func checkOutboundHealth(): Bool

    /**
     * 执行 checkOutboundHealth() 直到健康为止
     *
     * @return 调用返回的函数以结束等待
     */
    func waitForSidecar(): () -> Unit

    /**
     * 获取 Dapr 边车信息
     * 
     * @return Dapr 边车信息.
     */
    func getMetadata(): GetMetadataResponse

    /**
     * 为 Dapr 边车信息添加一个自定义标签
     * 
     * @param attributeName 自定义属性名称
     * @param attributeValue 自定义属性值
     */
    func setMetadata(attributeName: String, attributeValue: String): Unit


    /**
     * 使用特定的键和密码学组件对一个值加密
     *
     * @param storeName 密码学组件名称
     * @param stream 待加密的数据
     * @param keyName 要执行的加密操作键名
     * @param encryptOptions 加密选项
     * @return 加密后的数据
     */
    func encrypt(
        storeName: String,
        stream: InputStream,
        keyName: String,
        encryptOptions: EncryptOptions
    ): InputStream

    /**
     * 使用特定的键和密码学组件对一个值解密
     * 
     * @param storeName 密码学组件名称
     * @param stream 待解密的数据
     * @param keyName 要执行的解密操作键名
     * @return 解密后的数据
     */
    func decrypt(
        storeName: String,
        stream: InputStream,
        keyName: String
    ): InputStream
}
```


## 使用说明
### 引入依赖


在 `cjpm.toml` 中的 `[dependencies]` 内添加如下内容：

```toml
dapr_cangjie_sdk = { git = "https://gitcode.com/PermissionDog/dapr-cangjie-sdk", branch = "cj_0.53.13" }
```

添加后 `cjpm.toml` 如下所示：

```toml
[dependencies]
  dapr_cangjie_sdk = { git = "https://gitcode.com/PermissionDog/dapr-cangjie-sdk", branch = "cj_0.53.13" }

[package]
  cjc-version = "0.53.13"
  compile-option = ""
  description = "nothing here"
  link-option = ""
  name = "your_package_name_here"
  output-type = "executable"
  src-dir = ""
  target-dir = ""
  version = "1.0.0"
  package-configuration = {}
```



### 功能示例

TODO

## 约束与限制

支持仓颉版本 `0.53.13`。

## 开源协议
[MIT License](LICENSE)

## 参与贡献

欢迎给我们提交PR，欢迎给我们提交Issue，欢迎参与任何形式的贡献。

本项目是 [SIGCANGJIE / 仓颉兴趣组](https://gitcode.com/SIGCANGJIE) 培育的社区项目。

<center><img src="https://raw.gitcode.com/SIGCANGJIE/homepage/attachment/uploads/eda83126-b3fc-4e77-b09e-cd213274004f/sigcangjie.png" /></center>