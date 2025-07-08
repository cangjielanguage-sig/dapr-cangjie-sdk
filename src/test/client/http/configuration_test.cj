package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*
import stdx.encoding.url.*

@Test
class ConfigurationTest {
    @TestCase
    func getConfiguration_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.getConfiguration("")    
        )
    }

    @TestCase
    func getConfiguration_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_CONFIGURATION_STORE_NOT_FOUND",
                    "message": "configuration store configstore not found"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.getConfiguration("configstore")    
        )
        @Assert(r.errorCode, "ERR_CONFIGURATION_STORE_NOT_FOUND")
        @Assert(r.msg, "configuration store configstore not found")
    }

    @TestCase
    func getConfiguration_emptyStore() {
        let client = TestDaprHttpClientBuilder()
            .code(204)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore")
            }
            .build()

        let r = client.getConfiguration("configstore")    
        @Assert(r.size, 0)
    }

    @TestCase
    func getConfiguration_all() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "orderId1": {
                        "value": "101",
                        "version": "1"
                    },
                    "orderId2": {
                        "value": "102",
                        "version": "2"
                    }
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore")
            }
            .build()

        let r = client.getConfiguration("configstore")    
        @Assert(r.size, 2)
        @Assert(r["orderId1"].value, "101")
        @Assert(r["orderId1"].version, "1")
        @Assert(r["orderId2"].value, "102")
        @Assert(r["orderId2"].version, "2")
    }

    @TestCase
    func getConfiguration_filtered() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "orderId1": {
                        "value": "101",
                        "version": "1"
                    },
                    "orderId2": {
                        "value": "102",
                        "version": "2"
                    }
                }
            """)
            .request{ req =>
                let keys = req.url.queryForm.getAll("key")
                @Assert(keys.size, 2)
                @Assert(keys.contains("orderId1"))
                @Assert(keys.contains("orderId2"))
                @Assert(req.url.path, "/v1.0/configuration/configstore")
            }
            .build()

        let r = client.getConfiguration("configstore", [
            "orderId1", "orderId2"
        ])    
        @Assert(r.size, 2)
        @Assert(r["orderId1"].value, "101")
        @Assert(r["orderId1"].version, "1")
        @Assert(r["orderId2"].value, "102")
        @Assert(r["orderId2"].version, "2")
    }

    @TestCase
    func subscribeConfiguration_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration//subscribe")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.subscribeConfiguration("")    
        )
    }

    @TestCase
    func subscribeConfiguration_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_CONFIGURATION_STORE_NOT_FOUND",
                    "message": "configuration store configstore not found"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore/subscribe")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.subscribeConfiguration("configstore")    
        )
        @Assert(r.errorCode, "ERR_CONFIGURATION_STORE_NOT_FOUND")
        @Assert(r.msg, "configuration store configstore not found")
    }

    @TestCase
    func subscribeConfiguration_all() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "id": "77ad159c-1d83-4fc9-9afe-df8096474465"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore/subscribe")
            }
            .build()

        let r = client.subscribeConfiguration("configstore")    
        @Assert(r, "77ad159c-1d83-4fc9-9afe-df8096474465")
    }

    @TestCase
    func subscribeConfiguration_filtered() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "id": "6d531d9c-ebbf-4967-85c6-31baac3fb15c"
                }
            """)
            .request{ req =>
                let keys = req.url.queryForm.getAll("key")
                @Assert(keys.size, 2)
                @Assert(keys.contains("orderId1"))
                @Assert(keys.contains("orderId2"))
                @Assert(req.url.path, "/v1.0/configuration/configstore/subscribe")
            }
            .build()

        let r = client.subscribeConfiguration("configstore", [
            "orderId1", "orderId2"
        ])    
        @Assert(r, "6d531d9c-ebbf-4967-85c6-31baac3fb15c")
    }

    @TestCase
    func unsubscribeConfiguration_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration//6d531d9c-ebbf-4967-85c6-31baac3fb15c/unsubscribe")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unsubscribeConfiguration(
                "",
                "6d531d9c-ebbf-4967-85c6-31baac3fb15c"
            )    
        )
    }

    @TestCase
    func unsubscribeConfiguration_emptySubscriptionId() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore//unsubscribe")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.unsubscribeConfiguration(
                "configstore",
                ""
            )    
        )
    }

    @TestCase
    func unsubscribeConfiguration_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_CONFIGURATION_STORE_NOT_FOUND",
                    "message": "configuration store configstore not found"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore/6d531d9c-ebbf-4967-85c6-31baac3fb15c/unsubscribe")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.unsubscribeConfiguration(
                "configstore",
                "6d531d9c-ebbf-4967-85c6-31baac3fb15c"
            )    
        )
        @Assert(r.errorCode, "ERR_CONFIGURATION_STORE_NOT_FOUND")
        @Assert(r.msg, "configuration store configstore not found")
    }

    @TestCase
    func unsubscribeConfiguration_failure() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .json("""
                {
                    "message": "failed to unsubscribe to configuration request 6d531d9c-ebbf-4967-85c6-31baac3fb15c: subscription with id 6d531d9c-ebbf-4967-85c6-31baac3fb15c does not exist"
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore/6d531d9c-ebbf-4967-85c6-31baac3fb15c/unsubscribe")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.unsubscribeConfiguration(
                "configstore",
                "6d531d9c-ebbf-4967-85c6-31baac3fb15c"
            )    
        )
        @Assert(r.errorCode, "")
        @Assert(r.msg, "failed to unsubscribe to configuration request 6d531d9c-ebbf-4967-85c6-31baac3fb15c: subscription with id 6d531d9c-ebbf-4967-85c6-31baac3fb15c does not exist")
    }

    @TestCase
    func unsubscribeConfiguration_success() {
        let client = TestDaprHttpClientBuilder()
            .ok()
            .json("""
                {
                    "ok": true
                }
            """)
            .request{ req =>
                @Assert(req.url.queryForm.isEmpty())
                @Assert(req.url.path, "/v1.0/configuration/configstore/6d531d9c-ebbf-4967-85c6-31baac3fb15c/unsubscribe")
            }
            .build()

        client.unsubscribeConfiguration(
            "configstore",
            "6d531d9c-ebbf-4967-85c6-31baac3fb15c"
        )    
    }
}