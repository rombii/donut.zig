const std = @import("std");

const brightness = ".,-~:;=!*#$@";

// Width must be higher than height
const height = 30;
const width = 30;

const theta_spc = 0.01;
const phi_spc = 0.02;

const pi = 3.14159265358979323846;

const R1 = 1;
const R2 = 2;
const K2 = 5;

const K1 = (height * K2 * 3)/(8 * (R1 + R2));

pub fn main() void {
    var A: f32 = 0;
    var B: f32 = 0;
    while(true) {
        const sinA, const sinB, const cosA, const cosB = .{
            @sin(A),
            @sin(B),
            @cos(A), 
            @cos(B)
        };
        
        var output: [height][width]u8 = undefined;

        for(0..height) |i| {
            output[i] = [1]u8 {' '} ** width;
        }

        var zbuffer: [height][width]f32 = undefined;

        for(0..height) |i| {
            zbuffer[i] = [1]f32 {0} ** width;
        }

        var theta: f32 = 0;
        while(theta < 2 * pi) : (theta += theta_spc) {
            const sinTheta = @sin(theta);
            const cosTheta = @cos(theta);

            var phi: f32 = 0;
            while(phi < 2 * pi) : (phi += phi_spc) {
                const sinPhi = @sin(phi);
                const cosPhi = @cos(phi);

                const circleX = R2 + R1 * cosTheta;
                const circleY = R1 * sinTheta;

                const x = circleX * (cosB * cosPhi + sinA * sinB * sinPhi) - (circleY * cosA * sinB);
                const y = circleX * (cosPhi * sinB - cosB * sinA * sinPhi) + (circleY * cosA * cosB);
                const z = K2 + cosA * circleX * sinPhi + circleY * sinA;
                const ooz = 1/z;

                const xp: usize = std.math.lossyCast(usize, width / 2 + K1 * ooz * x);
                const yp: usize = std.math.lossyCast(usize, height / 2 - K1 * ooz * y);
                const L = cosPhi * cosTheta * sinB - cosA * cosTheta * sinPhi - sinA * sinTheta + cosB * (cosA * sinTheta - cosTheta * sinA * sinPhi);

                if(L > 0)
                {
                    if(ooz > zbuffer[yp][xp]) {
                        zbuffer[yp][xp] = ooz;
                        const lIndex: usize = @intFromFloat(L * 8);
                        output[yp][xp] = brightness[lIndex];

                    }
                }

            }
        }

        std.debug.print("\x1B[2J\x1B[H", .{});
        for(0..height) |i| {
            for(0..width) |j| {
                std.debug.print("{c}", .{output[i][j]});
            }
            std.debug.print("\n", .{});
        }
        A += 0.04;
        B += 0.04;
    }
}
