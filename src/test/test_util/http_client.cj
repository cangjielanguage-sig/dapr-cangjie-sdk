package dapr_cangjie_sdk.test.test_util

public func getBodyString(res: HttpResponse): String {
    return StringReader(res.body).readToEnd()
}

public func getBodyAs<T>(res: HttpResponse): T where T <: Serializable<T> {
    return res |> getBodyString |>
        JsonValue.fromStr |>
        DataModel.fromJson |>
        T.deserialize
}