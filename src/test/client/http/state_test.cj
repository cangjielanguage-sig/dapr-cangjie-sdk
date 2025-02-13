package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class StateTest {
    @TestCase
    func saveState_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)   
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.contentType"), "application/json")
                @Assert(req.getUrl().queryForm.get("metadata.a"), "b")
                @Assert(req.getUrl().path, "/v1.0/state/starwars")
            }
            .build()

        client.saveState(
            "starwars",
            [
                StateItem(
                    "weapon",
                    "DeathStar".serialize(),
                    "1234",
                    None,
                    None
                )
            ],
            HashMap<String, String>(
                ("a", "b")
            )
        )
    }

    @TestCase
    func saveState_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.saveState("")
        )
    }

    @TestCase
    func saveState_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store statestore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/statestore")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.saveState("statestore")
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store statestore is not found")
    }

    @TestCase
    func getState_stateFound() {
        let client = TestDaprHttpClientBuilder()
            .ok()   
            .json('"DeathStar"')
            .header("Etag", "1234")
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.a"), "b")
                @Assert(req.getUrl().queryForm.get("consistency"), "strong")
                @Assert(req.getUrl().path, "/v1.0/state/starwars/weapon")
            }
            .build()

        let state = client.getState(
            "starwars",
            "weapon",
            Strong,
            HashMap<String, String>(
                ("a", "b")
            )
        )
        @Assert(state.key, "weapon")
        @Assert(String.deserialize(state.value), "DeathStar")
        @Assert(state.etag, "1234")
    }

    @TestCase
    func getState_stateNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(204)   
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/starwars/weapon")
            }
            .build()

        let state = client.getState("starwars", "weapon")
        @Assert(state.key, "weapon")
        @Assert(Option<String>.deserialize(state.value).isNone())
        @Assert(state.etag.isNone())
    }

    @TestCase
    func getState_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state//weapon")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getState("", "weapon")
        )
    }

    @TestCase
    func getState_emptyKey() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/starwars/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getState("starwars", "")
        )
    }

    @TestCase
    func getState_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store statestore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/statestore/k")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.getState("statestore", "k")
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store statestore is not found")
    }

    @TestCase
    func getBulkState_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state//bulk")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getBulkState("", [], 0)
        )
    }

    @TestCase
    func getBulkState_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store statestore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/statestore/bulk")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.getBulkState("statestore", [], 0)
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store statestore is not found")
    }

    @TestCase
    func getBulkState_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
            [
                {
                    "key": "planet1",
                    "data": {
                        "name": "Tatooine"
                    },
                    "etag": "2"
                },
                {
                    "key": "planet2"
                }
            ]
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.partitionKey"), "mypartitionKey")
                @Assert(req.getUrl().path, "/v1.0/state/statestore/bulk")
            }
            .build()

        let states = client.getBulkState("statestore", [
            "planet1", "planet2"
        ], 0, HashMap<String, String>(
            ("partitionKey", "mypartitionKey")
        ))
        @Assert(states[0].key, "planet1")
        let v1 = HashMap<String, String>.deserialize(states[0].value)
        @Assert(v1["name"], "Tatooine")
        @Assert(v1.size, 1)
        @Assert(states[0].etag, "2")
        @Assert(states[1].key, "planet2")
        @Assert(Option<String>.deserialize(states[1].value).isNone())
        @Assert(states[1].etag.isNone())
    }

    @TestCase
    func deleteState_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("concurrency"), "last-write")
                @Assert(req.getUrl().queryForm.get("consistency"), "eventual")
                @Assert(req.getUrl().queryForm.get("metadata.contentType"), "application/json")
                @Assert(req.getUrl().path, "/v1.0/state/statestore/k")
                @Assert(req.getHeader("If-Match"), "my-etag")
            }
            .build()

        client.deleteState(
            "statestore",
            "k",
            StateOptions(StateConcurrency.LastWrite, StateConsistency.Eventual),
            "my-etag",
            HashMap<String, String>(
                ("contentType", "application/json")
            )
        )
    }

    @TestCase
    func deleteState_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("concurrency"), "last-write")
                @Assert(req.getUrl().queryForm.get("consistency"), "eventual")
                @Assert(req.getUrl().queryForm.get("metadata.contentType"), "application/json")
                @Assert(req.getUrl().path, "/v1.0/state//k")
                @Assert(req.getHeader("If-Match"), "my-etag")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.deleteState(
                "",
                "k",
                StateOptions(StateConcurrency.LastWrite, StateConsistency.Eventual),
                "my-etag",
                HashMap<String, String>(
                    ("contentType", "application/json")
                )
            )
        )
    }

    @TestCase
    func deleteState_emptyKey() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("concurrency"), "last-write")
                @Assert(req.getUrl().queryForm.get("consistency"), "eventual")
                @Assert(req.getUrl().queryForm.get("metadata.contentType"), "application/json")
                @Assert(req.getUrl().path, "/v1.0/state/statestore/")
                @Assert(req.getHeader("If-Match"), "my-etag")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.deleteState(
                "statestore",
                "",
                StateOptions(StateConcurrency.LastWrite, StateConsistency.Eventual),
                "my-etag",
                HashMap<String, String>(
                    ("contentType", "application/json")
                )
            )
        )
    }

    @TestCase
    func deleteState_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store statestore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("concurrency"), "last-write")
                @Assert(req.getUrl().queryForm.get("consistency"), "eventual")
                @Assert(req.getUrl().queryForm.get("metadata.contentType"), "application/json")
                @Assert(req.getUrl().path, "/v1.0/state/statestore/k")
                @Assert(req.getHeader("If-Match"), "my-etag")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.deleteState(
                "statestore",
                "k",
                StateOptions(StateConcurrency.LastWrite, StateConsistency.Eventual),
                "my-etag",
                HashMap<String, String>(
                    ("contentType", "application/json")
                )
            )
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store statestore is not found")
    }

    @TestCase
    func queryState_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .body("""
            {
              "results": [
                {
                  "key": "1",
                  "data": {
                    "person": {
                      "org": "Dev Ops",
                      "id": 1036
                    },
                    "city": "Seattle",
                    "state": "WA"
                  },
                  "etag": "6f54ad94-dfb9-46f0-a371-e42d550adb7d"
                },
                {
                  "key": "4",
                  "data": {
                    "person": {
                      "org": "Dev Ops",
                      "id": 1042
                    },
                    "city": "Spokane",
                    "state": "WA"
                  },
                  "etag": "7415707b-82ce-44d0-bf15-6dc6305af3b1"
                },
                {
                  "key": "10",
                  "data": {
                    "person": {
                      "org": "Dev Ops",
                      "id": 1054
                    },
                    "city": "New York",
                    "state": "NY"
                  },
                  "etag": "26bbba88-9461-48d1-8a35-db07c374e5aa"
                }
              ],
              "token": "3"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.get("metadata.a"), "b")
                @Assert(req.getUrl().path, "/v1.0-alpha1/state/mystore/query")
            }
            .build()

        let result = client.queryState(
            "mystore",
            QueryStateRequest(None, None, None),
            HashMap<String, String>(
                ("a", "b")
            )
        )
        @Assert(result.token, "3")

        let res0 = result.results[0]
        @Assert(res0.key, "1")
        @Assert(res0.etag, "6f54ad94-dfb9-46f0-a371-e42d550adb7d")
        let data0 = res0.data |> QueryStateData.deserialize
        @Assert(data0.person.org, "Dev Ops")
        @Assert(data0.person.id, 1036)
        @Assert(data0.city, "Seattle")
        @Assert(data0.state, "WA")

        let res1 = result.results[1]
        @Assert(res1.key, "4")
        @Assert(res1.etag, "7415707b-82ce-44d0-bf15-6dc6305af3b1")
        let data1 = res1.data |> QueryStateData.deserialize
        @Assert(data1.person.org, "Dev Ops")
        @Assert(data1.person.id, 1042)
        @Assert(data1.city, "Spokane")
        @Assert(data1.state, "WA")

        let res2 = result.results[2]
        @Assert(res2.key, "10")
        @Assert(res2.etag, "26bbba88-9461-48d1-8a35-db07c374e5aa")
        let data2 = res2.data |> QueryStateData.deserialize
        @Assert(data2.person.org, "Dev Ops")
        @Assert(data2.person.id, 1054)
        @Assert(data2.city, "New York")
        @Assert(data2.state, "NY")
    }

    @TestCase
    func queryState_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/state//query")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.queryState(
                "",
                QueryStateRequest(None, None, None)
            )
        )
    }

    @TestCase
    func queryState_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store mystore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/state/mystore/query")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.queryState(
                "mystore",
                QueryStateRequest(None, None, None)
            )
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store mystore is not found")
    }

    @TestCase
    func execStateTransaction_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/mystore/transaction")
            }
            .build()

        client.execStateTransaction(
            "mystore",
            []
        )
    }

    @TestCase
    func execStateTransaction_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state//transaction")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.execStateTransaction(
                "",
                []
            )
        )
    }

    @TestCase
    func execStateTransaction_stateStoreNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
            {
                "errorCode": "ERR_STATE_STORE_NOT_FOUND",
                "message": "state store mystore is not found"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/state/mystore/transaction")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.execStateTransaction(
                "mystore",
                []
            )
        )
        @Assert(e.errorCode, "ERR_STATE_STORE_NOT_FOUND")
        @Assert(e.msg, "state store mystore is not found")
    }
}

private class QueryStateData {
    QueryStateData(
        var person: QueryStatePerson,
        var city: String,
        var state: String
    ) {}
}

extend QueryStateData <: Serializable<QueryStateData> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("person", person))
            .add(field("city", city))
            .add(field("state", state))
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStateData {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStateData( 
            QueryStatePerson.deserialize(dms.get("person")),
            String.deserialize(dms.get("city")),
            String.deserialize(dms.get("state"))
        )
    }
}

private class QueryStatePerson {
    QueryStatePerson(
        var org: String,
        var id: Int
    ) {}
}

extend QueryStatePerson <: Serializable<QueryStatePerson> {
    public func serialize(): DataModel {
        return DataModelStruct()
            .add(field("org", org))
            .add(field("id", id))
    }
    public static func deserialize(
        dm: DataModel
    ): QueryStatePerson {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return QueryStatePerson( 
            String.deserialize(dms.get("org")),
            Int.deserialize(dms.get("id"))
        )
    }
}