// Reads the PNG pictures inside emoji fonts (stb_image)
#pragma once
#ifdef __cplusplus
extern "C" {
#endif
// Red, green, blue, alpha, not multiplied. 0 = no PNG
unsigned char* gmhb_png_read(const char* bytes, int size, int* width, int* height);
void gmhb_png_free(unsigned char* picture);
#ifdef __cplusplus
}
#endif
