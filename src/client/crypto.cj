package dapr_cangjie_sdk.client

import hongtools.macros.*

public enum KeyWrapAlgorithm <: ToString {
    | A256KW
    | A128CBC
    | A192CBC
    | A256CBC
    | RSA_OAEP_256

    public func toString(): String {
        return match (this) {
            case A256KW => "A256KW"
            case A128CBC => "A128CBC"
            case A192CBC => "A192CBC"
            case A256CBC => "A256CBC"
            case RSA_OAEP_256 => "RSA-OAEP-256"
        }
    }
}

public enum DataEncryptionCipher <: ToString {
    | AES_GCM
    | CHACHA20_POLY1305

    public func toString(): String {
        return match (this) {
            case AES_GCM => "aes-gcm"
            case CHACHA20_POLY1305 => "chacha20-poly1305"
        }
    }
}

public class EncryptOptions {
    public EncryptOptions(
        public var keyWrapAlgorithm: KeyWrapAlgorithm,
        public var dataEncryptionCipher: Option<DataEncryptionCipher>,
        public var omitDecryptionKeyName: Option<Bool>,
        public var decryptionKeyName: Option<String>
    ) {}
}