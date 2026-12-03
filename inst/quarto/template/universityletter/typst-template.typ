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
  signature: true,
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

  // Sender's institution and department (top left)
  if institution != none or department != none {
    align(left)[
      #if department != none [#department \ ]
      #if institution != none [*#institution*]
    ]
    v(1.2em)
  }

  // Date (right aligned)
  if date != none {
    align(right)[#date]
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
    [#recipient \ ]
    if recipient-address != none [#recipient-address]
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
  v(if signature { 2.5cm } else { 1cm })
  block(breakable: false)[
    #if signatory != none [*#signatory* \ ]
    #if designation != none [#designation \ ]
    #if department != none [#department \ ]
    #if institution != none [#institution]
  ]
}
