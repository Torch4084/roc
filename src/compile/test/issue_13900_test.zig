//! Regression test for https://github.com/roc-lang/roc/issues/13900.
//!
//! A method of a nominal type destructures a top-level tuple constant whose
//! list holds a tag of the type's nested `Msg` alias, wrapped in another
//! nominal type. The program checks and lowers to LIR under both
//! specialization strategies.
const std = @import("std");
const base = @import("base");
const harness = @import("lower_to_lir_harness.zig");

test "issue 13900: a method destructuring a top-level tuple of a nominal and a list of tags lowers" {
    for ([_]base.SpecializationStrategy{ .lss, .boxy }) |strategy| {
        try harness.expectLowersToLirWithOptions(
            \\Effect(m) := [Log(m)]
            \\
            \\Quote := { quote : Str }.{
            \\    Msg : [
            \\        Another,
            \\        ServerReturned(Str),
            \\    ]
            \\
            \\    update_page : Quote, Quote.Msg, {} -> (Quote, {}, List(Effect(Quote.Msg)))
            \\    update_page = |model, msg, shared|
            \\        match msg {
            \\            Another => {
            \\                (first, effects) = ask
            \\                (first, shared, effects)
            \\            }
            \\            _ => (model, shared, [])
            \\        }
            \\}
            \\
            \\ask : (Quote, List(Effect(Quote.Msg)))
            \\ask = (Quote.{ quote: "hi" }, [Log(Another)])
            \\
            \\main! = |_args| Ok({})
        , .{ .specialization_strategy = strategy });
    }
}
