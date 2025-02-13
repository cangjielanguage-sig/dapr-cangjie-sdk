package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*

@Test
class JobTest {
    @TestCase
    func scheduleJob_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)   
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/job_a")
            }
            .build()

        client.scheduleJob(Job(
            "job_a",
            "".serialize(),
            schedule: "@every 1m"
        ))
    }

    @TestCase
    func scheduleJob_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.scheduleJob(Job(
                "",
                "".serialize(),
                schedule: "@every 1m"
            ))
        )
    }

    @TestCase
    func scheduleJob_noScheduler() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "SCHEDULER_SCHEDULE_JOB",
                "message": "failed to schedule job due to: no scheduler client initialized"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/job_a")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.scheduleJob(Job(
                "job_a",
                "".serialize(),
                schedule: "@every 1m"
            ))
        )
        @Assert(e.errorCode, "SCHEDULER_SCHEDULE_JOB")
        @Assert(e.msg, "failed to schedule job due to: no scheduler client initialized")
    }

    @TestCase
    func getJob_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .ok()   
            .body("""
            {
                "name": "jobforjabba",
                "schedule": "@every 1m",
                "repeats": 5,
                "data": 123
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/jobforjabba")
            }
            .build()

        let job = client.getJob("jobforjabba")
        @Assert(job.name, "jobforjabba")
        @Assert(job.schedule, "@every 1m")
        @Assert(job.repeats, 5)
        @Assert(job.data |> Int.deserialize, 123)
        @Assert(job.ttl.isNone())
    }

    @TestCase
    func getJob_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .ok()   
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getJob("")
        )
    }

    @TestCase
    func getJob_noScheduler() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "SCHEDULER_SCHEDULE_JOB",
                "message": "failed to schedule job due to: no scheduler client initialized"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/job_a")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.getJob("job_a")
        )
        @Assert(e.errorCode, "SCHEDULER_SCHEDULE_JOB")
        @Assert(e.msg, "failed to schedule job due to: no scheduler client initialized")
    }

    @TestCase
    func deleteJob_validRequest() {
        let client = TestDaprHttpClientBuilder()
            .code(204)   
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/jobforjabba")
            }
            .build()

        client.deleteJob("jobforjabba")
    }

    @TestCase
    func deleteJob_emptyName() {
        let client = TestDaprHttpClientBuilder()
            .code(204)   
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.deleteJob("")
        )
    }

    @TestCase
    func deleteJob_noScheduler() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
            {
                "errorCode": "SCHEDULER_SCHEDULE_JOB",
                "message": "failed to schedule job due to: no scheduler client initialized"
            }
            """)
            .request{ req =>
                @Assert(req.getUrl().path, "/v1.0-alpha1/jobs/job_a")
            }
            .build()

        let e = @AssertThrows[DaprException](
            client.deleteJob("job_a")
        )
        @Assert(e.errorCode, "SCHEDULER_SCHEDULE_JOB")
        @Assert(e.msg, "failed to schedule job due to: no scheduler client initialized")
    }
}