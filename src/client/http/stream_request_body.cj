package dapr_cangjie_sdk.client.http

class StreamRequestBody <: RequestBody {
    private let mediaType = MediaType.parse("application/octet-stream")
    private let data: Array<Byte>

    StreamRequestBody(
        inputStream: InputStream
    ) {
        let byteArrayStream = ByteArrayStream()
        let buf = Array<Byte>(4096, repeat: 0)
        while (true) {
            let n = inputStream.read(buf)
            if (n == 0) {
                break
            }
            byteArrayStream.write(buf[..n])
        }

        data = byteArrayStream.readToEnd()
    }

    public func contentType(): Option<MediaType> {
        return mediaType
    }

    public func getContentLength(): Int64 {
        return data.size
    }

    public func writeTo(sink: Sink): Unit {
        sink.write(data)
    }

    public func get(): InputStream {
        let stream = ByteArrayStream()
        stream.write(data)
        return stream
    }

}