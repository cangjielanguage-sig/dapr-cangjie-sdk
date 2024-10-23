package dapr_cangjie_sdk

public class CloudEventBuilder<T> where T <: Serializable<T> & Equatable<T> {
    private var cloudEventSpecversion: String = "1.0"
    private var cloudEventType: ?String = None
    private var cloudEventSource: ?String = None
    private var cloudEventSubject: ?String = None
    private var cloudEventId: ?String = None
    private var cloudEventTime: ?DateTime = None
    private var cloudEventDatacontenttype: ?String = None
    private var cloudEventData: ?T = None
    private var cloudEventBinaryData: ?Array<Byte> = None
    private var cloudEventPubsubname: ?String = None
    private var cloudEventTopic: ?String = None
    private var cloudEventTraceid: ?String = None
    private var cloudEventTraceparent: ?String = None
    private var cloudEventTracestate: ?String = None

    public func specversion(specversion: String) {
        cloudEventSpecversion = specversion
        return this
    }

    public func eventType(eventType: String) {
        cloudEventType = eventType
        return this
    }

    public func source(source: String) {
        cloudEventSource = source
        return this
    }

    public func subject(subject: String) {
        cloudEventSubject = subject
        return this
    }

    public func id(id: String) {
        cloudEventId = id
        return this
    }

    public func time(time: DateTime) {
        cloudEventTime = time
        return this
    }

    public func datacontenttype(datacontenttype: String) {
        cloudEventDatacontenttype = datacontenttype
        return this
    }

    public func data(data: T) {
        cloudEventData = data
        return this
    }

    public func binaryData(binaryData: Array<Byte>) {
        cloudEventBinaryData = binaryData
        return this
    }

    public func pubsubname(pubsubname: String) {
        cloudEventPubsubname = pubsubname
        return this
    }

    public func topic(topic: String) {
        cloudEventTopic = topic
        return this
    }

    public func traceid(traceid: String) {
        cloudEventTraceid = traceid
        return this
    }

    public func traceparent(traceparent: String) {
        cloudEventTraceparent = traceparent
        return this
    }

    public func tracestate(tracestate: String) {
        cloudEventTracestate = tracestate
        return this
    }

    public func build(): CloudEvent<T> {
        if (cloudEventId.isNone()) {
            throw IllegalStateException("missing event id")
        }

        if (cloudEventSource.isNone()) {
            throw IllegalStateException("missing event source")
        }

        if (cloudEventType.isNone()) {
            throw IllegalStateException("missing event type")
        }

        return CloudEvent<T>(
            cloudEventSpecversion,
            cloudEventType.getOrThrow(),
            cloudEventSource.getOrThrow(),
            cloudEventSubject,
            cloudEventId.getOrThrow(),
            cloudEventTime,
            cloudEventDatacontenttype,
            cloudEventData,
            cloudEventBinaryData,
            cloudEventPubsubname,
            cloudEventTopic,
            cloudEventTraceid,
            cloudEventTraceparent,
            cloudEventTracestate
        )
    }
}