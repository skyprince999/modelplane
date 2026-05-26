param(
    [switch]$d
)

$detached = @()
if ($d) {
    $detached = @("-d")
}

# Load env file
foreach ($line in Get-Content ".env.jupyteronly") {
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

docker compose down jupyter
docker compose build @sshFlag jupyter
docker compose up @detached jupyter
