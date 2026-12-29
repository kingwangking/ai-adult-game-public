[CmdletBinding()]
param(
	[Parameter(Mandatory = $true)]
	[string] $ProjectPath,
	[int] $DurationSeconds = 3,
	[string] $FfmpegPath,
	[string] $FfprobePath
)

$ErrorActionPreference = 'Stop'

function Resolve-ExecutablePath([string] $Candidate, [string] $Name) {
	if (-not [string]::IsNullOrWhiteSpace($Candidate)) {
		if (-not (Test-Path -LiteralPath $Candidate -PathType Leaf)) {
			throw "$Name executable not found: $Candidate"
		}
		return (Resolve-Path -LiteralPath $Candidate).Path
	}
	$command = Get-Command $Name -ErrorAction SilentlyContinue
	if ($null -eq $command) {
		throw "$Name is required. Install/use the project toolchain or pass its path explicitly."
	}
	return $command.Source
}

if (-not ('GV001.OggPageCanonicalizer' -as [type])) {
	Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.IO;

namespace GV001 {
    public static class OggPageCanonicalizer {
        private const uint OggCrcPolynomial = 0x04C11DB7U;

        public static int[] Canonicalize(string path) {
            byte[] data = File.ReadAllBytes(path);
            var serials = new Dictionary<uint, uint>();
            int offset = 0;
            int pageCount = 0;
            while (offset < data.Length) {
                if (data.Length - offset < 27 || data[offset] != (byte)'O' || data[offset + 1] != (byte)'g' || data[offset + 2] != (byte)'g' || data[offset + 3] != (byte)'S') {
                    throw new InvalidDataException("Invalid or truncated Ogg page at byte " + offset);
                }
                if (data[offset + 4] != 0) throw new InvalidDataException("Unsupported Ogg bitstream version");
                int segmentCount = data[offset + 26];
                if (data.Length - offset < 27 + segmentCount) throw new InvalidDataException("Truncated Ogg lacing table");
                int bodyLength = 0;
                for (int i = 0; i < segmentCount; i++) bodyLength += data[offset + 27 + i];
                int pageLength = 27 + segmentCount + bodyLength;
                if (data.Length - offset < pageLength) throw new InvalidDataException("Truncated Ogg page body");

                uint sourceSerial = ReadUInt32(data, offset + 14);
                if (!serials.TryGetValue(sourceSerial, out uint canonicalSerial)) {
                    canonicalSerial = 0x47563000U + (uint)serials.Count + 1U;
                    serials.Add(sourceSerial, canonicalSerial);
                }
                WriteUInt32(data, offset + 14, canonicalSerial);
                for (int i = 22; i < 26; i++) data[offset + i] = 0;
                uint checksum = ComputeChecksum(data, offset, pageLength);
                WriteUInt32(data, offset + 22, checksum);
                offset += pageLength;
                pageCount++;
            }
            File.WriteAllBytes(path, data);
            return new int[] { pageCount, serials.Count };
        }

        private static uint ReadUInt32(byte[] data, int offset) {
            return (uint)data[offset] | ((uint)data[offset + 1] << 8) | ((uint)data[offset + 2] << 16) | ((uint)data[offset + 3] << 24);
        }

        private static void WriteUInt32(byte[] data, int offset, uint value) {
            data[offset] = (byte)value;
            data[offset + 1] = (byte)(value >> 8);
            data[offset + 2] = (byte)(value >> 16);
            data[offset + 3] = (byte)(value >> 24);
        }

        private static uint ComputeChecksum(byte[] data, int offset, int length) {
            uint crc = 0;
            for (int i = 0; i < length; i++) {
                crc ^= (uint)data[offset + i] << 24;
                for (int bit = 0; bit < 8; bit++) {
                    crc = (crc & 0x80000000U) != 0 ? unchecked((crc << 1) ^ OggCrcPolynomial) : unchecked(crc << 1);
                }
            }
            return crc;
        }
    }
}
'@
}

if ($DurationSeconds -lt 2 -or $DurationSeconds -gt 10) {
	throw 'DurationSeconds must be between 2 and 10 for this bounded test fixture.'
}
$resolvedProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Test-Path -LiteralPath (Join-Path $resolvedProjectPath 'project.godot') -PathType Leaf)) {
	throw "ProjectPath must point to the Godot project containing project.godot: $resolvedProjectPath"
}

$ffmpeg = Resolve-ExecutablePath $FfmpegPath 'ffmpeg'
$ffprobe = Resolve-ExecutablePath $FfprobePath 'ffprobe'
$encoderListing = (& $ffmpeg -hide_banner -encoders 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) {
	throw "ffmpeg encoder discovery failed with exit code $LASTEXITCODE"
}
foreach ($requiredEncoder in @('libtheora', 'libvorbis')) {
	if ($encoderListing -notmatch "(?m)\s$requiredEncoder\s") {
		throw "Required synthetic-media encoder is unavailable: $requiredEncoder"
	}
}

