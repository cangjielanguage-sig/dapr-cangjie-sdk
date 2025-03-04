package dapr_cangjie_sdk.util

private let random = Random()

private let hexChars = "0123456789abcdef".toArray()
private let hexVarChars = "89ab".toArray()

public func randomUUID(): String {
    let r = StringBuilder()

    for (_ in 0..16) {
        r.appendFromUtf8(hexChars[random.nextInt64(16)])
    }
    r.appendFromUtf8(b'-')
    for (_ in 0..4) {
        r.appendFromUtf8(hexChars[random.nextInt64(16)])
    }
    r.appendFromUtf8(b'-', b'4')
    for (_ in 0..3) {
        r.appendFromUtf8(hexChars[random.nextInt64(16)])
    }
    r.appendFromUtf8(hexVarChars[random.nextInt64(4)])
    for (_ in 0..3) {
        r.appendFromUtf8(hexChars[random.nextInt64(16)])
    }
    r.appendFromUtf8(b'-')
    for (_ in 0..12) {
        r.appendFromUtf8(hexChars[random.nextInt64(16)])
    }
    
    return r.toString()
}