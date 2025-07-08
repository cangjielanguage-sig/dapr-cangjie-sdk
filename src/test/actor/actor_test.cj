package dapr_cangjie_sdk.test.actor

import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import dapr_cangjie_sdk.actor.macros.*

@Actor
private class MyActor <: AbstractActor {
    protected MyActor(
        runtimeContext: ActorRuntimeContext,
        id: String
    ) {
        super(runtimeContext, id)
    }

    @ActorMethod[hello_world]
    public func hello(): String {
        return "hello ${id}!"
    }
}

private var lifeCycleInstance = None<LifeCycleTestActor>

@Actor
private class LifeCycleTestActor <: AbstractActor {
    protected LifeCycleTestActor(
        runtimeContext: ActorRuntimeContext,
        id: String
    ) {
        super(runtimeContext, id)
        lifeCycleInstance = this
    }

    internal let called = ArrayList<String>()

    @ActorMethod
    public func test(): Unit {
        called.append("func")
    }

    protected override func onActivate() {
        called.append("activate")
    }

    protected override func onDeactivate() {
        called.append("deactivate")
    }

    protected override func onPreActorMethod(ctx: ActorMethodContext) {
        called.append("pre-" + match (ctx) {
            case ActorMethod(m) => "actor-${m}"
            case Reminder(m) => "reminder-${m}"
            case Timer(m) => "timer-${m}"
        })
    }

    protected override func onPostActorMethod(ctx: ActorMethodContext) {
        called.append("post-" + match (ctx) {
            case ActorMethod(m) => "actor-${m}"
            case Reminder(m) => "reminder-${m}"
            case Timer(m) => "timer-${m}"
        })
    }
}

@Test
class ActorTest {
    @TestCase
    func invokeMethod() {
        let mockDaprClient = mock<DaprClient>()
        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("my-actor") { id, ctx => MyActor(id, ctx) }
        let id = randomUUID()
        @AssertThrows[IllegalArgumentException](
            runtime.invokeMethodAs<String>("my-actor", id, "hello")
        )
        let r = runtime.invokeMethodAs<String>("my-actor", id, "hello_world")
        @Assert(r, "hello ${id}!")
    }

    @TestCase
    func config() {
        let mockDaprClient = mock<DaprClient>()
        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("my-actor1") { id, ctx => MyActor(id, ctx) }
        runtime.registerActor("my-actor2") { id, ctx => MyActor(id, ctx) }
        let actor3Config = ActorTypeConfig()
        actor3Config.actorIdleTimeout = Duration.hour
        actor3Config.actorScanInterval = Duration.minute + Duration.second * 30
        actor3Config.drainOngoingCallTimeout = None
        actor3Config.drainRebalancedActors = true
        runtime.registerActor("my-actor3", actor3Config) { id, ctx => MyActor(id, ctx) }

        let config = (runtime.config.serialize() as DataModelStruct).getOrThrow()
        let entities = config.get("entities") |> Array<String>.deserialize
        @Assert(entities, ["my-actor1", "my-actor2", "my-actor3"])
        let entitiesConfig = (config.get("entitiesConfig") as DataModelSeq).getOrThrow().getItems()
        @Assert(entitiesConfig.size, 1)
        let actor3ConfigModel = (entitiesConfig[0] as DataModelStruct).getOrThrow()
        @Assert(
            actor3ConfigModel.get("entities") |> Array<String>.deserialize,
            ["my-actor3"]
        )
        @Assert(
            actor3ConfigModel.get("actorIdleTimeout") |> String.deserialize,
            "1h"
        )
        @Assert(
            actor3ConfigModel.get("actorScanInterval") |> String.deserialize,
            "1m30s"
        )
        @Assert(
            (actor3ConfigModel.get("drainOngoingCallTimeout") |> Option<String>.deserialize).isNone()
        )
        @Assert(
            actor3ConfigModel.get("drainRebalancedActors") |> Bool.deserialize,
            true
        )
    }

    @TestCase
    func lifecycle() {
        let mockDaprClient = mock<DaprClient>()
        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("lifecycle-actor") { id, ctx => LifeCycleTestActor(id, ctx) }
        let id = randomUUID()
        runtime.invokeMethod("lifecycle-actor", id, "test")
        runtime.deactivate("lifecycle-actor", id)
        @Assert(
            lifeCycleInstance.getOrThrow().called.toArray(),
            [
                "activate",
                "pre-actor-test",
                "func",
                "post-actor-test",
                "deactivate"
            ]
        )
    }
}