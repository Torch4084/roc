//! Regression test for https://github.com/roc-lang/roc/issues/13900.
//!
//! `ask`'s output tag union is implicitly open, so `ask` is a polymorphic
//! constant, and a declaration destructuring it is a destructuring scheme
//! alias. A name it binds whose type is closed (`first : Str`) is hoisted
//! into a compile-time root that evaluates the declaration where it is
//! written, as is the validation of a refutable destructure of it. Both
//! lower under both specialization strategies.
const std = @import("std");
const base = @import("base");
const harness = @import("lower_to_lir_harness.zig");

test "issue 13900: a hoisted name from destructuring a polymorphic constant lowers" {
    for ([_]base.SpecializationStrategy{ .lss, .boxy }) |strategy| {
        try harness.expectLowersToLirWithOptions(
            \\f : {} -> (Str, {}, [A, B])
            \\f = |shared| {
            \\    (first, e) = ask
            \\    (first, shared, e)
            \\}
            \\
            \\ask : (Str, [A, B])
            \\ask = ("hi", A)
            \\
            \\main! = |_args| Ok({})
        , .{ .specialization_strategy = strategy });
    }
}

test "issue 13900: a refutable destructure of a polymorphic constant lowers" {
    for ([_]base.SpecializationStrategy{ .lss, .boxy }) |strategy| {
        try harness.expectLowersToLirWithOptions(
            \\f : {} -> (Str, {})
            \\f = |shared| {
            \\    (A, s) = ask
            \\    (s, shared)
            \\}
            \\
            \\ask : ([A, B], Str)
            \\ask = (A, "hi")
            \\
            \\main! = |_args| Ok({})
        , .{ .specialization_strategy = strategy });
    }
}
