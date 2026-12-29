from pathlib import Path
p=Path(r'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\pck-closure-audit\pck-total-receipt.md')
s=p.read_text(encoding='utf-8')
s=s.replace('5994eb2f48b7fa4550d193fcc21b592a055f07519858297f002511710539b2a3','de0726178b7dd9938835ebe9bc290bc796ae4cd5d24a7575f4b8eb80aa24038d')
s=s.replace('its producing scripts and process logs are alongside it.', 'its writer script and captured stdout/stderr/exit-code files are alongside it; the writer completed with exit 0.')
s=s.replace('pck-closure-audit/staging-drift-brief.txt — redacted source/stage explanations; SHA-256 de0726178b7dd9938835ebe9bc290bc796ae4cd5d24a7575f4b8eb80aa24038d.', 'pck-closure-audit/staging-drift-brief.txt — redacted source/stage explanations; SHA-256 de0726178b7dd9938835ebe9bc290bc796ae4cd5d24a7575f4b8eb80aa24038d. Its writer is pck-closure-audit/write-staging-drift-brief.py; captured process files are staging-drift-brief.stdout.txt, staging-drift-brief.stderr.txt and staging-drift-brief.exitcode.txt (0).')
p.write_text(s,encoding='utf-8')
print('receipt bytes',p.stat().st_size)
