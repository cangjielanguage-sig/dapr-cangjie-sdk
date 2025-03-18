package dapr_cangjie_sdk

/**
 * A cloud event in Dapr.
 * @param <T> The type of the payload.
 */
public class CloudEvent<T>
    <: Serializable<CloudEvent<T>> & Equatable<CloudEvent<T>> & ToString
    where T <: Serializable<T> & Equatable<T> {
    public CloudEvent(
        public var specversion: String,
        public var eventType: String,
        public var source: String,
        public var subject: ?String,
        public var id: String,
        public var time: ?DateTime,
        public var datacontenttype: ?String,
        public var data: ?T,
        public var binaryData: ?Array<Byte>,
        public var pubsubname: ?String,
        public var topic: ?String,
        public var traceid: ?String,
        public var traceparent: ?String,
        public var tracestate: ?String
    ) {}
    public func serialize(): DataModel {
        let dms = DataModelStruct()
        dms.add(field<String>("specversion", specversion))
            .add(field<String>("type", eventType))
            .add(field<String>("source", source))
            .add(field<String>("id", id))
        if (subject.isSome()) {
            dms.add(field<String>("subject", subject.getOrThrow()))
        }
        if (time.isSome()) {
            dms.add(field<String>("time",
                time.getOrThrow().format(DateTimeFormat.RFC3339)))
        }
        if (datacontenttype.isSome()) {
            dms.add(field<String>("datacontenttype", datacontenttype.getOrThrow()))
        }
        if (data.isSome()) {
            dms.add(field<T>("data", data.getOrThrow()))
        }
        if (binaryData.isSome()) {
            dms.add(field<String>("data_base64",
                toBase64String(binaryData.getOrThrow())))
        }
        if (pubsubname.isSome()) {
            dms.add(field<String>("pubsubname", pubsubname.getOrThrow()))
        }
        if (topic.isSome()) {
            dms.add(field<String>("topic", topic.getOrThrow()))
        }
        if (traceid.isSome()) {
            dms.add(field<String>("traceid", traceid.getOrThrow()))
        }
        if (traceparent.isSome()) {
            dms.add(field<String>("traceparent", traceparent.getOrThrow()))
        }
        if (tracestate.isSome()) {
            dms.add(field<String>("tracestate", tracestate.getOrThrow()))
        }
        dms
    }
    public static func deserialize(dm: DataModel): CloudEvent<T> {
        let dms = match (dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        CloudEvent<T>(
            String.deserialize(dms.get("specversion")),
            String.deserialize(dms.get("type")),
            String.deserialize(dms.get("source")),
            try { String.deserialize(dms.get("subject")) } catch (_) { None },
            String.deserialize(dms.get("id")),
            try {
                DateTime.parse(String.deserialize(
                    dms.get("time")
                ),
                DateTimeFormat.RFC3339)
            } catch (_) { None },
            try {
                String.deserialize(dms.get("datacontenttype"))
            } catch (_) { None },
            try {
                T.deserialize(dms.get("data"))
            } catch (_) { None },
            try {
                fromBase64String(
                    String.deserialize(dms.get("data_base64"))
                )
            } catch (_) { None },
            try {
                String.deserialize(dms.get("pubsubname"))
            } catch (_) { None },
            try {
                String.deserialize(dms.get("topic"))
            } catch (_) { None },
            try {
                String.deserialize(dms.get("traceid"))
            } catch (_) { None },
            try {
                String.deserialize(dms.get("traceparent"))
            } catch (_) { None },
            try {
                String.deserialize(dms.get("tracestate"))
            } catch (_) { None }
        )
    }

    public operator func ==(o: CloudEvent<T>): Bool {
        specversion == o.specversion &&
        eventType == o.eventType &&
        source == o.source &&
        subject == o.subject &&
        id == o.id &&
        time == o.time &&
        datacontenttype == o.datacontenttype &&
        data == o.data &&
        pubsubname == o.pubsubname &&
        topic == o.topic &&
        traceid == o.traceid &&
        traceparent == o.traceparent &&
        tracestate == o.tracestate
    }

    public operator func !=(o: CloudEvent<T>): Bool {
        !(this == o)
    }

    public func toString(): String {
        this.serialize().toJson().toJsonString()
    }
}

/**
 * Checks if the data model is a CloudEvent.
 *
 * @return true if the data is a CloudEvent.
 */
public func isCloudEvent(e: DataModel): Bool {
    let dms = match (e) {
        case d: DataModelStruct => d
        case _ => return false
    }
    try {
        return String.deserialize(dms.get("id")) != "" &&
            String.deserialize(dms.get("source")) != "" &&
            String.deserialize(dms.get("specversion")) != "" &&
            String.deserialize(dms.get("type")) != ""
    } catch (_) {
        return false
    }
}