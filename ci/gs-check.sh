#!/bin/sh
# Does Ghostscript's PDF writer produce valid files on this platform?
echo "== uname: $(uname -m)   gs: $(gs --version)   $(grep PRETTY_NAME /etc/os-release)"
d=$(mktemp -d)
cat > "$d/t.ps" <<'EOF'
%!PS
/Helvetica-Bold findfont 36 scalefont setfont
72 650 moveto (OPENPRINTING MAKES) show
showpage
72 650 moveto (SECOND PAGE) show
showpage
EOF
for dev in pdfwrite pdfimage8 pdfocr8; do
  out="$d/$dev.pdf"
  if gs -q -dSAFER -dNOPAUSE -dBATCH -sDEVICE=$dev -r300 -sOutputFile="$out" "$d/t.ps" 2>"$d/$dev.err"; then rc=ok; else rc="gs exit $?"; fi
  info=$(pdfinfo "$out" 2>&1 >/dev/null | head -1)
  pages=$(pdfinfo "$out" 2>/dev/null | sed -n 's/^Pages: *//p')
  q=$(qpdf --check "$out" >/dev/null 2>&1 && echo "qpdf ok" || echo "qpdf FAIL")
  printf '%-10s %-12s pages=%-3s %-9s size=%s  poppler: %s\n' "$dev" "$rc" "$pages" "$q" "$(wc -c < "$out" 2>/dev/null)" "${info:-clean}"
  head -c 300 "$d/$dev.err"
done
echo "== startxref vs real xref position in pdfwrite output"
f="$d/pdfwrite.pdf"; sx=$(tail -c 100 "$f" | tr -d '\r' | grep -A1 startxref | tail -1); echo "startxref=$sx  'xref' found at byte: $(grep -abo '^xref' "$f" | head -1 | cut -d: -f1)"
