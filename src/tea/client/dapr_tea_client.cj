package dapr_cangjie_sdk.tea.client

public interface DaprTeaClient {
    mut prop daprClient: DaprClient
}

private const DaprTeaClientKey = "daprtea.client"

extend Tea <: DaprTeaClient {
    public mut prop daprClient: DaprClient {
        get() {
            if (let Some(v) <- this.metaData.get(DaprTeaClientKey)) {
                return match (v) {
                    case c: DaprClient => c
                    case _ => throw Exception("invalid tea client type")
                }
            } else {
                throw Exception("please set daprClient before use it")
            }
        }
        set(v) {
            this.metaData.add(DaprTeaClientKey, v)
        }
    }

}