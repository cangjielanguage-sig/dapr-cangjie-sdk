package dapr_cangjie_sdk.tea.subscription

public interface DaprTeaSubscription {
    prop topic: TopicBuilder
    prop subscriptions: Subscriptions
}

private const DaprTeaSubscriptionsKey = "daprtea.subscriptions"

extend Tea <: DaprTeaSubscription {
    public prop topic: TopicBuilder {
        get() {
            return TopicBuilder(this)
        }
    }
    public prop subscriptions: Subscriptions {
        get() {
            if (let Some(v) <- this.metaData.get(DaprTeaSubscriptionsKey)) {
                return match (v) {
                    case s: Subscriptions => s
                    case _ => throw Exception("invalid subscriptions type")
                }
            }
            let s = Subscriptions(this)
            this.metaData[DaprTeaSubscriptionsKey] = s
            return s
        }
    }

}
