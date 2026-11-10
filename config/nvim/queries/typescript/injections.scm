;; extends

; Angular inline templates: @Component({ template: `...` })
(decorator
  (call_expression
    function: (identifier) @_name
    (#eq? @_name "Component")
    arguments: (arguments
      (object
        (pair
          key: (property_identifier) @_key
          (#eq? @_key "template")
          value: (template_string) @injection.content
          (#offset! @injection.content 0 1 0 -1)
          (#set! injection.language "angular"))))))
