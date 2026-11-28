# Carrega lotes de demonstracao para a tela do operador.
# Use com a API no ar e o banco LIMPO (as fileiras F01 a F05 nao podem estar ocupadas).
# Executar no PowerShell, na raiz do projeto:  .\docs\carregar-demo.ps1   (sem -Api, ele acha a API sozinho)
param([string]$Api = '')   # vazio = procura sozinho (https://localhost:8443 ou http://localhost:8080)

# Aceita o certificado autoassinado do perfil https (script de demonstracao local: use so contra a sua API).
if ($PSVersionTable.PSVersion.Major -ge 6) {
    $PSDefaultParameterValues['Invoke-WebRequest:SkipCertificateCheck'] = $true
    $PSDefaultParameterValues['Invoke-RestMethod:SkipCertificateCheck'] = $true
} else {
    if (-not ('CmTrustAll' -as [type])) {
        Add-Type @"
using System.Net;
using System.Security.Cryptography.X509Certificates;
public class CmTrustAll : ICertificatePolicy {
    public bool CheckValidationResult(ServicePoint sp, X509Certificate c, WebRequest r, int p) { return true; }
}
"@
    }
    [System.Net.ServicePointManager]::CertificatePolicy = New-Object CmTrustAll
    [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
}

# Sem -Api, procura sozinho a API no ar: primeiro https://localhost:8443 (iniciar.bat), depois http://localhost:8080.
if (-not $Api) {
    foreach ($candidato in @('https://localhost:8443', 'http://localhost:8080')) {
        try { Invoke-WebRequest -Uri "$candidato/health" -UseBasicParsing -TimeoutSec 4 | Out-Null; $Api = $candidato; break } catch { }
    }
    if (-not $Api) {
        Write-Host 'Nao encontrei a API no ar (testei https://localhost:8443 e http://localhost:8080). Suba com o iniciar.bat e tente de novo.' -ForegroundColor Red
        return
    }
    Write-Host "API encontrada em $Api"
}
$u = $Api
$lotes = @(
  '{"codigoQr":"LOT201","produto":"Resina Cristal","fileira":"F01","quantidade":1000,"dataEntrada":"2026-08-01","validade":"2027-08-01"}',
  '{"codigoQr":"LOT202","produto":"Resina Cristal","fileira":"F02","quantidade":800,"dataEntrada":"2026-09-01","validade":"2027-09-01"}',
  '{"codigoQr":"LOT203","produto":"Aditivo Azul","fileira":"F03","quantidade":500,"dataEntrada":"2026-07-01","validade":"2026-09-30"}',
  '{"codigoQr":"LOT204","produto":"Aditivo Azul","fileira":"F04","quantidade":400,"dataEntrada":"2026-09-15","validade":"2027-03-15"}',
  '{"codigoQr":"LOT205","produto":"Aditivo Vermelho","fileira":"F05","quantidade":300,"dataEntrada":"2026-10-01","validade":"2027-04-01"}'
)
foreach ($l in $lotes) {
  try {
    $r = Invoke-RestMethod -Method Post -Uri "$u/api/lotes" -ContentType "application/json" -Body $l
    "Criado: $($r.codigoQr)"
  } catch {
    # Pega a mensagem que a API devolveu (o texto padrao do Windows so diz "Solicitacao Incorreta").
    $msg = $_.ErrorDetails.Message
    if (-not $msg -and $_.Exception.Response) {
        try { $msg = (New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())).ReadToEnd() } catch { }
    }
    if (-not $msg) { $msg = $_.Exception.Message }
    $cod = ($l | ConvertFrom-Json).codigoQr
    if ($msg -match 'existe um lote') { "Ja existia: $cod (lote ja carregado antes)" }
    elseif ($msg -match 'ocupada') { "Fileira ocupada para $cod (ja ha outro lote nela): $msg" }
    else { "Falhou ($cod): $msg" }
  }
}
"Pronto. Abra $Api/ no navegador. Para zerar e recarregar: pare a API, apague a pasta do banco (veja o README, Zerar o banco) e rode de novo."
