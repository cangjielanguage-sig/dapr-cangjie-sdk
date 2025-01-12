package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class ActorTimer {
    public ActorTimer(
        public var dueTime: ?String,
        public var period: ?String,
        public var ttl: ?String,
        public var data: DataModel,
        public var callback: ?String
    ) {}
}