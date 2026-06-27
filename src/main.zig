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

    pub fn getRect(self: @This()) Rectangle {
        return .{
            .x = self.position_x,
            .y = self.position_y,
            .width = self.width,
            .height = self.height,
        };
    }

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

const Invador = struct {
    position_x: f32,
    position_y: f32,
    width: f32,
    height: f32,
    isActive: bool,
    speed: f32,

    pub fn getRect(self: @This()) Rectangle {
        return .{
            .x = self.position_x,
            .y = self.position_y,
            .width = self.width,
            .height = self.height,
        };
    }

    pub fn init(position_x: f32, position_y: f32, width: f32, height: f32) @This() {
        return .{
            .position_x = position_x,
            .position_y = position_y,
            .width = width,
            .height = height,
            .isActive = true,
            .speed = 5.0,
        };
    }

    pub fn draw(self: *@This()) void {
        if (self.isActive) {
            rl.drawRectangle(@intFromFloat(self.position_x), @intFromFloat(self.position_y), @intFromFloat(self.width), @intFromFloat(self.height), rl.Color.green);
        }
    }

    pub fn update(self: *@This(), dx: f32, dy: f32) void {
        self.position_x += dx;
        self.position_y += dy;
    }
};

const EnemyBullet = struct {
    position_x: f32,
    position_y: f32,
    width: f32,
    height: f32,
    speed: f32,
    isActive: bool,

    pub fn getRect(self: @This()) Rectangle {
        return .{
            .x = self.position_x,
            .y = self.position_y,
            .width = self.width,
            .height = self.height,
        };
    }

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

    pub fn update(self: *@This(), screenHeight: i32) void {
        if (self.isActive) {
            self.position_y += self.speed;
            if (self.position_y + self.height > @as(f32, @floatFromInt(screenHeight))) {
                self.isActive = false;
            }
        }
    }

    pub fn draw(self: *@This()) void {
        if (self.isActive) {
            rl.drawRectangle(@intFromFloat(self.position_x), @intFromFloat(self.position_y), @intFromFloat(self.width), @intFromFloat(self.height), rl.Color.yellow);
        }
    }
};

