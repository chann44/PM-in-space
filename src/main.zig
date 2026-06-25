const rl = @import("raylib");

const Rectangle = struct {
    x: f32,
    y: f32,
    width: f32,
    height: f32,

    pub fn intersecting(self: Rectangle, other: Rectangle) bool {
        return self.x < other.x + other.width and
            self.x + self.width > other.x and
            self.y < other.y + other.height and
            self.y + self.height > other.y;
    }
};

const GameConfig = struct {
    screenWidth: i32,
    screenHeight: i32,
    playerWidth: f32,
    playerHeight: f32,
    playerStartY: f32,
    bulletWidth: f32,
    bulletHeight: f32,
    shieldStartX: f32,
    sheildY: f32,
    sheildWidth: f32,
    sheildHeight: f32,
    sheildSpacing: f32,
    invedorStartx: f32,
    invedorStarty: f32,
    invedorWidth: f32,
    invedorHeight: f32,
    invedorSpacingY: f32,
    invedorSpacingX: f32,
};

const Player = struct {
    position_x: f32,
    position_y: f32,
    width: f32,
    height: f32,
    speed: f32,

    pub fn init(position_x: f32, position_y: f32, width: f32, height: f32) @This() {
        return .{
            .position_x = position_x,
            .position_y = position_y,
            .width = width,
            .height = height,
            .speed = 5.0,
        };
    }

    pub fn update(self: *@This()) void {
        if (rl.isKeyDown(.right)) {
            self.position_x += self.speed;
        }
        if (rl.isKeyDown(.left)) {
            self.position_x -= self.speed;
        }

        if (rl.isKeyDown(.space)) {
            self.position_y -= self.speed;
        }

        if (rl.isKeyDown(.down)) {
            self.position_y += self.speed;
        }

        if (rl.isKeyDown(.up)) {
            self.position_y -= self.speed;
        }
    }

    pub fn draw(self: *@This()) void {
        rl.drawRectangle(
            @intFromFloat(self.position_x),
            @intFromFloat(self.position_y),
            @intFromFloat(self.width),
            @intFromFloat(self.height),
            rl.Color.red,
        );
    }

    pub fn getRect(self: @This()) Rectangle {
        return .{
            .x = self.position_x,
            .y = self.position_y,
            .width = self.width,
            .height = self.height,
        };
    }
};

pub fn main() anyerror!void {
    const screenWidth = 800;
    const screenHeight = 450;

    rl.initWindow(screenWidth, screenHeight, "zvaders");
    defer rl.closeWindow();

    const playerWidth = 50.0;
    const playerHeight = 20.0;

    var player = Player.init(
        @as(f32, screenWidth) / 2 - playerWidth / 2,
        @as(f32, screenHeight) - playerHeight,
        playerWidth,
        playerHeight,
    );

    rl.setTargetFPS(60);

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);
        player.update();
        player.draw();

        rl.drawText("zvaders game is here", 200, 200, 20, rl.Color.green);
        //----------------------------------------------------------------------------------
    }
}
