; extends

; Knockout: highlight data-bind="..." and <!-- ko ... --> as JavaScript.
((attribute
  (attribute_name) @_name
  (quoted_attribute_value
    (attribute_value) @injection.content))
  (#eq? @_name "data-bind")
  (#set! injection.language "javascript"))

((comment) @injection.content
  (#lua-match? @injection.content "^<!%-%-%s*ko%s")
  (#offset! @injection.content 0 4 0 -3)
  (#set! injection.language "javascript"))
