package dapr_cangjie_sdk.actor

public class ActorStateManager {
    private var stateChangeTracker = ConcurrentHashMap<String, StateChangeMetadata>()
    internal ActorStateManager(
        private let stateProvider: DaprStateProvider,
        private let actorType: String,
        private let actorId: String
    ) {}

    public func set<T>(stateName: String, value: T): Unit where T <: Serializable<T> {
        set(stateName, value.serialize())
    }

    public func set(stateName: String, value: DataModel): Unit {
        stateChangeTracker[stateName] = StateChangeMetadata.Set(value)
    }

    public func get<T>(stateName: String): T where T <: Serializable<T> {
        return getDataModel(stateName) |> T.deserialize
    }

    public func getDataModel(stateName: String): DataModel {
        let metadata = if (let Some(v) <- stateChangeTracker.get(stateName)) {
            v
        } else {
            let state = stateProvider.load(actorType, actorId, stateName).getOrThrow { =>
                NoneValueException("state '${stateName}' not found")
            }
            stateChangeTracker[stateName] = StateChangeMetadata.Cached(state)
            return state
        }
        return match (metadata) {
            case Cached(v) => v
            case Deleted => throw NoneValueException("state '${stateName}' has been marked as deleted")
            case Set(v) => v
        }
    }

    public func remove(stateName: String): Unit {
        let metadata = if (let Some(v) <- stateChangeTracker.get(stateName)) {
            v
        } else {
            stateProvider.load(actorType, actorId, stateName).getOrThrow { =>
                NoneValueException("state '${stateName}' not found")
            }
            stateChangeTracker[stateName] = StateChangeMetadata.Deleted
            return
        }
        match (metadata) {
            case Cached(v) => ()
            case Deleted => throw NoneValueException("state '${stateName}' has been marked as deleted")
            case Set(v) => ()
        }
        stateChangeTracker[stateName] = StateChangeMetadata.Deleted
    }

    public func contains(stateName: String): Bool {
        let metadata = if (let Some(v) <- stateChangeTracker.get(stateName)) {
            v
        } else {
            return if (let Some(state) <- stateProvider.load(actorType, actorId, stateName)) {
                stateChangeTracker[stateName] = StateChangeMetadata.Cached(state)
                true
            } else {
                false
            }
        }
        return match (metadata) {
            case Cached(v) => true
            case Deleted => false
            case Set(v) => true
        }
    }

    public func clear(): Unit {
        stateChangeTracker = ConcurrentHashMap()
    }

    public func save(): Unit {
        stateProvider.apply(
            actorType, actorId,
            stateChangeTracker |> filter { tuple =>
                return match (tuple[1]) {
                    case Cached(_) => false
                    case _ => true
                }
            } |> map { tuple =>
                return match (tuple[1]) {
                    case Set(v) => ActorStateChange.Upsert(tuple[0], v)
                    case Deleted => ActorStateChange.Delete(tuple[0])
                    case _ => throw Exception("bug")
                }
            } |> collectArray
        )
        flush()
    }
    
    private func flush(): Unit {
        stateChangeTracker.toArray() |> forEach { entry =>
            match (entry[1]) {
                case Deleted => stateChangeTracker.remove(entry[0])
                case Set(v) => stateChangeTracker[entry[0]] = StateChangeMetadata.Cached(v)
                case _ => ()
            }
        }
    }
}

internal enum StateChangeMetadata {
    | Cached(DataModel)
    | Deleted
    | Set(DataModel)
}