#let university-letter(
body,
recipient: none,
recipient-address: none,
through: (),
to: none,
date: none,
subject: none,
salutation: "Dear Sir/Madam,",
closing: "Yours faithfully,",
signature: true,
signatory: none,
designation: none,
department: none,
institution: none,
lof: false,
lot: false,
lof-title: none,
lot-title: none,
) = {

  // Page configuration
  set page(
    paper: "a4",
    margin: (
      top: 25mm,
      bottom: 25mm,
      left: 30mm,
      right: 25mm
    )
  )

  // Typography
  set text(
    font: "Times New Roman",
    size: 11pt,
    lang: "en"
  )

  set par(
    justify: true,
    leading: 0.75em,
    spacing: 0.8em
  )

  // Date
  if date != none {
    align(right)[#date]
      v(1em)
  }

  // Recipient
  if recipient != none {
    [#recipient]
  }

  if recipient-address != none {
    v(0.3em)
    [#recipient-address]
  }

  v(1em)

  // Routing
  for person in through {
    [Through: #person]
       v(0.4em)
  }

  if to != none {
    [To: #to]
       v(1em)
  }

  // Subject
  if subject != none {
    strong[Subject: #subject]
             v(1em)
  }

  // Salutation
  [#salutation]
    v(1em)

    // Letter body
    body

    v(1.5em)

    // Closing
    [#closing]
      v(2em)

      // Signature
      if signature {
        if signatory != none {
          strong[#signatory]
            v(0.2em)
        }

        if designation != none {
          [#designation]
            v(0.2em)
        }

        if department != none {
          [#department]
            v(0.2em)
        }

        if institution != none {
          [#institution]
        }
      }
}
