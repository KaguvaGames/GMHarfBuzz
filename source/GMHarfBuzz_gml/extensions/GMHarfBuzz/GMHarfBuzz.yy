{
  "$GMExtension": "",
  "%Name": "GMHarfBuzz",
  "androidactivityinject": null,
  "androidclassname": "GMHarfBuzz",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMHarfBuzz",
  "copyToTargets": -1,
  "description": "Text in every writing system",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMHarfBuzz.ext",
      "final": "harfbuzz_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__harfbuzz_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_on_ready",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_on_ready",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_on_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__harfbuzz_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____harfbuzz_result_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_result_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____harfbuzz_result_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_font_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_font_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_create_variation",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {String} axes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_create_variation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_create_variation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_create_styled",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} font\n@param {Real} bold\n@param {Real} slant\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_create_styled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_create_styled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} font\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} font\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_font_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} font\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_font_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_font_axes",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} font\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_font_axes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_font_axes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_add_fallback",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {Real} fallback\n@param {String} scripts\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_add_fallback",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_add_fallback",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_clear_fallbacks",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} font\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_clear_fallbacks",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_clear_fallbacks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_set_features",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {String} features\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_set_features",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_set_features",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_font_get_missing",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {String} text\n@returns {String}",
          "externalName": "__EXT_NATIVE__harfbuzz_font_get_missing",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_font_get_missing",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_text_breaks",
          "argCount": 3,
          "args": [
            1,
            2,
            1
          ],
          "documentation": "@param {String} text\n@param {Real} kind\n@param {String} language\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_text_breaks",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_text_breaks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_text_is_right_to_left",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_text_is_right_to_left",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_text_is_right_to_left",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_words_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_words_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_words_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____harfbuzz_shape",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_shape",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____harfbuzz_shape",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_create",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {Real} size\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_set_text",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} layout\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_set_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_set_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_set_option",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Real} option\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_set_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_set_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_get_option",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Real} option\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_get_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_get_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_set_language",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} layout\n@param {String} language\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_set_language",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_set_language",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_span",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Real} first\n@param {Real} last\n@param {Real} what\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_span",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_span",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_span_features",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            1
          ],
          "documentation": "@param {Real} layout\n@param {Real} first\n@param {Real} last\n@param {String} features\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_span_features",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_span_features",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_layout_clear_spans",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_clear_spans",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_layout_clear_spans",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_get_size",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_get_size",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_layout_get_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_lines",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_layout_lines",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_layout_lines",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_glyphs",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_layout_glyphs",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_layout_glyphs",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_get_caret",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_get_caret",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_layout_get_caret",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_hit",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_hit",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_layout_hit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_move_caret",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_layout_move_caret",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_layout_move_caret",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_layout_selection",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Real} first\n@param {Real} last\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_layout_selection",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_layout_selection",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_atlas_configure",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} page_size\n@param {Real} max_pages\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_atlas_configure",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_atlas_configure",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_atlas_clear",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_atlas_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_atlas_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_atlas_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_atlas_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__harfbuzz_atlas_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "harfbuzz_preload",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} font\n@param {Real} size\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE__harfbuzz_preload",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "harfbuzz_preload",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_mesh_prepare",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} layout\n@param {Real} scale\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_mesh_prepare",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_mesh_prepare",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_mesh_get",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_mesh_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_mesh_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_atlas_next",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_atlas_next",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_atlas_next",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__harfbuzz_atlas_lost",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} page\n@returns {Real}",
          "externalName": "__EXT_NATIVE____harfbuzz_atlas_lost",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__harfbuzz_atlas_lost",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMHarfBuzz_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMHarfBuzz_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMHarfBuzz_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMHarfBuzz_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMHarfBuzz_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMHarfBuzz_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMHarfBuzz.dll",
          "name": "GMHarfBuzz.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMHarfBuzz.dylib",
          "name": "libGMHarfBuzz.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMHarfBuzz.so",
          "name": "libGMHarfBuzz.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMHarfBuzz.js",
          "name": "GMHarfBuzz.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMHarfBuzz.xcframework",
      "embed": 0,
      "name": "GMHarfBuzz.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMHarfBuzz",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMHarfBuzz",
    "path": "folders/GMHarfBuzz.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}