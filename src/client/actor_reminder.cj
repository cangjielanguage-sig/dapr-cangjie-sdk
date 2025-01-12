package dapr_cangjie_sdk.client

import hongtools.macros.*

@HTSerializable
public class ActorReminder {
    public ActorReminder(
        public var dueTime: ?String,
        public var period: ?String,
        public var ttl: ?String,
        public var data: DataModel
    ) {}
}