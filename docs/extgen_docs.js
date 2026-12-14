/**
 * @function_partial harfbuzz_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial harfbuzz_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial harfbuzz_on_ready
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial harfbuzz_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_result_read
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_create
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} face
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_create_variation
 * @param {Real} font
 * @param {String} axes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_create_styled
 * @param {Real} font
 * @param {Real} bold
 * @param {Real} slant
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_destroy
 * @param {Real} font
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_exists
 * @param {Real} font
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_get_info
 * @param {Real} font
 * @returns {Struct.HarfbuzzFontInfo}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_font_axes
 * @param {Real} font
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_add_fallback
 * @param {Real} font
 * @param {Real} fallback
 * @param {String} scripts
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_clear_fallbacks
 * @param {Real} font
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_set_features
 * @param {Real} font
 * @param {String} features
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_font_get_missing
 * @param {Real} font
 * @param {String} text
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_text_breaks
 * @param {String} text
 * @param {Real} kind
 * @param {String} language
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_text_is_right_to_left
 * @param {String} text
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial harfbuzz_words_add
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_shape
 * @param {Real} font
 * @param {String} text
 * @param {Real} direction
 * @param {String} script
 * @param {String} language
 * @param {String} features
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_create
 * @param {Real} font
 * @param {Real} size
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_destroy
 * @param {Real} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_exists
 * @param {Real} layout
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_set_text
 * @param {Real} layout
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_set_option
 * @param {Real} layout
 * @param {Real} option
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_get_option
 * @param {Real} layout
 * @param {Real} option
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_set_language
 * @param {Real} layout
 * @param {String} language
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_span
 * @param {Real} layout
 * @param {Real} first
 * @param {Real} last
 * @param {Real} what
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_span_features
 * @param {Real} layout
 * @param {Real} first
 * @param {Real} last
 * @param {String} features
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_clear_spans
 * @param {Real} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_get_size
 * @param {Real} layout
 * @returns {Struct.HarfbuzzSize}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_layout_lines
 * @param {Real} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_layout_glyphs
 * @param {Real} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_get_caret
 * @param {Real} layout
 * @param {Real} index
 * @param {Bool} after
 * @returns {Struct.HarfbuzzCaret}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_hit
 * @param {Real} layout
 * @param {Real} x
 * @param {Real} y
 * @returns {Struct.HarfbuzzHit}
 * @function_end
 */

/**
 * @function_partial harfbuzz_layout_move_caret
 * @param {Real} layout
 * @param {Real} index
 * @param {Bool} after
 * @param {Real} move
 * @param {Real} goal_x
 * @returns {Struct.HarfbuzzHit}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_layout_selection
 * @param {Real} layout
 * @param {Real} first
 * @param {Real} last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_atlas_configure
 * @param {Real} page_size
 * @param {Real} max_pages
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_atlas_clear
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial harfbuzz_atlas_get_info
 * @returns {Struct.HarfbuzzAtlasInfo}
 * @function_end
 */

/**
 * @function_partial harfbuzz_preload
 * @param {Real} font
 * @param {Real} size
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_mesh_prepare
 * @param {Real} layout
 * @param {Real} scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_mesh_get
 * @param {Real} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_atlas_next
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __harfbuzz_atlas_lost
 * @param {Real} page
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial HarfbuzzFontInfo
 * @member {String} family
 * @member {String} style
 * @member {Real} units
 * @member {Real} ascender
 * @member {Real} descender
 * @member {Real} line_gap
 * @member {Real} glyphs
 * @member {Real} faces
 * @member {Bool} variable
 * @member {Bool} has_color
 * @struct_end
 */

/**
 * @struct_partial HarfbuzzSize
 * @member {Real} width
 * @member {Real} height
 * @member {Real} lines
 * @member {Real} missing
 * @member {Bool} truncated
 * @member {Bool} right_to_left
 * @struct_end
 */

/**
 * @struct_partial HarfbuzzCaret
 * @member {Real} left
 * @member {Real} top
 * @member {Real} height
 * @member {Real} line
 * @member {Bool} right_to_left
 * @struct_end
 */

/**
 * @struct_partial HarfbuzzHit
 * @member {Real} index
 * @member {Real} character
 * @member {Bool} after
 * @struct_end
 */

/**
 * @struct_partial HarfbuzzAtlasInfo
 * @member {Real} pages
 * @member {Real} page_size
 * @member {Real} max_pages
 * @member {Real} glyphs
 * @member {Real} used
 * @member {Real} evictions
 * @member {Real} bytes
 * @struct_end
 */

/**
 * @enum_partial HarfbuzzError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member NotAFont
 * @member NotReady
 * @member BufferTooSmall
 * @member OutOfMemory
 * @member AtlasFull
 * @member NotSupported
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzDirection
 * @member Auto
 * @member LeftToRight
 * @member RightToLeft
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzAlign
 * @member Start
 * @member End
 * @member Left
 * @member Center
 * @member Right
 * @member Justify
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzWrap
 * @member Word
 * @member Letter
 * @member None
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzBreak
 * @member Letter
 * @member Word
 * @member Line
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzOption
 * @member Width
 * @member Align
 * @member Direction
 * @member Wrap
 * @member LineHeight
 * @member LetterSpacing
 * @member WordSpacing
 * @member MaxLines
 * @member TabWidth
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzSpan
 * @member Font
 * @member Size
 * @member Color
 * @member Alpha
 * @member Underline
 * @member Strike
 * @member Shift
 * @member LetterSpacing
 * @member OutlineWidth
 * @member OutlineColor
 * @member OutlineAlpha
 * @member ShadowX
 * @member ShadowY
 * @member ShadowBlur
 * @member ShadowColor
 * @member ShadowAlpha
 * @enum_end
 */

/**
 * @enum_partial HarfbuzzMove
 * @member Left
 * @member Right
 * @member WordLeft
 * @member WordRight
 * @member Up
 * @member Down
 * @member LineStart
 * @member LineEnd
 * @enum_end
 */

