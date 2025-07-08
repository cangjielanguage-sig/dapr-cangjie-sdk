package dapr_cangjie_sdk.tea.actor

public class TeaActor {
    public let runtime: ActorRuntime

    internal TeaActor(
        private let tea: Tea,
        private let daprClient: DaprClient
    ) {
        runtime = ActorRuntime(daprClient)
    }

    public func mapHandlers(): Unit {
        mapDaprConfigHandler()
        mapDaprDeactivateActorHandler()
        mapDaprInvokeActorHandler()
        mapDaprInvokeActorReminderHandler()
        mapDaprInvokeActorTimerHandler()
        mapDaprHealthCheckHandler()
    }

    private func mapDaprConfigHandler(): Unit {
        tea.get("/dapr/config") { ctx =>
            ctx.sendJson(runtime.config)
        }
    }

    private func mapDaprDeactivateActorHandler(): Unit {
        tea.delete("/actors/:actorType/:actorId") { ctx =>
            let actorType = ctx.param("actorType").getOrThrow()
            let actorId = ctx.param("actorId").getOrThrow()
            // remove warnings
            let _ = try {
                runtime.deactivate(actorType, actorId)
            } catch (e: IllegalArgumentException) {
                ctx.setStatusCode(400)
            }
        }
    }

    private func mapDaprInvokeActorHandler(): Unit {
        tea.put("/actors/:actorType/:actorId/method/:methodName") { ctx =>
            let actorType = ctx.param("actorType").getOrThrow()
            let actorId = ctx.param("actorId").getOrThrow()
            let methodName = ctx.param("methodName").getOrThrow()
            let data = ctx.getRawData()
            let arg = if (data.size == 0) {
                DataModelNull()
            } else {
                data |> JsonValue.fromStr |> DataModel.fromJson
            }
            let r = runtime.invokeMethodRaw(actorType, actorId, methodName, arg)
            ctx.sendString(r.toJson().toString())
        }
    }

    private func mapDaprInvokeActorReminderHandler(): Unit {
        tea.put("/actors/:actorType/:actorId/method/remind/:reminderName") { ctx =>
            let actorType = ctx.param("actorType").getOrThrow()
            let actorId = ctx.param("actorId").getOrThrow()
            let reminderName = ctx.param("reminderName").getOrThrow()
            let reminder = ctx.bindJson<ActorReminder>()
            runtime.invokeReminder(actorType, actorId, reminderName, reminder)
            ctx.send()
        }
    }

    private func mapDaprInvokeActorTimerHandler(): Unit {
        tea.put("/actors/:actorType/:actorId/method/timer/:timerName") { ctx =>
            let actorType = ctx.param("actorType").getOrThrow()
            let actorId = ctx.param("actorId").getOrThrow()
            let timerName = ctx.param("timerName").getOrThrow()
            let timer = ctx.bindJson<ActorTimer>()
            runtime.invokeTimer(actorType, actorId, timerName, timer)
            ctx.send()
        }
    }

    private func mapDaprHealthCheckHandler(): Unit {
        tea.get("/healthz") { ctx =>
            ctx.setStatusCode(200)
            ctx.send()
        }
    }
}