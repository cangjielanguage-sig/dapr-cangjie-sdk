package dapr_cangjie_sdk.client

public class Job {
    /**
     * Job
     * At least one of schedule or dueTime must be provided, but they can also be provided together.
     *
     * @param name The name of the job.
     * @param data The value of the job.
     * @param schedule An optional schedule at which the job is to be run. See https://docs.dapr.io/reference/api/jobs_api/#schedule.
     * @param dueTime An optional time at which the job should be active, or the “one shot” time, if other scheduling type fields are not provided. Accepts a “point in time” string in the format of RFC3339, Go duration string (calculated from creation time), or non-repeating ISO8601.
     * @param repeats An optional number of times in which the job should be triggered. If not set, the job runs indefinitely or until expiration.
     * @param ttl An optional time to live or expiration of the job. Accepts a “point in time” string in the format of RFC3339, Go duration string (calculated from job creation time), or non-repeating ISO8601.
     */
    public Job(
        public var name: String,
        public var data: DataModel,
        public var schedule!: ?String = None,
        public var dueTime!: ?String = None,
        public var repeats!: ?UInt32 = None,
        public var ttl!: ?String = None
    ) {}
}

extend Job <: Serializable<Job> {
    public func serialize(): DataModel {
        // name 不需要序列化
        let s = DataModelStruct()
            .add(Field("data", data))
        ifSome(schedule) { v =>
            s.add(field("schedule", v))
        }
        ifSome(dueTime) { v =>
            s.add(field("dueTime", v))
        }
        ifSome(repeats) { v =>
            s.add(field("repeats", v))
        }
        ifSome(ttl) { v =>
            s.add(field("ttl", ttl))
        }
        return s
    }
    public static func deserialize(
        dm: DataModel
    ): Job {
        let dms = match(dm) {
            case d: DataModelStruct => d
            case _ => throw Exception("this data is not DataModelStruct")
        }
        return Job( 
            String.deserialize(dms.get("name")),
            dms.get("data"),
            schedule: Option<String>.deserialize(dms.get("schedule")),
            dueTime: Option<String>.deserialize(dms.get("dueTime")),
            repeats: Option<UInt32>.deserialize(dms.get("repeats")),
            ttl: Option<String>.deserialize(dms.get("ttl"))
        )
    }
}