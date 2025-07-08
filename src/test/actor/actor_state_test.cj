package dapr_cangjie_sdk.test.actor

import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import dapr_cangjie_sdk.actor.macros.*

@Actor
private class CounterActor <: AbstractActor {
    protected CounterActor(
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

    @ActorMethod
    public func increase(by: Int): Unit {
        let old = stateManager.get<Int>(NumberKey)
        stateManager.set(NumberKey, old + by)
    }
}

@Test
class ActorStateTest {
    @TestCase
    func invokeMethod() {
        let mockDaprClient = mock<DaprClient>()
        @On(mockDaprClient.getActorState(_, _, _)).returns(None)
        @On(mockDaprClient.saveActorStateTransactionally(_, _, _)).returns()

        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("counter-actor") { id, ctx => CounterActor(id, ctx) }
        
        @AssertThrows(
            runtime.invokeMethodAs<Int>("counter-actor", "a", "get")
        )
        runtime.invokeMethod("counter-actor", "a", "reset")
        @Assert(
            runtime.invokeMethodAs<Int>("counter-actor", "a", "get"),
            0
        )
        runtime.invokeMethod("counter-actor", "a", "increase", 1)
        @Assert(
            runtime.invokeMethodAs<Int>("counter-actor", "a", "get"),
            1
        )
        runtime.invokeMethod("counter-actor", "a", "increase", 100)
        @Assert(
            runtime.invokeMethodAs<Int>("counter-actor", "a", "get"),
            101
        )
    }
}