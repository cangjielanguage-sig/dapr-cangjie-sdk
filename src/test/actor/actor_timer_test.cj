package dapr_cangjie_sdk.test.actor

import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import dapr_cangjie_sdk.actor.macros.*

@Actor
private class TimerableActor <: AbstractActor {
    protected TimerableActor(
        runtimeContext: ActorRuntimeContext,
        id: String
    ) {
        super(runtimeContext, id)
    }
    
    private static const NumberKey = "number"

    @ActorMethod
    public func reset(): Unit {
        stateManager.set(NumberKey, 0)
    }

    @ActorMethod
    public func get(): Int {
        stateManager.get<Int>(NumberKey)
    }

    @ActorTimerCallback[increase]
    public func increaseTimer(): Unit {
        stateManager.set(NumberKey, stateManager.get<Int>(NumberKey) + 1)
    }

    @ActorTimerCallback
    public func increaseBy(by: Int): Unit {
        stateManager.set(NumberKey, stateManager.get<Int>(NumberKey) + by)
    }
}

@Test
class ActorTimerTest {
    @TestCase
    func invokeTimer() {
        let mockDaprClient = mock<DaprClient>()
        @On(mockDaprClient.saveActorStateTransactionally(_, _, _)).returns()

        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("timerable-actor") { id, ctx => TimerableActor(id, ctx) }
        
        runtime.invokeMethod("timerable-actor", "a", "reset")
        @Assert(
            runtime.invokeMethodAs<Int>("timerable-actor", "a", "get"),
            0
        )

        runtime.invokeTimer("timerable-actor", "a", "timer-increase", ActorTimer(
            "1s",
            "2s",
            "3s",
            DataModelNull(),
            "increase"
        ))

        @Assert(
            runtime.invokeMethodAs<Int>("timerable-actor", "a", "get"),
            1
        )

        runtime.invokeTimer("timerable-actor", "a", "timer-increaseBy", ActorTimer(
            "1s",
            "2s",
            "3s",
            1.serialize(),
            "increaseBy"
        ))

        @Assert(
            runtime.invokeMethodAs<Int>("timerable-actor", "a", "get"),
            2
        )
    }
}