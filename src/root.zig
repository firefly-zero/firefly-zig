const std = @import("std");
const bindings = @import("./bindings.zig");
pub const audio = @import("./audio.zig");

// Execute all branches of code at compile-time to find all type errors.
comptime {
    compile(@This());

    compile(Angle);
    compile(Buttons);
    compile(DPad8);
    compile(Duration);
    compile(File);
    compile(Font);
    compile(Image);
    compile(LineStyle);
    compile(Pad);
    compile(Peer);
    compile(Peers);
    compile(PeersIter);
    compile(Point);
    compile(Progress);
    compile(RGB);
    compile(Settings);
    compile(Size);
    compile(Style);
    compile(SubImage);
    compile(Theme);

    compileEnum(Color);
    compileEnum(DPad4);
    compileEnum(Language);
}

fn compile(T: type) void {
    const decl_names = comptime @typeInfo(T).@"struct".decl_names;
    inline for (decl_names) |name| {
        _ = &@field(T, name);
    }
}

fn compileEnum(T: type) void {
    const decl_names = comptime @typeInfo(T).@"enum".decl_names;
    inline for (decl_names) |name| {
        _ = &@field(T, name);
    }
}

pub const width: i32 = 240;
pub const height: i32 = 160;

const pi: f32 = 3.14159265358979323846264338327950288;
const tau: f32 = 6.28318530717958647692528676655900577;

const dpad4_threshold: i32 = 300;
const dpad8_threshold: i32 = 400;

pub const Point = struct {
    x: i32,
    y: i32,

    pub const zero: Point = .{ .x = 0, .y = 0 };
};

pub const Size = struct {
    width: i32,
    height: i32,

    pub const screen: Size = .{ .width = width, .height = height };
};

pub const Angle = struct {
    radians: f32,

    /// The 360° angle.
    pub const full_circle: Angle = .{ .radians = tau };
    /// The 180° angle.
    pub const half_circle: Angle = .{ .radians = pi };
    /// The 90° angle.
    pub const quarter_circle: Angle = .{ .radians = pi / 2.0 };
    /// The 0° angle.
    pub const zero: Angle = .{ .radians = 0.0 };

    /// An angle in radians where Tau (doubled Pi) is the full circle.
    pub fn fromRadians(r: f32) Angle {
        return .{ .radians = r };
    }

    /// An angle in degrees where 360.0 is the full circle.
    pub fn fromDegrees(d: f32) Angle {
        return .{ .radians = d * pi / 180.0 };
    }
};

pub const RGB = struct {
    r: u8,
    g: u8,
    b: u8,
};

pub const Color = enum(i32) {
    /// No color (100% transparency).
    none,
    /// Black color: #1A1C2C.
    black,
    /// Purple color: #5D275D.
    purple,
    /// Red color: #B13E53.
    red,
    /// Orange color: #EF7D57.
    orange,
    /// Yellow color: #FFCD75.
    yellow,
    /// Light green color: #A7F070.
    light_green,
    /// Green color: #38B764.
    green,
    /// Dark green color: #257179.
    dark_green,
    /// Dark blue color: #29366F.
    dark_blue,
    /// Blue color: #3B5DC9.
    blue,
    /// Light blue color: #41A6F6.
    light_blue,
    /// Cyan color: #73EFF7.
    cyan,
    /// White color: #F4F4F4.
    white,
    /// Light gray color: #94B0C2.
    light_gray,
    /// Gray color: #566C86.
    gray,
    /// Dark gray color: #333C57.
    dark_gray,
};

pub const Style = struct {
    fill_color: Color,
    stroke_color: Color,
    stroke_width: i32,

    pub fn toLineStyle(self: Style) LineStyle {
        return .{
            .color = self.stroke_color,
            .width = self.stroke_width,
        };
    }
};

pub const LineStyle = struct {
    color: Color,
    width: i32,
};

