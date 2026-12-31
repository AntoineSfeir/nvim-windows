" Knockout in Razor views: highlight data-bind values and <!-- ko --> comments
" as JavaScript. Extends the groups defined by jlcrochet/vim-razor; items
" defined later win, so these take precedence over the generic attribute.
syn case ignore

syn match razorhtmlAttribute /data-bind\ze\s*=/ contained nextgroup=koOperator skipwhite skipempty
syn match koOperator /=/ contained nextgroup=koValue skipwhite skipempty
syn region koValue matchgroup=razorhtmlValueDelimiter start=/"/ end=/"/ contained keepend contains=@razorhtmlJavaScript nextgroup=razorhtmlAttribute,razorhtmlRazorAttribute,razorhtmlTagEnd,razorhtmlTagBlock skipwhite skipempty
syn region koValue matchgroup=razorhtmlValueDelimiter start=/'/ end=/'/ contained keepend contains=@razorhtmlJavaScript nextgroup=razorhtmlAttribute,razorhtmlRazorAttribute,razorhtmlTagEnd,razorhtmlTagBlock skipwhite skipempty

" Void elements (<input>, <img>, ...) have their own attribute groups
syn match razorhtmlNoBlockAttribute /data-bind\ze\s*=/ contained nextgroup=koNoBlockOperator skipwhite skipempty
syn match koNoBlockOperator /=/ contained nextgroup=koNoBlockValue skipwhite skipempty
syn region koNoBlockValue matchgroup=razorhtmlValueDelimiter start=/"/ end=/"/ contained keepend contains=@razorhtmlJavaScript nextgroup=razorhtmlNoBlockAttribute,razorhtmlRazorNoBlockAttribute,razorhtmlTagEnd skipwhite skipempty
syn region koNoBlockValue matchgroup=razorhtmlValueDelimiter start=/'/ end=/'/ contained keepend contains=@razorhtmlJavaScript nextgroup=razorhtmlNoBlockAttribute,razorhtmlRazorNoBlockAttribute,razorhtmlTagEnd skipwhite skipempty

syn region koComment matchgroup=razorhtmlComment start=/<!--\ze\s*ko\s/ end=/-->/ keepend contains=@razorhtmlJavaScript

syn case match

hi def link koOperator razorhtmlAttributeOperator
hi def link koNoBlockOperator koOperator
