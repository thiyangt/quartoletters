// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}



// typst-template.typ
// Typesetting function for the University Letter.
// Note: no `set document(author: ...)`, because Quarto passes metadata as
// content, and Typst only accepts plain strings for document author.

#let letter(
  recipient: none,
  recipient-address: none,
  through: (),
  date: none,
  subject: none,
  salutation: "Dear Sir/Madam,",
  closing: "Yours faithfully,",
  signature: none,
  signature-logo: none,
  signatory: none,
  designation: none,
  department: none,
  institution: none,
  fontsize: 11pt,
  font: ("Times New Roman", "Libertinus Serif", "Linux Libertine"),
  margin: (x: 2.5cm, y: 2.5cm),
  body,
) = {
  set page(paper: "a4", margin: margin)
  set text(font: font, size: fontsize, lang: "en")
  set par(justify: true, leading: 0.7em, spacing: 1.1em)

  // Sender's name, department and institution (top left)
  if signatory != none or institution != none or department != none {
    align(left)[
      #if signatory != none [*#signatory* \ ]
      #if department != none [#department \ ]
      #if institution != none [#institution]
    ]
    v(0.3em)
  }

  // Date (left aligned)
  if date != none {
    align(left)[#date]
    v(0.8em)
  }

  // Routing: "Through"
  if through.len() > 0 {
    [*Through:*]
    v(-0.3em)
    pad(left: 1.2em)[
      #for (i, person) in through.enumerate() [
        #(i + 1). #person \
      ]
    ]
    v(0.4em)
  }

  // Recipient
  if recipient != none {
    [*To:*]
    v(-0.3em)
    pad(left: 1.2em)[
      #recipient \
      #if recipient-address != none [#recipient-address]
    ]
    v(1em)
  }

  // Salutation
  if salutation != none [#salutation]
  v(0.4em)

  // Subject line
  if subject != none {
    align(center)[*#underline[#subject]*]
    v(0.6em)
  }

  // Body
  body

  // Closing
  v(1.2em)
  if closing != none [#closing]

  // Signature block
  // Signature:
  //  - signature-logo set (e.g. "logo.png")  -> the image is placed above the name
  //  - signature: true                       -> blank space to sign by hand
  //  - otherwise                             -> small gap only
  let sign-space = if signature == none { "false" } else { str(signature) }
  v(0.8em)
  if signature-logo != none {
    image(signature-logo, height: 1.7cm)
  } else if sign-space == "true" {
    v(1.7cm)
  } else {
    v(0.5cm)
  }
  v(0.3em)
  block(breakable: false)[
    #if signatory != none [*#signatory* \ ]
    #if designation != none [#designation \ ]
    #if department != none [#department \ ]
    #if institution != none [#institution]
  ]
}
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in, y: 1.25in),
  numbering: "1",
  columns: 1,
)

// typst-show.typ
// Maps Quarto YAML metadata onto the letter() function.

#show: doc => letter(
  recipient: [The Vice Chancellor],
  recipient-address: [University of Example \
Colombo, Sri Lanka

],
  through: (
    [The Head, Department of Statistics],
    [The Dean, Faculty of Applied Sciences],
  ),
  date: [2026-12-03],
  subject: [Request for Approval],
  salutation: [Dear Sir/Madam,],
  closing: [Yours faithfully,],
  signature: "true",
  signatory: [Thiyanga Shamini Talagala],
  designation: [Senior Lecturer, Grade I],
  department: [Department of Statistics],
  institution: [University of Sri Jayewardenepura],
  fontsize: 11pt,
  doc,
)

I am writing to request your kind approval for the matter described below.

Please write the body of your letter here. Standard Markdown works, including paragraphs, lists and emphasis.

Thank you for your consideration.