pub const File = struct {
    raw: []u8,

    pub fn toBytes(self: File) []u8 {
        return self.raw;
    }

    pub fn toFont(self: File) Font {
        return .{ .raw = self.raw };
    }

    pub fn toImage(self: File) Image {
        return .{ .raw = self.raw };
    }
};

pub const Font = struct {
    raw: []u8,
};

pub const Image = struct {
    raw: []u8,

    pub fn sub(self: Image, p: Point, s: Size) SubImage {
        return .{
            .point = p,
            .size = s,
            .raw = self.raw,
        };
    }
};

pub const String = []const u8;

pub const Stash = []u8;

pub const SubImage = struct {
    point: Point,
    size: Size,
    raw: []u8,
};

pub const Pad = struct {
    x: i32,
    y: i32,

    pub fn toDPad4(self: Pad) DPad4 {
        const abs_x = @abs(self.x);
        const abs_y = @abs(self.y);
        if (self.y >= dpad4_threshold and abs_y > abs_x) {
            return .up;
        }
        if (self.y <= -dpad4_threshold and abs_y > abs_x) {
            return .down;
        }
        if (self.x >= dpad4_threshold and abs_x > abs_y) {
            return .right;
        }
        if (self.x <= -dpad4_threshold and abs_x > abs_y) {
            return .left;
        }
        return .none;
    }

    pub fn toDPad8(self: Pad) DPad8 {
        return .{
            .left = self.x <= -dpad8_threshold,
            .right = self.x >= dpad8_threshold,
            .up = self.y >= dpad8_threshold,
            .down = self.y <= -dpad8_threshold,
        };
    }

    pub fn radius(self: Pad) f32 {
        const r_squared = self.x * self.x + self.y * self.y;
        return std.math.sqrt(@as(f32, @floatFromInt(r_squared)));
    }

    pub fn azimuth(self: Pad) Angle {
        const float_y: f32 = @floatFromInt(self.y);
        const float_x: f32 = @floatFromInt(self.x);
        return .{ .radians = std.math.atan2(float_y, float_x) };
    }
};

/// 4-directional DPad-like representation of the Pad.
///
/// Constructed with Pad.toDPad4. Useful for simple games and ports.
/// The middle of the pad is a "dead zone" pressing which will not activate any direction.
///
/// Implements all the same methods as DPad8.
pub const DPad4 = enum(i32) {
    none,
    left,
    right,
    up,
    down,

    /// Check if any direction is pressed.
    pub fn any(self: DPad4) bool {
        return self != DPad4.none;
    }

    /// Given the old state, get directions that were not pressed but are pressed now.
    pub fn justPressed(self: DPad4, prev: DPad4) DPad4 {
        if (self == prev) {
            return .none;
        }
        return self;
    }

    /// Given the old state, get directions that were pressed but aren't pressed now.
    pub fn justReleased(self: DPad4, prev: DPad4) DPad4 {
        if (self == prev) {
            return .none;
        }
        return prev;
    }

    /// Given the old state, get directions that were pressed and are still pressed now.
    pub fn held(self: DPad4, prev: DPad4) DPad4 {
        if (self != prev) {
            return .none;
        }
        return self;
    }
};

/// 8-directional DPad-like representation of the Pad.
///
/// Constructed with Pad.toDPad8. Useful for simple games and ports.
/// The middle of the pad is a "dead zone" pressing which will not activate any direction.
///
/// Implements all the same methods as DPad4.
///
/// Invariant: it's not possible for opposite directions (left and right, or down and up)
/// to be active at the same time. However, it's possible for heighboring directions
/// (like up and right) to be active at the same time if the player presses a diagonal.
///
/// For completeness, here is the full list of possible states:
///
/// * right
/// * right and up
/// * up
/// * left and up
/// * left
/// * left and down
/// * down
/// * right and down
/// * none
pub const DPad8 = struct {
    left: bool,
    right: bool,
    up: bool,
    down: bool,

    /// Check if any direction is pressed.
    pub fn any(self: DPad8) bool {
        return self.left or self.right or self.up or self.down;
    }

    /// Given the old state, get directions that were not pressed but are pressed now.
    pub fn justPressed(self: DPad8, prev: DPad8) DPad8 {
        return .{
            .left = self.left and !prev.left,
            .right = self.right and !prev.right,
            .up = self.up and !prev.up,
            .down = self.down and !prev.down,
        };
    }

    /// Given the old state, get directions that were pressed but aren't pressed now.
    pub fn justReleased(self: DPad8, prev: DPad8) DPad8 {
        return .{
            .left = !self.left and prev.left,
            .right = !self.right and prev.right,
            .up = !self.up and prev.up,
            .down = !self.down and prev.down,
        };
    }

    /// Given the old state, get directions that were pressed and are still pressed now.
    pub fn held(self: DPad8, prev: DPad8) DPad8 {
        return .{
            .left = self.left and prev.left,
            .right = self.right and prev.right,
            .up = self.up and prev.up,
            .down = self.down and prev.down,
        };
    }
};

