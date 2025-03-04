package dapr_cangjie_sdk.tea.actor

public interface DaprTeaActor {
    prop actor: TeaActor
}

private const DaprTeaActorKey = "daprtea.actor"

extend Tea <: DaprTeaActor {
    public prop actor: TeaActor {
        get() {
            if (let Some(v) <- this.metaData.get(DaprTeaActorKey)) {
                return match (v) {
                    case a: TeaActor => a
                    case _ => throw Exception("invalid tea actor type")
                }
            }
            let a = TeaActor(this, this.daprClient)
            this.metaData[DaprTeaActorKey] = a
            return a
        }
    }

}