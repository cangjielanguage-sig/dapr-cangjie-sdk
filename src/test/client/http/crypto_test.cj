package dapr_cangjie_sdk.test.client.http

import std.unittest.testmacro.*
import std.io.*

@Test
class CryptoTest {
    @TestCase
    func encrypt_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto//encrypt")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.encrypt(
                "", toStream(), "key",
                EncryptOptions(
                    RSA_OAEP_256,
                    None,
                    None,
                    None
                )
            )    
        )
    }

    @TestCase
    func encrypt_emptyKeyName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/encrypt")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.encrypt(
                "cryptostore", toStream(), "",
                EncryptOptions(
                    RSA_OAEP_256,
                    None,
                    None,
                    None
                )
            )    
        )
    }
    
    @TestCase
    func encrypt_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_CRYPTO_PROVIDER_NOT_FOUND",
                    "message": "crypto provider cryptostore not found"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/encrypt")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.encrypt(
                "cryptostore", toStream(), "key",
                EncryptOptions(
                    RSA_OAEP_256,
                    None,
                    None,
                    None
                )
            )
        )
        @Assert(r.errorCode, "ERR_CRYPTO_PROVIDER_NOT_FOUND")
        @Assert(r.msg, "crypto provider cryptostore not found")
    }
    
    @TestCase
    func encrypt_success() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .body("hello world")
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/encrypt")
                @Assert(req.getHeader("dapr-key-name"), "key")
                @Assert(req.getHeader("dapr-key-wrap-algorithm"), "RSA-OAEP-256")
                @Assert(
                    req.getHeader("dapr-omit-decryption-key-name"),
                    "true"
                )
                @Assert(
                    req.getHeader("dapr-decryption-key-name"),
                    "name"
                )
                @Assert(
                    req.getHeader("dapr-data-encryption-cipher"),
                    "aes-gcm"
                )
            }
            .build()

        client.encrypt(
            "cryptostore", toStream(""), "key",
            EncryptOptions(
                RSA_OAEP_256,
                AES_GCM,
                true,
                "name"
            )
        )
    }

    @TestCase
    func decrypt_emptyStoreName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto//decrypt")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.decrypt("", toStream(), "key")
        )
    }

    @TestCase
    func decrypt_emptyKeyName() {
        let client = TestDaprHttpClientBuilder()
            .code(500)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/decrypt")
            }
            .build()

        @AssertThrows[IllegalArgumentException](
            client.decrypt("cryptostore", toStream(), "")
        )
    }
    
    @TestCase
    func decrypt_storeNotFound() {
        let client = TestDaprHttpClientBuilder()
            .code(400)
            .json("""
                {
                    "errorCode": "ERR_CRYPTO_PROVIDER_NOT_FOUND",
                    "message": "crypto provider cryptostore not found"
                }
            """)
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/decrypt")
            }
            .build()

        let r = @AssertThrows[DaprException](
            client.decrypt("cryptostore", toStream(), "key")
        )
        @Assert(r.errorCode, "ERR_CRYPTO_PROVIDER_NOT_FOUND")
        @Assert(r.msg, "crypto provider cryptostore not found")
    }
    
    @TestCase
    func decrypt_success() {
        let client = TestDaprHttpClientBuilder()
            .code(200)
            .body("hello world")
            .request{ req =>
                @Assert(req.getUrl().queryForm.isEmpty())
                @Assert(req.getUrl().path, "/v1.0-alpha1/crypto/cryptostore/decrypt")
                @Assert(req.getHeader("dapr-key-name"), "key")
            }
            .build()

        client.decrypt("cryptostore", toStream(""), "key")
    }
}

func toStream(str: String): InputStream {
    toStream(str.toArray())
}

func toStream(arr: Array<Byte>): InputStream {
    let stream = ByteArrayStream()
    stream.write(arr)
    stream
}