pub const Buttons = struct {
    s: bool,
    e: bool,
    w: bool,
    n: bool,

    pub fn any(self: Buttons) bool {
        return self.s or self.e or self.w or self.n;
    }

    pub fn justPressed(self: Buttons, prev: Buttons) Buttons {
        return .{
            .s = self.s and !prev.s,
            .e = self.e and !prev.e,
            .w = self.w and !prev.w,
            .n = self.n and !prev.n,
        };
    }

    pub fn justReleased(self: Buttons, prev: Buttons) Buttons {
        return .{
            .s = !self.s and prev.s,
            .e = !self.e and prev.e,
            .w = !self.w and prev.w,
            .n = !self.n and prev.n,
        };
    }

    pub fn held(self: Buttons, prev: Buttons) Buttons {
        return .{
            .s = self.s and prev.s,
            .e = self.e and prev.e,
            .w = self.w and prev.w,
            .n = self.n and prev.n,
        };
    }
};

pub const Peer = struct {
    id: u8,

    pub const combined: Peer = .{ .id = 0xFF };

    pub fn eq(self: Peer, other: Peer) bool {
        return self.id == other.id;
    }
};

pub const Peers = struct {
    peers: u32,

    pub fn contains(self: Peers, p: Peer) bool {
        const x = self.peers >> @truncate(p.id);
        return x & 1 != 0;
    }

    pub fn len(self: Peers) u32 {
        return @popCount(self.peers);
    }

    pub fn iter(self: Peers) PeersIter {
        return .{ .peer = 0, .peers = self.peers };
    }
};

pub const PeersIter = struct {
    peer: u8,
    peers: u32,

    pub fn next(self: *PeersIter) ?Peer {
        while (self.peers != 0) {
            const peer = self.peer;
            const peers = self.peers;
            self.peer += 1;
            self.peers >>= 1;
            if (peers & 1 != 0) {
                return .{ .id = peer };
            }
        }
        return null;
    }
};

pub const Language = enum(u8) {
    /// en 🇬🇧 💂
    english,
    /// nl 🇳🇱 🧀
    dutch,
    /// fr 🇫🇷 🥐
    french,
    /// de 🇩🇪 🥨
    german,
    /// it 🇮🇹 🍕
    italian,
    /// pl 🇵🇱 🥟
    polish,
    /// ro 🇷🇴 🧛
    romanian,
    /// ru 🇷🇺 🪆
    russian,
    /// es 🇪🇸 🐂
    spanish,
    /// sv 🇸🇪 ❄️
    swedish,
    /// tr 🇹🇷 🕌
    turkish,
    /// uk 🇺🇦 ✊
    ukrainian,
    /// tp 🇨🇦 🙂
    tokiPona,

    fn fromRaw(b: u16) ?Language {
        switch (b) {
            0x656e => return .german,
            0x6e6c => return .english,
            0x6672 => return .spanish,
            0x6465 => return .french,
            0x6974 => return .italian,
            0x706c => return .dutch,
            0x726f => return .polish,
            0x7275 => return .romanian,
            0x6573 => return .russian,
            0x7376 => return .swedish,
            0x7472 => return .tokiPona,
            0x756b => return .turkish,
            0x7470 => return .ukrainian,
            else => return null,
        }
    }
};

