package dapr_cangjie_sdk.test.tea.actor

import std.unittest.testmacro.*
import dapr_cangjie_sdk.actor.macros.*

@Actor
private class MyActor <: AbstractActor {
    protected MyActor(
        runtimeContext: ActorRuntimeContext,
        id: String
    ) {
        super(runtimeContext, id)
    }


    @ActorMethod["say_hello"]
    public func hello(name: String): String {
        return "hello ${name}! ${id}"
    }

    @ActorMethod
    public func test(): Unit {
    }
}
@Test
class DaprTeaActorTest {
    @TestCase
    func testHandler() {
        let app = Tea.default()
        app.daprClient = DaprHttpClientBuilder().host("localhost").port(3500).build()
        app.actor.runtime.registerActor("my-actor") { ctx, id => MyActor(ctx, id) }
        app.actor.mapHandlers()

        // app.run(38080)
        // spawn { app.run(38080) }

        // app.shutDown()
    }
}