param(
    [ValidatePattern('^[A-Za-z0-9_-]+$')]
    [string]$Name = 'display_gradient',
    [string]$ToolchainBin = ''
)
$ErrorActionPreference = 'Stop'
if ($Name -ieq 'startup') { throw 'startup is reserved for the hand-written boot assembly.' }
$repo = Split-Path $PSScriptRoot -Parent
# Keep in sync with linker.ld and top.sv/cpu.sv INSTRUCTION_BYTES.
$romBytes = 8192

# This is the CPU RTL's implemented encoding set, narrower than full RV32IM.
# Checking the linked binary also catches inline assembly and runtime additions.
function Test-CpuInstruction([long]$Word) {
    if (($Word -band 3) -ne 3) { return $false } # No compressed instructions.
    $opcode = $Word -band 0x7f
    $funct3 = ($Word -shr 12) -band 7
    $funct7 = ($Word -shr 25) -band 0x7f
    switch ($opcode) {
        0x37 { return $true } # LUI
        0x17 { return $true } # AUIPC
        0x6f { return $true } # JAL
        0x67 { return $funct3 -eq 0 } # JALR
        0x63 { return $funct3 -in @(0,1,4,5,6,7) }
        0x03 { return $funct3 -in @(0,1,2,4,5) }
        0x23 { return $funct3 -in @(0,1,2) }
        0x13 {
            if ($funct3 -eq 1) { return $funct7 -eq 0 }
            if ($funct3 -eq 5) { return $funct7 -in @(0,32) }
            return $true
        }
        0x33 {
            return ($funct7 -in @(0,1)) -or (($funct7 -eq 32) -and ($funct3 -in @(0,5)))
        }
        default { return $false } # Includes SYSTEM/CSR, FENCE, atomics and FP.
    }
}

if (!$ToolchainBin) {
    $onPath = Get-Command riscv64-unknown-elf-gcc.exe,riscv32-unknown-elf-gcc.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($onPath) { $ToolchainBin = Split-Path $onPath.Source }
    else {
        $installed = Get-ChildItem 'C:/AMDDesignTools/*/gnu/riscv/nt/bin/riscv64-unknown-elf-gcc.exe' -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($installed) { $ToolchainBin = Split-Path $installed.FullName }
    }
}
if (!$ToolchainBin) { throw 'No RISC-V compiler found. Pass -ToolchainBin with the GNU toolchain bin directory.' }
$gcc = Join-Path $ToolchainBin 'riscv64-unknown-elf-gcc.exe'
if (!(Test-Path -LiteralPath $gcc)) { $gcc = Join-Path $ToolchainBin 'riscv32-unknown-elf-gcc.exe' }
if (!(Test-Path -LiteralPath $gcc)) { throw 'Pass -ToolchainBin with a RISC-V GNU bare-metal toolchain bin directory.' }
$prefix = (Split-Path $gcc -Leaf) -replace 'gcc.exe$',''
$objcopy = Join-Path $ToolchainBin ($prefix + 'objcopy.exe')
$objdump = Join-Path $ToolchainBin ($prefix + 'objdump.exe')
$sizeTool = Join-Path $ToolchainBin ($prefix + 'size.exe')
$sourceFile = Join-Path $PSScriptRoot "c/$Name.c"
$assemblyFile = Join-Path $PSScriptRoot "assembly/$Name.s"
$listingFile = Join-Path $PSScriptRoot "assembly/$Name.disasm"
$hexFile = Join-Path $PSScriptRoot "machine_code/$Name.hex"
$buildDir = Join-Path $repo ".build/showcase_programs/$Name"
if (!(Test-Path -LiteralPath $sourceFile)) { throw "Missing C source: $sourceFile" }
New-Item -ItemType Directory -Force $buildDir | Out-Null
$elfFile = Join-Path $buildDir "$Name.elf"
$binaryFile = Join-Path $buildDir "$Name.bin"
$mapFile = Join-Path $buildDir "$Name.map"
$targetFlags = @('-march=rv32im','-mabi=ilp32','-mno-relax','-msmall-data-limit=0','-mstrict-align')
$cFlags = @('-std=c11','-Os','-fverbose-asm','-Wall','-Wextra','-Werror','-ffreestanding',
    '-fno-builtin','-fno-pic','-fno-pie','-fno-stack-protector','-fno-common',
    '-fno-unwind-tables','-fno-asynchronous-unwind-tables','-fno-jump-tables',
    '-fno-tree-loop-distribute-patterns',"-ffile-prefix-map=$repo=.")

Push-Location $repo
try {
& $gcc @targetFlags @cFlags -S $sourceFile -o $assemblyFile
if ($LASTEXITCODE -ne 0) { throw 'C compilation failed; no new hex image published.' }
& $gcc @targetFlags -nostdlib -nostartfiles -nodefaultlibs `
    (Join-Path $PSScriptRoot 'assembly/startup.S') $assemblyFile `
    "-Wl,-T,$PSScriptRoot/linker.ld" '-Wl,--no-relax' '-Wl,--build-id=none' `
    "-Wl,-Map,$mapFile" -o $elfFile
if ($LASTEXITCODE -ne 0) { throw 'Link failed; no new hex image published.' }
& $objdump -d -M no-aliases,numeric $elfFile | Set-Content -LiteralPath $listingFile -Encoding ASCII
if ($LASTEXITCODE -ne 0) { throw 'Disassembly failed.' }
& $objcopy -O binary --only-section=.text $elfFile $binaryFile
if ($LASTEXITCODE -ne 0) { throw 'Binary extraction failed.' }
[byte[]]$bytes = [System.IO.File]::ReadAllBytes($binaryFile)
if ($bytes.Length -eq 0 -or $bytes.Length -gt $romBytes -or ($bytes.Length % 4) -ne 0) {
    throw "Invalid instruction image size: $($bytes.Length) bytes; ROM limit is $romBytes."
}
for ($offset = 0; $offset -lt $bytes.Length; $offset += 4) {
    $word = [long][System.BitConverter]::ToUInt32($bytes,$offset)
    if (!(Test-CpuInstruction $word)) {
        throw ('Unsupported CPU instruction 0x{0:x8} at PC 0x{1:x8}; no new hex image published.' -f $word,$offset)
    }
}
$hexLines = @("// Generated from c/$Name.c; linked RV32IM code, little-endian bytes.",
    "// $($bytes.Length) bytes; see assembly/$Name.disasm for resolved instructions.")
for ($offset = 0; $offset -lt $bytes.Length; $offset += 4) {
    $hexLines += (($bytes[$offset..($offset+3)] | ForEach-Object { $_.ToString('x2') }) -join ' ')
}
if ($bytes.Length -lt $romBytes) { $hexLines += @(('@{0:x8}' -f ($romBytes - 1)),'00') }
[System.IO.File]::WriteAllText($hexFile, ($hexLines -join "`n") + "`n", [System.Text.Encoding]::ASCII)
& $sizeTool $elfFile
Write-Output "PASS: $($bytes.Length / 4) instructions validated against the CPU encoding whitelist."
Write-Output "Assembly: $assemblyFile"
Write-Output "Disassembly: $listingFile"
Write-Output "Baked image: $hexFile"
Write-Output 'No synthesis, implementation, or bitstream generation launched.'
} finally { Pop-Location }