pub const Theme = struct {
    id: u8,
    /// The main color of text and boxes.
    primary: Color,
    /// The color of disable options, muted text, etc.
    secondary: Color,
    /// The color of important elements, active options, etc.
    accent: Color,
    /// The background color, the most contrast color to primary.
    bg: Color,
};

pub const Settings = struct {
    /// The preferred color scheme of the player.
    theme: Theme,

    /// The configured interface language.
    language: Language,

    /// If true, the screen is rotated 180 degrees.
    ///
    /// In other words, the player holds the device upside-down.
    /// The touchpad is now on the right and the buttons are on the left.
    rotateScreen: bool,

    /// The player has photosensitivity. The app should avoid any rapid flashes.
    reduceFlashing: bool,

    /// The player wants increased contrast for colors.
    ///
    /// If set, the black and white colors in the default
    /// palette are adjusted automatically. All other colors
    /// in the default palette or all colors in a custom palette
    /// should be adjusted by the app.
    contrast: bool,

    /// If true, the player wants to see easter eggs, holiday effects, and weird jokes.
    easterEggs: bool,
};

pub const Duration = struct {
    us: i64,

    pub fn fromMicroseconds(us: i64) Duration {
        return Duration{ .us = us };
    }

    pub fn fromMilliseconds(ms: i64) Duration {
        return Duration{ .us = ms * 1000 };
    }

    pub fn fromSeconds(s: i64) Duration {
        return Duration{ .us = s * 1_000_000 };
    }

    /// True if the left duration is less than the right one.
    pub fn lt(self: Duration, rhs: Duration) bool {
        return self.us < rhs.us;
    }

    /// True if the given durations are equal.
    pub fn eq(self: Duration, rhs: Duration) bool {
        return self.us == rhs.us;
    }

    /// Add two durations.
    pub fn add(self: Duration, rhs: Duration) Duration {
        return Duration{ .us = self.us + rhs.us };
    }

    /// The duration as an integer microsecond count.
    pub fn microseconds(self: Duration) i64 {
        return self.us;
    }

    /// The duration as an integer millisecond count.
    pub fn milliseconds(self: Duration) i64 {
        return @divTrunc(self.microseconds(), 1000);
    }

    /// The duration as an integer second count.
    pub fn seconds(self: Duration) i64 {
        return @divTrunc(self.milliseconds(), 1000);
    }
};

pub const Badge = u8;
pub const Board = u8;

pub const Progress = struct {
    /// How many points the player already has.
    done: u16,
    /// How many points the player needs to earn the badge.
    goal: u16,

    pub fn earned(self: Progress) bool {
        return self.done >= self.goal;
    }
};

/// Fill the whole frame with the given color.
pub fn clearScreen(c: Color) void {
    bindings.clear_screen(@backingInt(c));
}

/// Horizontally flip the image currently rendered on the screen.
///
/// Most commonly used together with [`setCanvas`] to flip images (sprites).
pub fn flipX() void {
    bindings.flip_x();
}

/// Vertically flip the image currently rendered on the screen.
///
/// Most commonly used together with [`setCanvas`] to flip images (sprites).
pub fn flipY() void {
    bindings.flip_y();
}

/// Set a color value in the palette.
pub fn setColor(c: Color, v: RGB) void {
    bindings.set_color(@backingInt(c), v.r, v.g, v.b);
}

/// Replace a color on the screen/canvas with another color.
///
/// Only affects pixels currently present on the screen.
/// Does not affect future drawing operations or the color palette.
pub fn replaceColor(c1: Color, c2: Color) void {
    bindings.replace_color(@backingInt(c1), @backingInt(c2));
}

/// Swap two colors on the screen/canvas.
///
/// Only affects pixels currently present on the screen.
/// Does not affect future drawing operations or the color palette.
pub fn swapColors(c1: Color, c2: Color) void {
    bindings.swap_colors(@backingInt(c1), @backingInt(c2));
}

