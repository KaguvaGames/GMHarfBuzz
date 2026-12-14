cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party, all unmodified (docs/DOWNLOADS.md has the versions and checksums, LICENSES.md the licences):
#  - harfbuzz 15.2.0 through gmhb_harfbuzz.cc, SheenBidi 3.1.0 through gmhb_bidi.c, libunibreak 8.0.1, stb_image through gmhb_png.c
#  - OBJECT libraries whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link.
#  - GMHB_NO_COLOR leaves out colour emoji: a smaller HTML5 download.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)
option(GMHB_NO_COLOR "No colour glyphs" OFF)

set(_HB_DEFINES HB_NO_MT HB_NO_MMAP HB_NO_OPEN HB_NO_SETLOCALE HB_NO_GETENV HB_NO_ATEXIT HB_NO_ERRNO HB_DISABLE_DEPRECATED HB_NO_MATH HB_NO_META
    HB_NO_OT_FETCH HB_NO_BUFFER_SERIALIZE HB_NO_BUFFER_VERIFY HB_NO_BUFFER_MESSAGE HB_NO_LAYOUT_COLLECT_GLYPHS HB_NO_SVG HB_NO_SUBSET_DEPEND)
if(GMHB_NO_COLOR)
  list(APPEND _HB_DEFINES GMHB_NO_COLOR)
else()
  list(APPEND _HB_DEFINES HAVE_RASTER HB_HAS_RASTER)
endif()

# Its other .c files are tables that these include
set(_UNIBREAK unibreakbase unibreakdef linebreak linebreakdata linebreakdef eastasianwidthdef emojidef graphemebreak wordbreak)
list(TRANSFORM _UNIBREAK PREPEND "${CMAKE_CURRENT_LIST_DIR}/unibreak/")
list(TRANSFORM _UNIBREAK APPEND ".c")
add_library(tp_harfbuzz OBJECT "${CMAKE_CURRENT_LIST_DIR}/gmhb_harfbuzz.cc")
add_library(tp_text OBJECT "${CMAKE_CURRENT_LIST_DIR}/gmhb_bidi.c" "${CMAKE_CURRENT_LIST_DIR}/gmhb_png.c" ${_UNIBREAK})
target_compile_definitions(tp_harfbuzz PRIVATE ${_HB_DEFINES})
target_compile_definitions(tp_text PRIVATE SB_CONFIG_UNITY)
target_include_directories(tp_harfbuzz PRIVATE "${CMAKE_CURRENT_LIST_DIR}/harfbuzz")
target_include_directories(tp_text PRIVATE "${CMAKE_CURRENT_LIST_DIR}/sheenbidi/Headers" "${CMAKE_CURRENT_LIST_DIR}/sheenbidi/Source")
set_target_properties(tp_harfbuzz tp_text PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden
                      VISIBILITY_INLINES_HIDDEN ON C_STANDARD 11 CXX_STANDARD 17)
foreach(_T tp_harfbuzz tp_text)
  if(MSVC)
    target_compile_options(${_T} PRIVATE /W0 /O2 /bigobj)
  else()
    # The same numbers on every platform: no fused multiply-add
    target_compile_options(${_T} PRIVATE -w -O2 -ffp-contract=off)
  endif()
endforeach()
if(NOT MSVC)
  target_compile_options(tp_harfbuzz PRIVATE -fno-exceptions -fno-rtti -fno-threadsafe-statics)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_harfbuzz> $<TARGET_OBJECTS:tp_text>)
target_compile_definitions(ext_third_party INTERFACE ${_HB_DEFINES})
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}" "${CMAKE_CURRENT_LIST_DIR}/harfbuzz"
                           "${CMAKE_CURRENT_LIST_DIR}/sheenbidi/Headers" "${CMAKE_CURRENT_LIST_DIR}/unibreak")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
elseif(ANDROID)
  target_link_libraries(ext_third_party INTERFACE log dl android)
endif()
