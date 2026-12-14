#include "gmhb_png.h"

#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_STATIC
#define STBI_ONLY_PNG
#define STBI_NO_STDIO
#define STBI_NO_LINEAR
#define STBI_NO_HDR
#define STBI_NO_FAILURE_STRINGS
#define STBI_MAX_DIMENSIONS 2048
#include "stb/stb_image.h"

unsigned char* gmhb_png_read(const char* bytes, int size, int* width, int* height)
{
    int channels = 0;
    return stbi_load_from_memory((const unsigned char*)bytes, size, width, height, &channels, 4);
}

void gmhb_png_free(unsigned char* picture) { stbi_image_free(picture); }
