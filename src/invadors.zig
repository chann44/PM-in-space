pub const TestModule = struct {
    a: i32,
    b: i32,

    pub fn init(a: i32, b: i32) @This() {
        return .{
            .a = a,
            .b = b,
        };
    }
};
