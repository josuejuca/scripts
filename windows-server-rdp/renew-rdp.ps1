$PSTools = "C:\PSTools\PsExec.exe"
$Registro = "HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\RCM\GracePeriod"
$LogDir = "C:\PSTools\logs"
$Log = Join-Path $LogDir "rdp.txt"

# Cria a pasta de logs se não existir
if (!(Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

function Write-Log {
    param([string]$Mensagem)

    Add-Content -Path $Log -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | $Mensagem"
}

Write-Log "=================================================="
Write-Log "Início da execução"
Write-Log "Usuário: $env:USERNAME"
Write-Log "Computador: $env:COMPUTERNAME"
Write-Log "Registro: $Registro"

# Verifica se o PsExec existe
if (!(Test-Path $PSTools)) {
    Write-Log "ERRO: PsExec não encontrado em $PSTools"
    exit 1
}

try {

    Write-Log "Executando comando..."

    $resultado = & $PSTools -accepteula -s reg delete $Registro /f 2>&1

    Write-Log "ExitCode: $LASTEXITCODE"

    if ($resultado) {
        $resultado | ForEach-Object {
            Write-Log $_
        }
    }

}
catch {
    Write-Log "ERRO: $($_.Exception.Message)"
}

# Reinicia o serviço
try {

    Restart-Service TermService -Force -ErrorAction Stop

    Write-Log "Serviço TermService reiniciado."

}
catch {

    Write-Log "Falha ao reiniciar TermService."
    Write-Log $_.Exception.Message

}

Write-Log "Fim da execução"
Write-Log ""
