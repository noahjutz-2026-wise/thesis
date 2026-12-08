#import "/src/deps.typ": booktyps, citesugar, equate, glossy
#import "/src/glossary.typ": glossary

#let _template_eq_numbering(body) = context {
  let labels = query(math.equation.where(block: true)).filter(eq => eq.has("label")).map(eq => eq.label).dedup()
  if labels.len() > 0 {
    show selector.or(..labels): set math.equation(numbering: "(1)")
    body
  } else {
    body
  }
}

#let _template_eq_refs(body) = {
  show ref: it => {
    if it.element == none {
      return it
    }
    if it.element.func() != math.equation {
      return it
    }
    link(it.target)[(#it)]
  }
  body
}

#let _template_subimg(body) = {
  show figure.caption: it => {
    if it.kind == "subimg" {
      let idx = counter(figure.where(kind: "subimg")).get()
      numbering("(a) ", idx.last())
      it.body
    } else {
      it
    }
  }
  show figure.where(kind: "subimg"): set figure(supplement: "Figure")
  body
}

#let template_subfigure(it) = context {
  counter(figure.where(kind: "subimg")).update(0)
  let fig_number = counter(figure.where(kind: image)).get()
  set figure(
    kind: "subimg",
    numbering: n => {
      numbering("1a", ..fig_number, n)
    },
    supplement: "Figure",
  )
  it
}

#let template_base(body) = {
  show table: booktyps.booktabs.with(rule-steals-space: true)
  show cite: citesugar.citesugar
  set math.equation(numbering: none, supplement: none)
  show: _template_eq_numbering
  show cite.where(form: "author"): set cite(style: "apa")
  show cite.where(form: "prose"): set cite(style: "apa")
  set document(
    title: [
      Training a Deep Reinforcement Learning Policy for a Labyrinth Game in Simulation Constrained by Rig Observability
    ],
    author: "Noah Jutz",
    date: datetime(year: 2026, month: 12, day: 23),
  )
  set text(
    lang: "en",
    font: "New Computer Modern",
  )
  show figure: set block(breakable: true)
  show: glossy.init-glossary.with(
    glossary,
    term-links: true,
  )

  set math.mat(delim: "[")

  show: _template_eq_refs

  show: _template_subimg
  body
}

#let template_preamble(body) = {
  set page(numbering: "i", footer: none)
  set heading(outlined: false, bookmarked: true)
  body
}

#let template_doc(body) = {
  counter(page).update(1)
  show par: set par(justify: true)
  set page(numbering: "1")
  set heading(numbering: "1.1")
  body
}

#let template_appendix(body) = {
  counter(heading).update(1)
  set heading(numbering: (_, ..b) => {
    ("A", ..b.pos().map(str)).join(".", default: "")
  })
  body
}
