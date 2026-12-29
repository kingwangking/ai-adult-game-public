$ErrorActionPreference = 'Stop'
$zipPath = 'D:\Dev\Repos\_verification\bootstrap-playable-v0-gatefix-20261026\Bootstrap-Playable-v0-Internal-Candidate.zip'
$rows = [System.Collections.Generic.List[object]]::new()
$zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
$archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    foreach ($entry in ($archive.Entries | Sort-Object FullName)) {
        if ($entry.FullName.EndsWith('/')) { continue }
        $stream = $entry.Open()
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try { $digest = $sha.ComputeHash($stream) } finally { $sha.Dispose(); $stream.Dispose() }
        $hashText = ([System.BitConverter]::ToString($digest)).Replace('-', '').ToLowerInvariant()
        $rows.Add([pscustomobject]@{path=$entry.FullName; bytes=[int64]$entry.Length; compressed_bytes=[int64]$entry.CompressedLength; sha256=$hashText})
    }
} finally { $archive.Dispose() }
$rows | Export-Csv -LiteralPath 'D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\zip-members.tsv' -Delimiter "`t" -NoTypeInformation -Encoding utf8NoBOM
Write-Output ('ZIP_SHA256=' + $zipHash)
Write-Output ('ZIP_BYTES=' + (Get-Item -LiteralPath $zipPath).Length)
Write-Output ('ZIP_MEMBER_COUNT=' + $rows.Count)
$rows | ForEach-Object { Write-Output (($_.path, $_.bytes, $_.compressed_bytes, $_.sha256) -join "`t") }
Write-Output 'ZIP_MEMBERS_TSV=D:\Dev\Repos\_verification\bootstrap-playable-v0-audit-20261026\zip-members.tsv'
