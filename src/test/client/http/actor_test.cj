package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class ActorTest {
    @TestCase
    func invokeActor_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/method/shoot")
            }
            .build()

        client.invokeActor(
            "stormtrooper", "50", "shoot",
            Request.builder().post(
                RealRequestBody.create(
                    MediaType.parse("application/json"),
                    "{}".toArray()
                )
            ).build()
        )
    }

    @TestCase
    func invokeActor_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/method/shoot")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.invokeActor(
                "", "50", "shoot",
                Request.builder().post(
                    RealRequestBody.create(
                        MediaType.parse("application/json"),
                        "{}".toArray()
                    )
                ).build()
            )
        )
    }

    @TestCase
    func invokeActor_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//method/shoot")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.invokeActor(
                "stormtrooper", "", "shoot",
                Request.builder().post(
                    RealRequestBody.create(
                        MediaType.parse("application/json"),
                        "{}".toArray()
                    )
                ).build()
            )
        )
    }

    @TestCase
    func invokeActor_emptyMethod() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/method/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.invokeActor(
                "stormtrooper", "50", "",
                Request.builder().post(
                    RealRequestBody.create(
                        MediaType.parse("application/json"),
                        "{}".toArray()
                    )
                ).build()
            )
        )
    }

    @TestCase
    func invokeActor_runtimeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "ERR_ACTOR_RUNTIME_NOT_FOUND",
                "message": "the state store is not configured to use the actor runtime. Have you set the - name: actorStateStore value: \\"true\\" in your state component file?"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/method/shoot")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.invokeActor(
            "stormtrooper", "50", "shoot",
            Request.builder().post(
                RealRequestBody.create(
                    MediaType.parse("application/json"),
                    "{}".toArray()
                )
            ).build()
        )
        )
        @Assert(e.errorCode, "ERR_ACTOR_RUNTIME_NOT_FOUND")
        @Assert(e.msg, "the state store is not configured to use the actor runtime. Have you set the - name: actorStateStore value: \"true\" in your state component file?")
    }

    @TestCase
    func saveActorStateTransactionally_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state")
            }
            .build()

        client.saveActorStateTransactionally(
            "stormtrooper", "50",
            [
                ActorStateOperation(
                    "upsert", ActorStateOperationRequest(
                        "key1",
                        "myData".serialize(),
                        HashMap([(metadataKeyTtlInSeconds, "3600")])
                    )
                )
            ]
        )
    }

    @TestCase
    func saveActorStateTransactionally_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/state")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.saveActorStateTransactionally(
                "", "50",
                [
                    ActorStateOperation(
                        "upsert", ActorStateOperationRequest(
                            "key1",
                            "myData".serialize(),
                            HashMap([(metadataKeyTtlInSeconds, "3600")])
                        )
                    )
                ]
            )
        )
    }

    @TestCase
    func saveActorStateTransactionally_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//state")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.saveActorStateTransactionally(
                "stormtrooper", "",
                [
                    ActorStateOperation(
                        "upsert", ActorStateOperationRequest(
                            "key1",
                            "myData".serialize(),
                            HashMap([(metadataKeyTtlInSeconds, "3600")])
                        )
                    )
                ]
            )
        )
    }

    @TestCase
    func saveActorStateTransactionally_actorInstanceMissing() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_INSTANCE_MISSING",
                    "message": "actor instance is missing"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.saveActorStateTransactionally(
                "stormtrooper", "50",
                [
                    ActorStateOperation(
                        "upsert", ActorStateOperationRequest(
                            "key1",
                            "myData".serialize(),
                            HashMap([(metadataKeyTtlInSeconds, "3600")])
                        )
                    )
                ]
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_INSTANCE_MISSING")
        @Assert(e.msg, "actor instance is missing")
    }

    @TestCase
    func getActorState_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state/key1")
            }
            .build()

        client.getActorState(
            "stormtrooper", "50", "key1"
        )
    }

    @TestCase
    func getActorState_jsonResponse() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("\"state\"")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state/key1")
            }
            .build()

        let dm = client.getActorState(
            "stormtrooper", "50", "key1"
        )
        @Assert(String.deserialize(dm), "state")
    }

    @TestCase
    func getActorState_emptyResponse() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state/key1")
            }
            .build()

        let dm = client.getActorState(
            "stormtrooper", "50", "key1"
        )
        @Assert(Option<String>.deserialize(dm).isNone())
    }

    @TestCase
    func getActorState_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/state/key1")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorState(
                "", "50", "key1"
            )
        )
    }

    @TestCase
    func getActorState_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//state/key1")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorState(
                "stormtrooper", "", "key1"
            )
        )
    }

    @TestCase
    func getActorState_emptyKey() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .json("{}")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorState(
                "stormtrooper", "50", ""
            )
        )
    }

    @TestCase
    func getActorState_actorInstanceMissing() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_INSTANCE_MISSING",
                    "message": "actor instance is missing"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/state/key1")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.getActorState(
                "stormtrooper", "50", "key1"
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_INSTANCE_MISSING")
        @Assert(e.msg, "actor instance is missing")
    }

    @TestCase
    func registerActorReminder_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        client.registerActorReminder(
            "stormtrooper", "50", "checkRebels",
            ActorReminder(
                "1m",
                "20s",
                None,
                "someData".serialize()
            )
        )
    }

    @TestCase
    func registerActorReminder_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorReminder(
                "", "50", "checkRebels",
                ActorReminder(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize()
                )
            )
        )
    }

    @TestCase
    func registerActorReminder_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorReminder(
                "stormtrooper", "", "checkRebels",
                ActorReminder(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize()
                )
            )
        )
    }

    @TestCase
    func registerActorReminder_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorReminder(
                "stormtrooper", "50", "",
                ActorReminder(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize()
                )
            )
        )
    }

    @TestCase
    func registerActorReminder_actorInstanceMissing() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_INSTANCE_MISSING",
                    "message": "actor instance is missing"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.registerActorReminder(
                "stormtrooper", "50", "checkRebels",
                ActorReminder(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize()
                )
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_INSTANCE_MISSING")
        @Assert(e.msg, "actor instance is missing")
    }

    @TestCase
    func getActorReminder_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "dueTime": "1m",
                    "period": "20s",
                    "data": "someData"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        let r = client.getActorReminder(
            "stormtrooper", "50", "checkRebels",
        ).getOrThrow()
        @Assert(r.dueTime, "1m")
        @Assert(r.period, "20s")
        @Assert(r.ttl.isNone())
        @Assert(String.deserialize(r.data), "someData")
    }

    @TestCase
    func getActorReminder_emptyResponse() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("null")
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        let r = client.getActorReminder(
            "stormtrooper", "50", "checkRebels",
        )
        @Assert(r.isNone())
    }   

    @TestCase
    func getActorReminder_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorReminder(
                "", "50", "checkRebels",
            )
        )
    }  

    @TestCase
    func getActorReminder_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorReminder(
                "stormtrooper", "", "checkRebels",
            )
        )
    }

    @TestCase
    func getActorReminder_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getActorReminder(
                "stormtrooper", "50", "",
            )
        )
    }

    @TestCase
    func getActorReminder_actorReminderNonHosted() {
        let client = TestDaprHttpClientBuilder()
            .code(403)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_REMINDER_NON_HOSTED",
                    "message": "operations on actor reminders are only possible on hosted actor types"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.getActorReminder(
                "stormtrooper", "50", "checkRebels",
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_REMINDER_NON_HOSTED")
        @Assert(e.msg, "operations on actor reminders are only possible on hosted actor types")
    }

    @TestCase
    func unregisterActorReminder_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        client.unregisterActorReminder(
            "stormtrooper", "50", "checkRebels",
        )
    }

    @TestCase
    func unregisterActorReminder_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorReminder(
                "", "50", "checkRebels",
            )
        )
    }  

    @TestCase
    func unregisterActorReminder_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//reminders/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorReminder(
                "stormtrooper", "", "checkRebels",
            )
        )
    }

    @TestCase
    func unregisterActorReminder_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorReminder(
                "stormtrooper", "50", "",
            )
        )
    }

    @TestCase
    func unregisterActorReminder_actorReminderNonHosted() {
        let client = TestDaprHttpClientBuilder()
            .code(403)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_REMINDER_NON_HOSTED",
                    "message": "operations on actor reminders are only possible on hosted actor types"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/reminders/checkRebels")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.unregisterActorReminder(
                "stormtrooper", "50", "checkRebels",
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_REMINDER_NON_HOSTED")
        @Assert(e.msg, "operations on actor reminders are only possible on hosted actor types")
    }

    @TestCase
    func registerActorTimer_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/checkRebels")
            }
            .build()

        client.registerActorTimer(
            "stormtrooper", "50", "checkRebels",
            ActorTimer(
                "1m",
                "20s",
                None,
                "someData".serialize(),
                "myEventHandler"
            )
        )
    }

    @TestCase
    func registerActorTimer_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/timers/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorTimer(
                "", "50", "checkRebels",
                ActorTimer(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize(),
                    "myEventHandler"
                )
            )
        )
    }

    @TestCase
    func registerActorTimer_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//timers/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorTimer(
                "stormtrooper", "", "checkRebels",
                ActorTimer(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize(),
                    "myEventHandler"
                )
            )
        )
    }

    @TestCase
    func registerActorTimer_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.registerActorTimer(
                "stormtrooper", "50", "",
                ActorTimer(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize(),
                    "myEventHandler"
                )
            )
        )
    }

    @TestCase
    func registerActorTimer_actorCreate() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_TIMER_CREATE",
                    "message": "error creating actor timer: can't create timer for actor stormtrooper||50: actor not activated"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/checkRebels")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.registerActorTimer(
                "stormtrooper", "50", "checkRebels",
                ActorTimer(
                    "1m",
                    "20s",
                    None,
                    "someData".serialize(),
                    "myEventHandler"
                )
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_TIMER_CREATE")
        @Assert(e.msg, "error creating actor timer: can't create timer for actor stormtrooper||50: actor not activated")
    }

    @TestCase
    func unregisterActorTimer_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/checkRebels")
            }
            .build()

        client.unregisterActorTimer(
            "stormtrooper", "50", "checkRebels"
        )
    }

    @TestCase
    func unregisterActorTimer_emptyActorType() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors//50/timers/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorTimer(
                "", "50", "checkRebels"
            )
        )
    }  

    @TestCase
    func unregisterActorTimer_emptyActorId() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper//timers/checkRebels")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorTimer(
                "stormtrooper", "", "checkRebels"
            )
        )
    }

    @TestCase
    func unregisterActorTimer_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unregisterActorTimer(
                "stormtrooper", "50", ""
            )
        )
    }

    @TestCase
    func unregisterActorTimer_ActorTimerNonHosted() {
        let client = TestDaprHttpClientBuilder()
            .code(403)
            .json("""
                {
                    "errorCode": "ERR_ACTOR_TIMER",
                    "message": "foo bar"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0/actors/stormtrooper/50/timers/checkRebels")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.unregisterActorTimer(
                "stormtrooper", "50", "checkRebels"
            )
        )
        @Assert(e.errorCode, "ERR_ACTOR_TIMER")
        @Assert(e.msg, "foo bar")
    }
}