pub fn main() anyerror!void {
    const screenWidth = 1000;
    const screenHeight = 600;

    const maxBullets = 10;
    const bulletWidth = 4.0;
    const bulletHeight = 10.0;

    const playerWidth = 50.0;
    const playerHeight = 20.0;

    const invadorWidth = 40.0;
    const invadorHeight = 30.0;
    const invadorSpacingX = 60.0;
    const invadorSpacingY = 40.0;
    const invadorStartX = 100.0;
    const invadorStartY = 50.0;
    const invedorrows = 5;
    const invedorcolumns = 11;
    const inveadorDropDistance = 10.0;

    const invedorSpeed = 10.0;
    const invedorMoveDelay = 30;
    var invedorDirection: f32 = 1.0;
    var invedorMoveTimer: i32 = 0;

    const maxEnemyBullets = 20;
    const enemyBulletWidth = 4.0;
    const enemyBulletHeight = 10.0;

    const enemyShootDelay = 60;
    const enemyShootChance = 5;
    var enemyShootTimer: i32 = 0;

    var gameOver: bool = false;

    var enemyBullets: [maxEnemyBullets]EnemyBullet = undefined;
    for (&enemyBullets) |*bullet| {
        bullet.* = EnemyBullet.init(0, 0, enemyBulletWidth, enemyBulletHeight);
    }

    var score: i32 = 0;

    rl.initWindow(screenWidth, screenHeight, "zvaders");
    defer rl.closeWindow();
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

    var invadors: [invedorrows][invedorcolumns]Invador = undefined;

    for (&invadors, 0..) |*row, rowIndex| {
        for (row, 0..) |*invador, columnIndex| {
            const x = invadorStartX + @as(f32, @floatFromInt(columnIndex)) * invadorSpacingX;
            const y = invadorStartY + @as(f32, @floatFromInt(rowIndex)) * invadorSpacingY;
            invador.* = Invador.init(x, y, invadorWidth, invadorHeight);
        }
    }

    while (!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.black);
        if (gameOver) {
            rl.drawText("Game Over", 200, 200, 20, rl.Color.red);
            const scoreText = rl.textFormat("Score: %d", .{score});
            rl.drawText(scoreText, 200, 200 + 20, 20, rl.Color.red);
            rl.drawText("Press R to restart", 200, 200 + 40, 20, rl.Color.red);
            if (rl.isKeyPressed(.r)) {
                gameOver = false;
                score = 0;
                invedorMoveTimer = 0;
                enemyShootTimer = 0;
                for (&enemyBullets) |*bullet| {
                    bullet.isActive = false;
                }
                for (&bullets) |*bullet| {
                    bullet.isActive = false;
                }
                for (&invadors) |*row| {
                    for (row) |*invador| {
                        invador.isActive = true;
                    }
                }
                player.position_x = @as(f32, @floatFromInt(rl.getScreenWidth())) / 2 - playerWidth / 2;
                player.position_y = @as(f32, @floatFromInt(rl.getScreenHeight())) - playerHeight - 4;
            }
            continue;
        }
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

        for (&invadors) |*row| {
            for (row) |*invador| {
                invador.draw();
            }
        }

        for (&bullets) |*bullet| {
            bullet.draw();
        }

        for (&bullets) |*bullet| {
            if (bullet.isActive) {
                for (&invadors) |*row| {
                    for (row) |*invador| {
                        if (invador.isActive) {
                            if (bullet.getRect().intersecting(invador.getRect())) {
                                bullet.isActive = false;
                                invador.isActive = false;
                                score += 10;
                                break;
                            }
                        }
                    }
                }
            }
        }

        for (&enemyBullets) |*bullet| {
            bullet.update(screenHeight);
            if (bullet.isActive) {
                if (bullet.getRect().intersecting(player.getRect())) {
                    gameOver = true;
                    break;
                }
            }
        }

        enemyShootTimer += 1;

        if (enemyShootTimer >= enemyShootDelay) {
            enemyShootTimer = 0;

            for (&invadors) |*row| {
                for (row) |*invador| {
                    if (invador.isActive and rl.getRandomValue(0, 100) < enemyShootChance) {
                        for (&enemyBullets) |*bullet| {
                            if (!bullet.isActive) {
                                bullet.isActive = true;
                                bullet.position_x = invador.position_x + invador.width / 2 - bullet.width / 2;
                                bullet.position_y = invador.position_y;
                                break;
                            }
                        }
                        break;
                    }
                }
            }
        }

        invedorMoveTimer += 1;

        if (invedorMoveTimer >= invedorMoveDelay) {
            invedorMoveTimer = 0;

            var hitEdge = false;
            for (&invadors) |*row| {
                for (row) |*invador| {
                    const next_x = invador.position_x + (invedorDirection * invedorSpeed);
                    if (next_x < 0 or next_x + invadorWidth > @as(f32, @floatFromInt(rl.getScreenWidth()))) {
                        hitEdge = true;
                        break;
                    }

                    // invador.update(invedorDirection * invedorSpeed, 0);
                }
                if (hitEdge) {
                    break;
                }
            }

            if (hitEdge) {
                invedorDirection *= -1.0;
                for (&invadors) |*row| {
                    for (row) |*invador| {
                        invador.update(0, inveadorDropDistance);
                    }
                }
            } else {
                for (&invadors) |*row| {
                    for (row) |*invador| {
                        invador.update(invedorDirection * invedorSpeed, 0);
                    }
                }
            }
        }

        for (&enemyBullets) |*bullet| {
            bullet.draw();
        }

        const scoreText = rl.textFormat("Score: %d", .{score});
        rl.drawText(scoreText, 20, screenHeight - 20, 20, rl.Color.green);
    }
}
