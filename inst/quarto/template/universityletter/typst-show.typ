// typst-show.typ
// Maps Quarto YAML metadata onto the letter() function.

#show: doc => letter(
$if(recipient)$
  recipient: [$recipient$],
$endif$
$if(recipient-address)$
  recipient-address: [$recipient-address$],
$endif$
$if(through)$
  through: (
$for(through)$
    [$through$],
$endfor$
  ),
$endif$
$if(date)$
  date: [$date$],
$endif$
$if(subject)$
  subject: [$subject$],
$endif$
$if(salutation)$
  salutation: [$salutation$],
$endif$
$if(closing)$
  closing: [$closing$],
$endif$
$if(signature)$
  signature: "$signature$",
$endif$
$if(signature-logo)$
  signature-logo: "$signature-logo$",
$endif$
$if(signatory)$
  signatory: [$signatory$],
$endif$
$if(designation)$
  designation: [$designation$],
$endif$
$if(department)$
  department: [$department$],
$endif$
$if(institution)$
  institution: [$institution$],
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$endif$
  doc,
)
