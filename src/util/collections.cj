package dapr_cangjie_sdk.util

import std.collection.*

public class EmptyIterator<T> <: Iterator<T> {
    public func next(): Option<T> {
        return None
    }
}

public open class EmptyCollection<T> <: Collection<T> {
    public prop size: Int64 {
        get() {
            return 0
        }
    }

    public func isEmpty(): Bool {
        return true
    }

    public func toArray(): Array<T> {
        return Array<T>()
    }

    public func iterator(): Iterator<T> {
        return EmptyIterator<T>()
    }
}

public class EmptyEquatableCollection<T> <: EmptyCollection<T> & EquatableCollection<T> where T <: Equatable<T> {
    public func contains(_: T): Bool {
        return false
    }
    public func containsAll(element: Collection<T>): Bool {
        return element.isEmpty()
    }
}

public class EmptyMap<K, V> <: Map<K, V> where K <: Equatable<K> {
    public func get(_: K): Option<V> {
        return None
    }

    public func contains(_: K): Bool {
        return false
    }

    public func containsAll(elements: Collection<K>): Bool {
        return elements.isEmpty()
    }

    public func put(_: K, _: V): Option<V> {
        return None
    }

    public func putAll(_: Collection<(K, V)>): Unit {

    }

    public func remove(_: K): Option<V> {
        return None
    }

    public func removeAll(_: Collection<K>): Unit {

    }

    public func removeIf(_: (K, V) -> Bool): Unit {

    }

    public func clear(): Unit {

    }

    public func clone(): Map<K, V> {
        return EmptyMap<K, V>()
    }

    public operator func [](_: K): V {
        throw Exception("not supported")
    }

    public operator func [](_: K, value!: V): Unit {
        let _ = value
        throw Exception("not supported")
    }

    public func keys(): EquatableCollection<K> {
        return EmptyEquatableCollection<K>()
    }

    public func values(): Collection<V> {
        return EmptyCollection<V>()
    }

    public prop size: Int64 {
        get() {
            return 0
        }
    }

    public func isEmpty(): Bool {
        return true
    }

    public func iterator(): Iterator<(K, V)> {
        return EmptyIterator<(K, V)>()
    }
}