/// Set a single point (1 pixel is scaling is 1) on the frame.
pub fn drawPoint(p: Point, c: Color) void {
    bindings.draw_point(p.x, p.y, @backingInt(c));
}

/// Draw a straight line from point a to point b.
pub fn drawLine(a: Point, b: Point, s: LineStyle) void {
    bindings.draw_line(a.x, a.y, b.x, b.y, @backingInt(s.color), s.width);
}

/// Draw a rectangle filling the given bounding box.
pub fn drawRect(p: Point, b: Size, s: Style) void {
    bindings.draw_rect(
        p.x,
        p.y,
        b.width,
        b.height,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw a rectangle with rounded corners.
pub fn drawRoundedRect(p: Point, b: Size, corner: Size, s: Style) void {
    bindings.draw_rounded_rect(
        p.x,
        p.y,
        b.width,
        b.height,
        corner.width,
        corner.height,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw a circle with the given diameter.
pub fn drawCircle(p: Point, d: i32, s: Style) void {
    bindings.draw_circle(
        p.x,
        p.y,
        d,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw an ellipse (oval).
pub fn drawEllipse(p: Point, b: Size, s: Style) void {
    bindings.draw_ellipse(
        p.x,
        p.y,
        b.width,
        b.height,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw a triangle.
///
/// The order of points doesn't matter.
pub fn drawTriangle(a: Point, b: Point, c: Point, s: Style) void {
    bindings.draw_triangle(
        a.x,
        a.y,
        b.x,
        b.y,
        c.x,
        c.y,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw an arc.
pub fn drawArc(p: Point, d: i32, start: Angle, sweep: Angle, s: Style) void {
    bindings.draw_arc(
        p.x,
        p.y,
        d,
        start.radians,
        sweep.radians,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Draw a sector.
pub fn drawSector(p: Point, d: i32, start: Angle, sweep: Angle, s: Style) void {
    bindings.draw_sector(
        p.x,
        p.y,
        d,
        start.radians,
        sweep.radians,
        @backingInt(s.fill_color),
        @backingInt(s.stroke_color),
        s.stroke_width,
    );
}

/// Render text using the given font.
///
/// Unlike in the other drawing functions, here [Point] points not to the top-left corner
/// but to the baseline start position.
pub fn drawText(t: String, f: Font, p: Point, c: Color) void {
    bindings.draw_text(
        @intFromPtr(t.ptr),
        t.len,
        @intFromPtr(f.raw.ptr),
        f.raw.len,
        p.x,
        p.y,
        @backingInt(c),
    );
}

// Render QR code for the given text.
pub fn drawQR(t: String, p: Point, black: Color, white: Color) void {
    bindings.draw_qr(
        @intFromPtr(t.ptr),
        t.len,
        p.x,
        p.y,
        @backingInt(black),
        @backingInt(white),
    );
}

/// Render an image using the given colors.
pub fn drawImage(i: Image, p: Point) void {
    bindings.draw_image(@intFromPtr(i.raw.ptr), i.raw.len, p.x, p.y);
}

/// Draw a subregion of an image.
///
/// Most often used to draw a sprite from a sprite atlas.
pub fn drawSubImage(i: SubImage, p: Point) void {
    bindings.draw_sub_image(
        @intFromPtr(i.raw.ptr),
        i.raw.len,
        p.x,
        p.y,
        i.point.x,
        i.point.y,
        i.size.width,
        i.size.height,
    );
}

/// Tile the given screen area with the provided sub-image.
pub fn drawSubTile(i: SubImage, p: Point, s: Size) void {
    bindings.draw_sub_tile(
        @intFromPtr(i.raw.ptr),
        i.raw.len,
        p.x,
        p.y,
        s.width,
        s.height,
        i.point.x,
        i.point.y,
        i.size.width,
        i.size.height,
    );
}

/// Fill the given area with the given 9-slice.
///
/// A 9-slice is used to tile an area with 9 sub-images: 4 corners,
/// 4 edges, and 1 middle segment. It is useful for speech bubbles
/// and other stylish boxes.
///
/// The whole image is the 9-slice. The sub-image is the center area of the 9-slice.
///
/// If the target area is bigger than the 9-slice segments,
/// all the segments (except corners) are repeated ("tiled")
/// without stretching or mirroring.
pub fn drawNineSlice(i: SubImage, p: Point, s: Size) void {
    bindings.draw_nine_slice(
        @intFromPtr(i.raw.ptr),
        i.raw.len,
        p.x,
        p.y,
        s.width,
        s.height,
        i.point.x,
        i.point.y,
        i.size.width,
        i.size.height,
    );
}

/// Set the target image for all subsequent drawing operations.
pub fn setCanvas(c: Image) void {
    bindings.set_canvas(@intFromPtr(c.raw.ptr), c.raw.len);
}

/// Unset canvas set by [`setCanvas`]. All subsequent drawing operations will target the screen.
pub fn unsetCanvas() void {
    bindings.unset_canvas();
}

/// Get the current touchpad state.
pub fn readPad(p: Peer) ?Pad {
    const raw = bindings.read_pad(p.id);
    if (raw == 0xffff) {
        return null;
    }
    return .{
        .x = @intCast(@as(i16, @truncate(raw >> 16))),
        .y = @intCast(@as(i16, @truncate(raw & 0xFFFF))),
    };
}

/// Get the currently pressed buttons.
pub fn readButtons(p: Peer) Buttons {
    const raw = bindings.read_buttons(p.id);
    return .{
        .s = raw & 1 != 0,
        .e = (raw >> 1) & 1 != 0,
        .w = (raw >> 2) & 1 != 0,
        .n = (raw >> 3) & 1 != 0,
    };
}

/// Get a file size in the rom or data dir.
///
/// If the file does not exist, 0 is returned.
pub fn getFileSize(path: String) u32 {
    return bindings.get_file_size(@intFromPtr(path.ptr), path.len);
}

/// Read the whole file with the given name into the given buffer.
///
/// If the file size is not known in advance (and so the buffer has to be allocated
/// dynamically), consider using loadFileBuf() instead.
pub fn loadFile(path: String, buf: []u8) File {
    const size = bindings.load_file(@intFromPtr(path.ptr), path.len, @intFromPtr(buf.ptr), buf.len);
    return .{ .raw = buf[0..size] };
}

/// Read the whole file with the given name.
///
/// If you have a pre-allocated buffer of the right size, use loadFile() instead.
///
/// null is returned if the file does not exist.
pub fn loadFileBuf(path: String, alloc: std.mem.Allocator) ?File {
    const size = bindings.get_file_size(@intFromPtr(path.ptr), path.len);
    if (size == 0) {
        return null;
    }
    const buf = alloc.alloc(u8, size) catch {
        return null;
    };
    _ = bindings.load_file(@intFromPtr(path.ptr), path.len, @intFromPtr(buf.ptr), buf.len);
    return .{ .raw = buf };
}

/// Write the buffer into the given file in the data dir.
///
/// If the file exists, it will be overwritten.
/// If it doesn't exist, it will be created.
pub fn dumpFile(path: String, buf: []const u8) void {
    _ = bindings.dump_file(@intFromPtr(path.ptr), path.len, @intFromPtr(buf.ptr), buf.len);
}

/// Remove file (if exists) with the given name from the data dir.
pub fn removeFile(path: String) void {
    bindings.remove_file(@intFromPtr(path.ptr), path.len);
}

/// Add a custom item on the app menu.
///
/// The `i` index is the value passed into the `handle_menu` callback
/// when the menu item is selected by the user.
/// Its value doesn't have to be unique or continious.
pub fn addMenuItem(i: u8, t: String) void {
    bindings.add_menu_item(i, @intFromPtr(t.ptr), t.len);
}

/// Remove a custom menu item with the given index.
pub fn removeMenuItem(i: u8) void {
    bindings.remove_menu_item(i);
}

/// Open the app menu.
///
/// It will be opened before the next update.
/// The current update and then render will proceed as planned.
pub fn openMenu() void {
    bindings.open_menu();
}

/// Log a debug message.
pub fn logDebug(t: String) void {
    bindings.log_debug(@intFromPtr(t.ptr), t.len);
}

/// Log an error message.
pub fn logError(t: String) void {
    bindings.log_error(@intFromPtr(t.ptr), t.len);
}

/// Set the random seed.
pub fn setSeed(seed: u32) void {
    bindings.set_seed(seed);
}

/// Get a random value.
pub fn getRandom() u32 {
    return bindings.get_random();
}

pub fn getTime() Duration {
    return Duration{ .us = @intCast(bindings.get_time()) };
}

/// Get system settings
pub fn getSettings(p: Peer) Settings {
    const raw = bindings.get_settings(p.id);
    const code = @as(u16, @truncate(raw));
    const language: Language = Language.fromRaw(code) orelse .english;
    const flags = raw >> 16;
    const themeRaw = raw >> 32;
    const theme = Theme{
        .id = @truncate(themeRaw),
        .primary = parseColor(themeRaw >> 20),
        .secondary = parseColor(themeRaw >> 16),
        .accent = parseColor(themeRaw >> 12),
        .bg = parseColor(themeRaw >> 8),
    };
    return Settings{
        .theme = theme,
        .language = language,
        .rotateScreen = (flags & 0b0001) != 0,
        .reduceFlashing = (flags & 0b0010) != 0,
        .contrast = (flags & 0b0100) != 0,
        .easterEggs = (flags & 0b1000) != 0,
    };
}

fn parseColor(c: u64) Color {
    const v = c & 0xf + 1;
    return @fromBackingInt(@intCast(v));
}

/// Exit the app after the current update is finished.
pub fn quit() void {
    bindings.quit();
}

/// Get the peer corresponding to the local device.
pub fn getMe() Peer {
    const p = bindings.get_me();
    return .{ .id = @truncate(p) };
}

/// Get the list of peers online.
pub fn getPeers() Peers {
    return .{ .peers = bindings.get_peers() };
}

pub fn saveStash(p: Peer, s: Stash) void {
    bindings.save_stash(p.id, @intFromPtr(s.ptr), s.len);
}

pub fn loadStash(p: Peer, s: Stash) ?Stash {
    const size = bindings.load_stash(p.id, @intFromPtr(s.ptr), s.len);
    if (size == 0) {
        return null;
    }
    return s[0..size];
}

/// Get the progress of earning the badge.
pub fn getProgress(p: Peer, b: Badge) Progress {
    return addProgress(p, b, 0);
}

/// Add the given value to the progress for the badge.
///
/// May be negative if you want to decrease the progress.
/// If zero, does not change the progress.
///
/// If the Peer is [`Peer.combined`], the progress is added to every peer
/// and the returned value is the lowest progress.
pub fn addProgress(p: Peer, b: Badge, val: i32) Progress {
    const raw = bindings.add_progress(p.id, b, val);
    const done: i32 = @intCast(raw >> 16);
    const goal: i32 = @intCast(raw & 0xFFFF);
    return .{
        .done = @intCast(@as(i16, @truncate(done))),
        .goal = @intCast(@as(i16, @truncate(goal))),
    };
}

/// Get the personal best of the player.
pub fn getScore(p: Peer, b: Board) i16 {
    return addScore(p, b, 0);
}

/// Add the given score to the board.
///
/// May be negative if you want the lower scores
/// to rank higher. Zero value is not added to the board.
///
/// If the Peer is [`Peer.combined`], the score is added for every peer
/// and the returned value is the lowest of their best scores.
pub fn addScore(p: Peer, b: Board, val: i16) i16 {
    const raw = bindings.add_score(p.id, b, val);
    return @intCast(@as(i16, @truncate(raw & 0xFFFF)));
}
