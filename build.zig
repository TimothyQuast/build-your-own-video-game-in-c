const std = @import("std");

var fp_buffer: [1024]u8 = undefined;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lesson = b.option(u8, "lesson", "which lesson to compile");

    const exe = b.addExecutable(.{
        .name = "jet",
        .root_module = b.createModule(.{
            .root_source_file = null,
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    if (lesson) |l| {
        exe.root_module.addCSourceFile(.{.file = b.path(
            std.fmt.bufPrint(&fp_buffer, "lessons/{:0>4}/solution.c", .{l}) catch "main.c"
        )});
    } else {
        exe.root_module.addCSourceFile(.{.file = b.path("main.c")});
    }

    switch (target.result.os.tag) {
        .windows => {
            exe.root_module.addObjectFile(b.path("raylib/lib/libraylib.a"));
            exe.root_module.addIncludePath(b.path("raylib/include"));
            exe.root_module.linkSystemLibrary("gdi32", .{});
            exe.root_module.linkSystemLibrary("winmm", .{});
            exe.root_module.linkSystemLibrary("opengl32", .{});
        },
        else => {
            exe.root_module.addIncludePath(b.path("raylib/src"));
            const raymod = b.createModule(.{
                .target = target,
                .optimize = optimize,
                .link_libc = true,
            });

            raymod.addIncludePath(b.path("raylib/src"));
            raymod.addIncludePath(b.path("raylib/src/external/glfw/include"));

            raymod.addCSourceFiles(.{
                .root = b.path("raylib/src"),
                .files = &.{
                    "rcore.c",
                    "rshapes.c",
                    "rtextures.c",
                    "rtext.c",
                    "rmodels.c",
                    "raudio.c",
                    "rglfw.c",
                    "utils.c", // raylib 5.5 and older only; delete this line for 6.0+
                },
                .flags = &.{
                    "-std=gnu99",
                    "-D_GNU_SOURCE",
                    "-DPLATFORM_DESKTOP_GLFW",
                    "-DGRAPHICS_API_OPENGL_33",
                    "-D_GLFW_X11",
                    "-fno-sanitize=undefined",
                },
            });

            const raylib = b.addLibrary(.{
                .name = "raylib",
                .linkage = .static,
                .root_module = raymod,
            });

            exe.root_module.linkLibrary(raylib);
            for ([_][]const u8{ "GL", "X11", "Xrandr", "Xinerama", "Xi", "Xcursor" }) |lib| {
                exe.root_module.linkSystemLibrary(lib, .{});
            }
        }
    }

    b.installArtifact(exe); 

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
}
