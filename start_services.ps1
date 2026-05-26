param(
    [switch]$NoJupyter,
    [switch]$d,
    [switch]$Vllm
)

$envFile = ".env"
$useJupyter = $true
$detached = @()
$services = @("mlflow")

if ($NoJupyter) {
    $useJupyter = $false
    $envFile = ".env.nojupyter"
}
if ($d) {
    $detached = @("-d")
}
if ($Vllm) {
    $services += "vllm"
}
if ($useJupyter) {
    $services += "jupyter"
}

# Load env file
foreach ($line in Get-Content $envFile) {
    if ($line -match '^\s*([^#][^=]+)=(.*)$') {
        [System.Environment]::SetEnvironmentVariable($matches[1].Trim(), $matches[2].Trim(), 'Process')
    }
}

# Check SSH agent
$sshFlag = @()
try {
    $null = & ssh-add -l 2>&1
    if ($LASTEXITCODE -eq 0) {
        $sshFlag = @("--ssh", "default")
    }
} catch {
    Write-Host "SSH agent not running. Proceeding without SSH."
}

New-Item -ItemType Directory -Force -Path "..\modelplane-flights" | Out-Null
New-Item -ItemType Directory -Force -Path "mlruns" | Out-Null
New-Item -ItemType Directory -Force -Path "flightpaths\.cache" | Out-Null

docker compose down @services
docker compose build @sshFlag @services
docker compose up @detached @services
