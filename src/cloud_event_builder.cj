package dapr_cangjie_sdk

import std.time.*
import serialization.serialization.*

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
        this
    }

    public func eventType(eventType: String) {
        cloudEventType = eventType
        this
    }

    public func source(source: String) {
        cloudEventSource = source
        this
    }

    public func subject(subject: String) {
        cloudEventSubject = subject
        this
    }

    public func id(id: String) {
        cloudEventId = id
        this
    }

    public func time(time: DateTime) {
        cloudEventTime = time
        this
    }

    public func datacontenttype(datacontenttype: String) {
        cloudEventDatacontenttype = datacontenttype
        this
    }

    public func data(data: T) {
        cloudEventData = data
        this
    }

    public func binaryData(binaryData: Array<Byte>) {
        cloudEventBinaryData = binaryData
        this
    }

    public func pubsubname(pubsubname: String) {
        cloudEventPubsubname = pubsubname
        this
    }

    public func topic(topic: String) {
        cloudEventTopic = topic
        this
    }

    public func traceid(traceid: String) {
        cloudEventTraceid = traceid
        this
    }

    public func traceparent(traceparent: String) {
        cloudEventTraceparent = traceparent
        this
    }

    public func tracestate(tracestate: String) {
        cloudEventTracestate = tracestate
        this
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

        CloudEvent<T>(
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