#pragma once

#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <stdio.h>
#include "framebuffer.h"
#include "Window.h"
#include <iostream>
#include "math.h"


// first kernel to work on!
void drawRectGPU(int x, int y, int width, int height, uint32_t colour, frameBuffer*);

__global__ void drawRectKernel(int x_start, int y_start, int width, int height, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb);

void drawLineGPU(int x0, int x1, int y0, int y1, uint32_t colour, frameBuffer*);

__global__ void drawLineKernelCase2(int x_start, int x_end, int y_start, int y_end, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb, int dy, int dx, int sx, int sy, int Pk);

__global__ void drawLineKernelCase1(int x_start, int x_end, int y_start, int y_end, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb, int dy, int dx, int sx, int sy, int Pk);

void drawTriangleWireframeGPU(Vec2 A, Vec2 B, Vec2 C, uint32_t colour, frameBuffer* fb);

void drawTriangleGPU(Vec2 A, Vec2 B, Vec2 C, uint32_t colour, frameBuffer* fb);
