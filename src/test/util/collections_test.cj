package dapr_cangjie_sdk.test.util

import std.unittest.*
import std.unittest.testmacro.*

import dapr_cangjie_sdk.util.*

@Test
class TestEmptyIterator {
    @TestCase
    func next_returnNone() {
        @Assert(EmptyIterator<Object>().next().isNone())
    }
}

@Test
class TestEmptyCollection {
    @TestCase
    func size_return0() {
        let x = EmptyCollection<Object>()
        println(x.size)
        @Assert(EmptyCollection<Object>().size, 0)
    }

    @TestCase
    func isEmpty_returnTrue() {
        @Assert(EmptyCollection<Object>().isEmpty())
    }

    @TestCase
    func toArray_returnEmptyArray() {
        @Assert(EmptyCollection<Object>().toArray().isEmpty())
    }

    @TestCase
    func iterator_returnEmptyIterator() {
        @Assert(EmptyCollection<Object>().iterator().next().isNone())
    }
}

@Test
class TestEmptyEquatableCollection {
    @TestCase
    func contains_returnFalse() {
        @Assert(EmptyEquatableCollection<Bool>().contains(true), false)
        @Assert(EmptyEquatableCollection<Bool>().contains(false), false)
    }
    
    @TestCase
    func containsAll_returnFalse() {
        @Assert(EmptyEquatableCollection<Bool>().containsAll([false]), false)
        @Assert(EmptyEquatableCollection<Bool>().containsAll([true]), false)
        @Assert(EmptyEquatableCollection<Bool>().containsAll([true, false]), false)
    }

    @TestCase
    func containsAll_returnTrue() {
        @Assert(EmptyEquatableCollection<Bool>().containsAll([]), true)
    }
}

@Test
class TestEmptyMap {
    let unit = { => }()
    @TestCase
    func get_returnNone() {
        @Assert(EmptyMap<Bool, Object>().get(true).isNone())
        @Assert(EmptyMap<Bool, Object>().get(false).isNone())
    }

    @TestCase
    func contains_returnFalse() {
        @Assert(EmptyMap<Bool, Object>().contains(true), false)
        @Assert(EmptyMap<Bool, Object>().contains(false), false)
    }
    
    @TestCase
    func containsAll_returnFalse() {
        @Assert(EmptyMap<Bool, Object>().containsAll([false]), false)
        @Assert(EmptyMap<Bool, Object>().containsAll([true]), false)
        @Assert(EmptyMap<Bool, Object>().containsAll([true, false]), false)
    }

    @TestCase
    func containsAll_returnTrue() {
        @Assert(EmptyMap<Bool, Object>().containsAll([]), true)
    }

    @TestCase
    func put_returnNone() {
        @Assert(EmptyMap<Bool, Object>().put(true, this).isNone())
    }

    @TestCase
    func putAll_returnUnit() {
        @Assert(EmptyMap<Bool, Object>().putAll([]), unit)
    }

    @TestCase
    func remove_returnNone() {
        @Assert(EmptyMap<Bool, Object>().remove(true).isNone())
    }

    @TestCase
    func removeAll_returnUnit() {
        @Assert(EmptyMap<Bool, Object>().removeAll([false]), unit)
    }

    @TestCase
    func removeIf_returnUnit() {
        @Assert(EmptyMap<Bool, Object>().removeIf { _, _ => true }, unit)
    }

    @TestCase
    func clear_returnUnit() {
        @Assert(EmptyMap<Bool, Object>().clear(), unit)
    }

    @TestCase
    func clone_returnEmptyMap() {
        @Assert(EmptyMap<Bool, Object>().clone().isEmpty())
    }

    @TestCase
    func operatorGet_throwException() {
        @AssertThrows[Exception]({
            EmptyMap<Bool, Object>()[true]
        })
    }

    @TestCase
    func operatorSet_throwException() {
        @AssertThrows[Exception]({
            EmptyMap<Bool, Object>()[true] = this
        })
    }

    @TestCase
    func keys_returnEmptyCollection() {
        @Assert(EmptyMap<Bool, Object>().keys().isEmpty())
    }

    @TestCase
    func values_returnEmptyCollection() {
        @Assert(EmptyMap<Bool, Object>().values().isEmpty())
    }

    @TestCase
    func size_return0() {
        @Assert(EmptyMap<Bool, Object>().size, 0)
    }

    @TestCase
    func isEmpty_returnTrue() {
        @Assert(EmptyMap<Bool, Object>().isEmpty())
    }

    @TestCase
    func iterator_returnEmptyIterator() {
        @Assert(EmptyMap<Bool, Object>().iterator().next().isNone())
    }
}