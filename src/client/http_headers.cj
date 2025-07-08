package dapr_cangjie_sdk.client

public class HttpHeaders <: Iterable<(String, Collection<String>)> {
    private let headers: HashMap<String, ArrayList<String>>

    public HttpHeaders() {
        this.headers = HashMap()
    }
    
    public init(headers: Iterable<(String, Collection<String>)>) {
        this.headers = headers |> map { entry =>
            (entry[0], entry[1] |> collectArrayList)
        } |> collectHashMap
    }

    public func add(name: String, values: Collection<String>): Unit {
        let lowerName = name.toAsciiLower()
        if (let Some(oldValues) <- headers.get(lowerName)) {
            oldValues.add(all: values)
        } else {
            headers.add(lowerName, ArrayList(values))
        }
    }

    public func add(name: String, values: Array<String>): Unit {
        add(name, values)
    }

    public func remove(name: String): Unit {
        headers.remove(name.toAsciiLower())
    }

    public func get(name: String): Array<String> {
        return if (let Some(values) <- headers.get(name.toAsciiLower())) {
            values |> collectArray
        } else {
            []
        }
    }

    public func getFirst(name: String): ?String {
        let values = get(name)
        return if (values.size > 0) {
            values[0]
        } else {
            None
        }
    }

    public override func iterator(): Iterator<(String, Collection<String>)> {
        return headers |> map { entry =>
            (entry[0], entry[1] |> collectArrayList)
        }
    }
}