package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*
import stdx.encoding.url.*

@Test
class LockTest {
    @TestCase
    func lock_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.lock("", "test_id", "test_owner", 1)    
        )
    }

    @TestCase
    func lock_emptyResourceId() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.lock("lockstore", "", "test_owner", 1)    
        )
    }

    @TestCase
    func lock_emptyLockOwner() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.lock("lockstore", "test_id", "", 1)    
        )
    }

    @TestCase
    func lock_invalidExpricyInSeconds() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.lock("lockstore", "test_id", "test_owner", -1)    
        )

        @AssertThrows[IllegalArgumentException](
            client.lock("lockstore", "test_id", "test_owner", 0)    
        )
    }

    @TestCase
    func lock_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_LOCK_STORE_NOT_FOUND",
                    "message": "lock store lockstore not found"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.lock("lockstore", "test_id", "test_owner", 114)
        )
        @Assert(r.errorCode, "ERR_LOCK_STORE_NOT_FOUND")
        @Assert(r.msg, "lock store lockstore not found")
    }

    @TestCase
    func lock_success() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "success": true
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        @Assert(client.lock("lockstore", "test_id", "test_owner", 114))
    }

    @TestCase
    func lock_failure() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "success": false
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/lock/lockstore")
            }
            .build()

        @Assert(client.lock("lockstore", "test_id", "test_owner", 114), false)
    }

    @TestCase
    func unlock_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unlock("", "test_id", "test_owner")    
        )
    }

    @TestCase
    func unlock_emptyResourceId() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unlock("lockstore", "", "test_owner")    
        )
    }

    @TestCase
    func unlock_emptyLockOwner() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unlock("lockstore", "test_id", "")
        )
    }

    @TestCase
    func unlock_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_LOCK_STORE_NOT_FOUND",
                    "message": "lock store lockstore not found"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.unlock("lockstore", "test_id", "test_owner")
        )
        @Assert(r.errorCode, "ERR_LOCK_STORE_NOT_FOUND")
        @Assert(r.msg, "lock store lockstore not found")
    }

    @TestCase
    func unlock_success() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "status": 0
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @Assert(
            match (client.unlock("lockstore", "test_id", "test_owner")) {
                case Success => true
                case _ => false
            }
        )
    }

    @TestCase
    func unlock_lockDoesNotExist() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "status": 1
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @Assert(
            match (client.unlock("lockstore", "test_id", "test_owner")) {
                case LockDoesNotExist => true
                case _ => false
            }
        )
    }

    @TestCase
    func unlock_lockbelongsToOthers() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "status": 2
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @Assert(
            match (client.unlock("lockstore", "test_id", "test_owner")) {
                case LockBelongsToOthers => true
                case _ => false
            }
        )
    }

    @TestCase
    func unlock_internalError() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .json("""
                {
                    "status": 3
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0-alpha1/unlock/lockstore")
            }
            .build()

        @Assert(
            match (client.unlock("lockstore", "test_id", "test_owner")) {
                case InternalError => true
                case _ => false
            }
        )
    }
}