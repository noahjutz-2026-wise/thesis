#import "/src/template.typ"
#show: template.template_preamble

#{
  include "/src/contents/00_preamble/title_page.typ"
  pagebreak()

  include "/src/contents/00_preamble/acknowledgement.typ"
  pagebreak()

  include "/src/contents/00_preamble/abstract.typ"
  outline()

  pagebreak()
}
