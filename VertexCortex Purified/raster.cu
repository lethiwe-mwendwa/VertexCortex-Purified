#include "raster.cuh"
#include "math.h"


// x and y signify the starting point.
// << grid, block>>
// TODO make code readable. this is a fuckin mess
// TODO!!! okay  so, what if we wanted to draw a lot of rects at the same time? wouldn't we just end up waiting for each one to complete?
void drawRectGPU(int x, int y, int width, int height, uint32_t colour, frameBuffer* fb) {

	// update GPU framebuffer
	fb->updateDeviceColourbuffer();

	//compute TODO!!!! set the number of blocks and treads in a better way. this is very... "brute force-y"
	drawRectKernel << <height, width >> > (x, y, width, height, colour, fb->height, fb->width, fb->gpuColourBuffer);

	cudaDeviceSynchronize();
	// update main framebuffer
	fb->updateHostColourbuffer();

}

//TODO!!! have boundary checks. more threads than needed is 100% possible
__global__ void drawRectKernel(int x_start, int y_start, int width, int height, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb) {

	int y = blockIdx.x + y_start;
	int x = threadIdx.x + x_start;

	if (y >= 0 && y < fbHeight && x >= 0 && x < fbWidth) {

		cb[y * fbWidth + x] = colour;
	}

}


void drawLineGPU(int x0, int y0, int x1, int y1, uint32_t colour, frameBuffer* fb) {

	// update GPU framebuffer
	fb->updateDeviceColourbuffer();

	int dx = abs(x1 - x0);
	int dy = abs(y1 - y0);

	int Pk;

	// direction
	int sx = 0;
	int sy = 0;

	if (x0 < x1) {
		sx = 1;
	}
	else {
		sx = -1;
	}

	if (y0 < y1) {
		sy = 1;
	}
	else {
		sy = -1;
	}

	int threadCount = 256;

	if (dy > dx) {
		Pk = 2 * (dx)-dy;

		//Pick a fixed block size (say, 256 threads), then calculate the number of blocks based on the line length.
		int blockCount = ( (dy+1) + threadCount - 1) / threadCount;

		// and then inside use index = blockIdx.x * blockDim.x+ threadIdx.x

		// needs to run dy +1 times. not dy dx. Thats a square
		drawLineKernelCase1 << < blockCount, threadCount >> > (x0, x1, y0, y1, colour, fb->height, fb->width, fb->gpuColourBuffer, dy, dx, sx, sy, Pk);
	}
	else if (dx >= dy) {
		Pk = 2 * (dy)-dx;

		// Pick a fixed block size (say, 256 threads), then calculate the number of blocks based on the line length.

		int blockCount = ( (dx+1) + threadCount - 1) / threadCount;

		// and then inside use index = blockIdx.x * blockDim.x+ threadIdx.x

		// needs to run dx + 1 times not dy dx. Thats a square
		drawLineKernelCase2 << <blockCount, threadCount >> > (x0, x1, y0, y1, colour, fb->height, fb->width, fb->gpuColourBuffer, dy, dx, sx, sy, Pk);
	}

	cudaDeviceSynchronize();

	// update main framebuffer
	fb->updateHostColourbuffer();
}

// Case 1 y increments if (dy > dx)
__global__ void drawLineKernelCase1(int x_start, int x_end, int y_start, int y_end, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb, int dy, int dx, int sx, int sy, int Pk) {

	int index = blockIdx.x * blockDim.x + threadIdx.x;

	if (index > dy) {
		return;
	};
	
	int y;
	int x = x_start;

	if (sy == -1) {
		y = y_start - index;
	}
	else {
		y = y_start + index;
	}

	// check how many times X increments from x_start to where we are now, so we have the correct val
	for (int i = index; i != 0; i--){
		if (Pk < 0) {

			Pk += 2 * (dx);
		}
		else {

			Pk += 2 * (dx)-2 * (dy);
			x += sx;
		}
	}

	if (y >= 0 && y < fbHeight && x >= 0 && x < fbWidth) {

		cb[y * fbWidth + x] = colour;

	}

}

// Case 2 x increments mainly if (dy < dx)
__global__ void drawLineKernelCase2(int x_start, int x_end, int y_start, int y_end, uint32_t colour, int fbHeight, int fbWidth, uint32_t* cb, int dy, int dx, int sx, int sy, int Pk) {

	int index = blockIdx.x * blockDim.x + threadIdx.x;

	if (index > dx ) {
		return;
	};

	int y = y_start;
	int x;

	if (sx == -1) {
		x = x_start - index;
	}
	else {
		x = x_start + index;
	}

	// check how many times Y increments from Y_start to where we are now, so we have the correct val
	for (int i = index; i != 0; i--){
		if (Pk < 0) {
			Pk += 2 * (dy);
		}
		else {

			Pk += 2 * (dy)-2 * (dx);
			y += sy;
		}
	}
	if (y >= 0 && y < fbHeight && x >= 0 && x < fbWidth) {

		cb[y * fbWidth + x] = colour;

	}

}

void drawTriangleWireframeGPU(Vec2 A, Vec2 B, Vec2 C, uint32_t colour, frameBuffer* fb){

	// this is horrid.
	drawLineGPU(A.x, A.y, B.x, B.y, colour, fb);
	drawLineGPU(B.x, B.y, C.x, C.y, colour, fb);
	drawLineGPU(C.x, C.y, A.x, A.y, colour, fb);

}

void drawTriangleGPU(Vec2 A, Vec2 B, Vec2 C, uint32_t colour, frameBuffer* fb) {
	return;
}