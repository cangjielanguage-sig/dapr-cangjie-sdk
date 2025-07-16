package dapr_cangjie_sdk.client
import std.unicode.UnicodeStringExtension

public class HttpRequestBody {
    public HttpRequestBody(
        public let data: Array<Byte>
    ) {}

    public static func from(data: Array<Byte>): HttpRequestBody {
        return HttpRequestBody(data)
    }

    public static func from(str: String): HttpRequestBody {
        return HttpRequestBody(str.toArray())
    }

    public static func fromJson<T>(
        value: Serializable<T>
    ): HttpRequestBody where T <: Serializable<T> {
        return from(value.serialize().toJson().toString())
    }
}

public enum HttpMethod <: ToString & Parsable<HttpMethod> {
    | Get
    | Post
    | Put
    | Delete
    | Options
    | Head
    | Connect
    | Trace
    | Patch

    public func toString(): String {
        return match (this) {
            case Get => "GET"
            case Post => "POST"
            case Put => "PUT"
            case Delete => "DELETE"
            case Options => "OPTIONS"
            case Head => "HEAD"
            case Connect => "CONNECT"
            case Trace => "TRACE"
            case Patch => "PATCH"
        }
    }

    public static func parse(value: String): HttpMethod {
        return tryParse(value).getOrThrow { =>
            IllegalArgumentException("invalid http method '${value}'")
        }
    }

    public static func tryParse(value: String): Option<HttpMethod> {
        return match (value.toAsciiUpper()) {
            case "GET" => Get
            case "POST" => Post
            case "PUT" => Put
            case "DELETE" => Delete
            case "OPTIONS" => Options
            case "HEAD" => Head
            case "CONNECT" => Connect
            case "TRACE" => Trace
            case "PATCH" => Patch
            case _ => None
        }
    }
}

public class HttpRequest {
    public HttpRequest(
        public var method!: HttpMethod,
        public var url!: URL = URL(scheme: "", hostName: "", path: ""),
        public var headers!: HttpHeaders = HttpHeaders(),
        public var body!: ?HttpRequestBody = None
    ) {}

}