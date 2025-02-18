package dapr_cangjie_sdk.test.tea.subscription

import std.unittest.testmacro.*

private class Subscribe {
    Subscribe(
        var pubsubname: String,
        var topic: String,
        var routes: Routes,
        var metadata: ?HashMap<String, String>
    ) {}
}

extend Subscribe <: Serializable<Subscribe> {
    public func serialize(): DataModel {
        throw UnsupportedException()
    }
    public static func deserialize(dm: DataModel): Subscribe {
        let dms = match (dm) {
            case dms: DataModelStruct => dms
            case _ => throw Exception("DataModel is not DataModelStruct")
        }
        return Subscribe(
            dms.get("pubsubname") |> String.deserialize,
            dms.get("topic") |> String.deserialize,
            dms.get("routes") |> Routes.deserialize,
            dms.get("metadata") |> Option<HashMap<String, String>>.deserialize
        )
    }
}

@Test
class DaprTeaSubscriptionTest {
    @TestCase
    func testHandler() {
        let app = Tea.default()

        app.topic.pubsubName("pubsub").topic("inventory").rule('event.type == "widget"').rawPayload().group("/lol").post("/widgets") { ctx =>
            let rawData = ctx.getRawData()
            rawData |> println
            ctx.string(200, rawData)
        }
        app.topic.pubsubName("pubsub").topic("inventory").rule('event.type == "gadget"').rawPayload().post("/gadgets") { ctx =>
            let rawData = ctx.getRawData()
            rawData |> println
            ctx.string(200, rawData)
        }
        app.topic.pubsubName("pubsub").topic("inventory").rawPayload().post("/products") { ctx =>
            let rawData = ctx.getRawData()
            rawData |> println
            ctx.string(200, rawData)
        }

        app.subscriptions.mapHandler()

        spawn { app.run(38080) }

        let client = ClientBuilder().build()
        let subList = client.get("http://127.0.0.1:38080/dapr/subscribe") |> getBodyAs<Array<Subscribe>>
        @Assert(subList.size, 1)
        let sub = subList[0]
        @Assert(sub.pubsubname, "pubsub")
        @Assert(sub.topic, "inventory")
        @Assert(sub.routes.rules[0].`match`, "event.type == \"widget\"")
        @Assert(sub.routes.rules[0].path, "/lol/widgets")
        @Assert(sub.routes.rules[1].`match`, "event.type == \"gadget\"")
        @Assert(sub.routes.rules[1].path, "/gadgets")
        @Assert(sub.routes.default, "/products")
        @Assert(sub.metadata.getOrThrow().size, 1)
        @Assert(sub.metadata.getOrThrow()["rawPayload"], "true")

        app.shutDown()
    }
}