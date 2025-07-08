package dapr_cangjie_sdk.test.actor

import std.unittest.testmacro.*
import std.unittest.mock.mockmacro.*
import dapr_cangjie_sdk.actor.macros.*

@Actor
private class RemindableActor <: AbstractActor {
    protected RemindableActor(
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

    @ActorReminder[increase]
    public func increaseReminder(): Unit {
        stateManager.set(NumberKey, stateManager.get<Int>(NumberKey) + 1)
    }

    @ActorReminder
    public func increaseBy(by: Int): Unit {
        stateManager.set(NumberKey, stateManager.get<Int>(NumberKey) + by)
    }

    @ActorReminder
    public func increaseByReminder(reminder: ActorReminder): Unit {
        let by = reminder.data |> Int.deserialize
        stateManager.set(NumberKey, stateManager.get<Int>(NumberKey) + by)
    }
}

@Test
class ActorReminderTest {
    @TestCase
    func invokeReminder() {
        let mockDaprClient = mock<DaprClient>()
        @On(mockDaprClient.saveActorStateTransactionally(_, _, _)).returns()

        let runtime = ActorRuntime(mockDaprClient)
        runtime.registerActor("remindable-actor") { id, ctx => RemindableActor(id, ctx) }
        
        runtime.invokeMethod("remindable-actor", "a", "reset")
        @Assert(
            runtime.invokeMethodAs<Int>("remindable-actor", "a", "get"),
            0
        )

        runtime.invokeReminder("remindable-actor", "a", "increase", ActorReminder(
            "1s",
            "2s",
            "3s",
            DataModelNull()
        ))

        @Assert(
            runtime.invokeMethodAs<Int>("remindable-actor", "a", "get"),
            1
        )

        runtime.invokeReminder("remindable-actor", "a", "increaseBy", ActorReminder(
            "1s",
            "2s",
            "3s",
            1.serialize()
        ))

        @Assert(
            runtime.invokeMethodAs<Int>("remindable-actor", "a", "get"),
            2
        )

        runtime.invokeReminder("remindable-actor", "a", "increaseByReminder", ActorReminder(
            "1s",
            "2s",
            "3s",
            1.serialize()
        ))

        @Assert(
            runtime.invokeMethodAs<Int>("remindable-actor", "a", "get"),
            3
        )
    }
}