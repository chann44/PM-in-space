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

        if (self.position_x < 0) {
            self.position_x = 0;
        }

        if (self.position_x + self.width > @as(f32, @floatFromInt(rl.getScreenWidth()))) {
            self.position_x = @as(f32, @floatFromInt(rl.getScreenWidth())) - self.width;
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

const Bullet = struct {
    position_x: f32,
    position_y: f32,
    width: f32,
    height: f32,
    speed: f32,
    isActive: bool,

    pub fn init(position_x: f32, position_y: f32, width: f32, height: f32) @This() {
        return .{
            .position_x = position_x,
            .position_y = position_y,
            .width = width,
            .height = height,
            .speed = 10.0,
            .isActive = false,
        };
    }

    pub fn update(self: *@This()) void {
        if (self.isActive) {
            self.position_y -= self.speed;
            if (self.position_y + self.height < 0) {
                self.isActive = false;
            }
        }
    }

    pub fn draw(self: *@This()) void {
        if (self.isActive) {
            rl.drawRectangle(@intFromFloat(self.position_x), @intFromFloat(self.position_y), @intFromFloat(self.width), @intFromFloat(self.height), rl.Color.white);
        }
    }
};

pub fn main() anyerror!void {
    const screenWidth = 800;
    const screenHeight = 450;

    const maxBullets = 10;
    const bulletWidth = 4.0;
    const bulletHeight = 10.0;

    rl.initWindow(screenWidth, screenHeight, "zvaders");
    defer rl.closeWindow();

    const playerWidth = 50.0;
    const playerHeight = 20.0;

    var player = Player.init(
        @as(f32, screenWidth) / 2 - playerWidth / 2,
        @as(f32, screenHeight) - playerHeight - 4,
        playerWidth,
        playerHeight,
    );

    var bullets: [maxBullets]Bullet = undefined;

    for (&bullets) |*bullet| {
        bullet.* = Bullet.init(0, 0, bulletWidth, bulletHeight);
    }

    rl.setTargetFPS(60);

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);
        player.update();

        if (rl.isKeyPressed(.space)) {
            for (&bullets) |*bullet| {
                if (!bullet.isActive) {
                    bullet.isActive = true;
                    bullet.position_x = player.position_x + player.width / 2 - bullet.width / 2;
                    bullet.position_y = player.position_y;
                    break;
                }
            }
        }

        for (&bullets) |*bullet| {
            bullet.update();
        }

        player.draw();

        for (&bullets) |*bullet| {
            bullet.draw();
        }

        rl.drawText("zvaders game is here", 200, 200, 20, rl.Color.green);
        //----------------------------------------------------------------------------------
    }
}
