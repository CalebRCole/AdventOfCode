filename ← ⊑ •args
"File does not exist!"!1=•file.Exists filename

lines ← •file.Lines filename
data ← •ParseFloat¨ lines

DescendingIndices ← ⍷ ⊏˜ ⍒∘(≠¨)∘⊔∘⊐

•Out "Product of the 3 most common ID's: " ∾ •Fmt ×´3↑ DescendingIndices data
•Out "Product of the 3 least common ID's: " ∾ •Fmt ×´3↑ ⌽ DescendingIndices data