$fixtureDirectory = Join-Path $resolvedProjectPath 'tests/fixtures/gv001'
$projectPrefix = $resolvedProjectPath.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$fixtureDirectoryFull = [IO.Path]::GetFullPath($fixtureDirectory)
if (-not $fixtureDirectoryFull.StartsWith($projectPrefix, [StringComparison]::OrdinalIgnoreCase)) {
	throw "Fixture output escaped the selected Godot project: $fixtureDirectoryFull"
}
[IO.Directory]::CreateDirectory($fixtureDirectoryFull) | Out-Null
$fixturePath = Join-Path $fixtureDirectoryFull 'program-test.ogv'
$manifestPath = Join-Path $fixtureDirectoryFull 'program-test.fixture.json'

$ffmpegArguments = @(
	'-hide_banner', '-loglevel', 'error', '-nostdin', '-y',
	'-fflags', '+bitexact', '-flags:v', '+bitexact', '-threads', '1',
	'-f', 'lavfi', '-i', "testsrc2=size=320x180:rate=24:duration=$DurationSeconds",
	'-f', 'lavfi', '-i', "sine=frequency=440:sample_rate=48000:duration=$DurationSeconds",
	'-map', '0:v:0', '-map', '1:a:0', '-map_metadata', '-1',
	'-c:v', 'libtheora', '-q:v', '5', '-pix_fmt', 'yuv420p',
	'-c:a', 'libvorbis', '-q:a', '3', '-shortest', '-t', "$DurationSeconds",
	$fixturePath
)
& $ffmpeg @ffmpegArguments
if ($LASTEXITCODE -ne 0) {
	throw "ffmpeg fixture generation failed with exit code $LASTEXITCODE"
}
if (-not (Test-Path -LiteralPath $fixturePath -PathType Leaf)) {
	throw 'ffmpeg returned success but did not produce program-test.ogv'
}
$oggCanonicalization = [GV001.OggPageCanonicalizer]::Canonicalize($fixturePath)

$probeOutput = & $ffprobe -v error -show_entries 'format=duration:stream=index,codec_type,codec_name,width,height,sample_rate,channels' -of json $fixturePath
if ($LASTEXITCODE -ne 0) {
	throw "ffprobe fixture inspection failed with exit code $LASTEXITCODE"
}
$probe = ($probeOutput -join [Environment]::NewLine) | ConvertFrom-Json
$streamTypes = @($probe.streams | ForEach-Object { $_.codec_type })
if (-not ($streamTypes -contains 'video') -or -not ($streamTypes -contains 'audio')) {
	throw "Generated fixture is missing its expected video/audio streams: $($streamTypes -join ',')"
}
$videoStream = $probe.streams | Where-Object { $_.codec_type -eq 'video' } | Select-Object -First 1
$audioStream = $probe.streams | Where-Object { $_.codec_type -eq 'audio' } | Select-Object -First 1
if ($videoStream.codec_name -ne 'theora' -or $audioStream.codec_name -ne 'vorbis') {
	throw "Generated fixture codecs differ from Theora/Vorbis: $($videoStream.codec_name)/$($audioStream.codec_name)"
}
if ([Math]::Abs([double]$probe.format.duration - $DurationSeconds) -gt 0.1) {
	throw "Generated fixture duration differs from the requested $DurationSeconds seconds."
}

$ffmpegVersion = (& $ffmpeg -version | Select-Object -First 1)
$ffprobeVersion = (& $ffprobe -version | Select-Object -First 1)
$sha256 = (Get-FileHash -LiteralPath $fixturePath -Algorithm SHA256).Hash.ToLowerInvariant()
$manifest = [ordered]@{
	fixture = 'res://tests/fixtures/gv001/program-test.ogv'
	sha256 = $sha256
	bytes = (Get-Item -LiteralPath $fixturePath).Length
	ffmpeg = $ffmpegVersion
	ffprobe = $ffprobeVersion
	ogg_pages = $oggCanonicalization[0]
	ogg_logical_streams = $oggCanonicalization[1]
	ogg_serial_policy = 'logical stream IDs 0x47563001+; Ogg page checksums recomputed'
	ffmpeg_arguments = $ffmpegArguments[0..($ffmpegArguments.Length - 2)] + @('<output:program-test.ogv>')
	probe = $probe
}
$manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding utf8
Write-Output ($manifest | ConvertTo-Json -Depth 8)
