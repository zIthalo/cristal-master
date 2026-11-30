# Inicia o Cristal Master em HTTPS (necessario para a camera do celular ler QR Code), libera o firewall,
# abre o navegador no PC e mostra um QR Code com o endereco para abrir no celular.
# Uso: duplo clique em iniciar.bat  ou  powershell -ExecutionPolicy Bypass -File iniciar.ps1
# Por padrao usa o banco H2 embutido (nao precisa de MySQL). Para usar o MySQL: iniciar.bat -Banco mysql
# (MySQL ligado e, se o root tiver senha, defina DB_SENHA ou use o .env; veja o README).
param([ValidateSet('h2','mysql')][string]$Banco = 'h2')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

# 1) Java: precisa ser um JDK de 17 a 25. Versoes mais novas (ex.: 27) ainda nao funcionam com o Lombok do projeto
# ("ExceptionInInitializerError ... EndPosTable"). Ordem: JAVA_HOME, PATH, pastas comuns de instalacao, pasta jdk\ do
# projeto e, por ultimo, oferece baixar um JDK 17 portatil.
# Obs.: o "java -version" escreve na saida de erro; por isso a checagem roda com Continue (com Stop o PowerShell
# 5.1 lancaria excecao e a versao apareceria como 0).
$VERSAO_MIN = 17
$VERSAO_MAX = 25

function InfoJava([string]$exe) {
  $antes = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try { $saida = ((& $exe -XshowSettings:properties -version 2>&1 | ForEach-Object { "$_" }) -join "`n") } catch { $saida = '' }
  $ErrorActionPreference = $antes
  $v = 0; $pasta = ''
  if ($saida -match 'java\.specification\.version = (\d+)(\.(\d+))?') {
    if ($Matches[1] -eq '1') { $v = [int]$Matches[3] } else { $v = [int]$Matches[1] }
  }
  if ($saida -match 'java\.home = ([^\r\n]+)') { $pasta = $Matches[1].Trim() }
  return @{ Versao = $v; Pasta = $pasta }
}

$script:javaExe = $null
$script:info = $null
function Testar([string]$exe, [string]$origem) {
  if (-not $exe -or -not (Test-Path $exe)) { return $false }
  $i = InfoJava $exe
  $temJavac = $false
  if ($i.Pasta) { $temJavac = Test-Path (Join-Path $i.Pasta 'bin\javac.exe') }
  if ($i.Versao -ge $VERSAO_MIN -and $i.Versao -le $VERSAO_MAX -and $temJavac) {
    $real = Join-Path $i.Pasta 'bin\java.exe'
    if (-not (Test-Path $real)) { $real = $exe }
    $script:javaExe = $real
    $script:info = $i
    $env:JAVA_HOME = $i.Pasta   # o mvnw usa o JAVA_HOME (so nesta janela)
    return $true
  }
  if ($i.Versao -eq 0) { $motivo = 'nao consegui ler a versao' }
  elseif (-not $temJavac) { $motivo = "Java $($i.Versao) sem compilador (e um JRE, nao um JDK)" }
  else { $motivo = "Java $($i.Versao) fora da faixa $VERSAO_MIN a $VERSAO_MAX" }
  Write-Host "Ignorando $origem : $motivo." -ForegroundColor Yellow
  return $false
}

function AcharJdkLocal {
  $pasta = Get-ChildItem 'jdk' -Directory -ErrorAction SilentlyContinue |
    Where-Object { Test-Path (Join-Path $_.FullName 'bin\java.exe') } | Select-Object -First 1
  if ($pasta) { return (Join-Path $pasta.FullName 'bin\java.exe') }
  return $null
}

$achou = $false
if ($env:JAVA_HOME) { $achou = Testar (Join-Path $env:JAVA_HOME 'bin\java.exe') "JAVA_HOME ($env:JAVA_HOME)" }
if (-not $achou) {
  $cmd = Get-Command java -ErrorAction SilentlyContinue
  if ($cmd) { $achou = Testar $cmd.Source 'o java do PATH' }
}
if (-not $achou) {
  $raizes = @('C:\Program Files\Java', 'C:\Program Files\Eclipse Adoptium', 'C:\Program Files\Zulu', 'C:\Program Files\Microsoft',
              'C:\Program Files\Amazon Corretto', 'C:\Program Files\OpenJDK', 'C:\Program Files\BellSoft', 'C:\Program Files\Semeru')
  foreach ($raiz in $raizes) {
    if ($achou) { break }
    if (-not (Test-Path $raiz)) { continue }
    foreach ($pasta in (Get-ChildItem $raiz -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)) {
      if ($achou) { break }
      $cand = Join-Path $pasta.FullName 'bin\java.exe'
      if (Test-Path $cand) { $achou = Testar $cand $pasta.FullName }
    }
  }
}
if (-not $achou) { $achou = Testar (AcharJdkLocal) 'o JDK da pasta jdk\' }
if (-not $achou) {
  Write-Host "Nao encontrei um JDK de $VERSAO_MIN a $VERSAO_MAX neste computador." -ForegroundColor Yellow
  $resp = Read-Host 'Baixar um JDK 17 portatil para a pasta jdk\ do projeto (cerca de 190 MB; sem instalar, sem Administrador)? (S/N)'
  if ($resp -match '^[sSyY]') {
    $anterior = $ProgressPreference
    try {
      $ProgressPreference = 'SilentlyContinue'
      [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
      New-Item -ItemType Directory -Force -Path 'jdk' | Out-Null
      $zipJdk = Join-Path (Resolve-Path 'jdk').Path 'jdk17.zip'
      Write-Host 'Baixando o JDK 17 (pode levar alguns minutos)...'
      Invoke-WebRequest -Uri 'https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse?project=jdk' -OutFile $zipJdk -UseBasicParsing
      Write-Host 'Extraindo...'
      Expand-Archive -Path $zipJdk -DestinationPath 'jdk' -Force
      Remove-Item $zipJdk -Force -ErrorAction SilentlyContinue
    } catch {
      Write-Host "Nao foi possivel baixar o JDK: $($_.Exception.Message)" -ForegroundColor Red
      Write-Host 'Se a rede bloqueia o download, baixe o zip em https://adoptium.net (Temurin 17, Windows x64, .zip) e extraia em jdk\ dentro do projeto.'
      exit 1
    } finally { $ProgressPreference = $anterior }
    $achou = Testar (AcharJdkLocal) 'o JDK baixado'
  }
}
if (-not $achou) {
  Write-Host "Sem um JDK de $VERSAO_MIN a $VERSAO_MAX nao da para rodar. Instale o JDK 17 ou 21 (ou aponte o JAVA_HOME para a pasta real dele; confira antes se ela existe)." -ForegroundColor Red
  exit 1
}
$javaExe = $script:javaExe
$info = $script:info
Write-Host "Java: $javaExe (versao $($info.Versao))"

# 2) Endereco do computador na rede (o celular acessa por ele). Prefere a placa que tem gateway (a do Wi-Fi/rede),
# para nao pegar adaptador virtual (VirtualBox, WSL, Docker).
$ip = $null
try {
  $ip = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -ne $null -and $_.IPv4Address } |
    Select-Object -First 1 -ExpandProperty IPv4Address | Select-Object -First 1 -ExpandProperty IPAddress
} catch { $ip = $null }
if (-not $ip) {
  $ip = Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 1 -ExpandProperty IPAddress
}
if (-not $ip) { $ip = '127.0.0.1' }

# 3) Certificado autoassinado (so na primeira vez; apague a pasta certs\ se o IP do computador mudar)
$cert = 'certs\cristalmaster.p12'
if (-not (Test-Path $cert)) {
  New-Item -ItemType Directory -Force -Path certs | Out-Null
  $keytool = Join-Path $info.Pasta 'bin\keytool.exe'
  if (-not (Test-Path $keytool)) { $keytool = 'keytool' }
  & $keytool -genkeypair -alias cristalmaster -keyalg RSA -keysize 2048 -validity 825 `
    -storetype PKCS12 -keystore $cert -storepass cristalmaster -dname 'CN=Cristal Master' `
    -ext "SAN=dns:localhost,ip:127.0.0.1,ip:$ip"
  if ($LASTEXITCODE -ne 0) { Write-Host 'Falha ao gerar o certificado.' -ForegroundColor Red; exit 1 }
}

# 4) Programa (.jar): compila se nao existir, se estiver desatualizado (pom.xml ou src mais novos) ou se NAO for
# executavel (um build interrompido deixa o .jar simples, sem o empacotamento do Spring Boot: "no main manifest").
$jar = 'target\cristalmaster-0.0.1-SNAPSHOT.jar'

function JarExecutavel([string]$caminho) {
  try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path $caminho).Path)
    try {
      $entrada = $zip.GetEntry('META-INF/MANIFEST.MF')
      $leitor = New-Object System.IO.StreamReader($entrada.Open())
      $texto = $leitor.ReadToEnd()
      $leitor.Close()
    } finally { $zip.Dispose() }
    return ($texto -match 'Main-Class:')
  } catch { return $false }
}

$refazer = -not (Test-Path $jar)
if (-not $refazer) {
  $jarInfo = Get-Item $jar
  if ($jarInfo.LastWriteTime -lt (Get-Item 'pom.xml').LastWriteTime) {
    $refazer = $true
  } elseif (-not (JarExecutavel $jar)) {
    Write-Host 'O .jar existente nao e executavel (empacotamento incompleto). Vou gerar de novo.' -ForegroundColor Yellow
    $refazer = $true
  } else {
    $maisNovo = Get-ChildItem 'src' -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($maisNovo -and $maisNovo.LastWriteTime -gt $jarInfo.LastWriteTime) { $refazer = $true }
  }
}
if ($refazer) {
  Write-Host 'Gerando o programa (pode levar alguns minutos)...'
  if (Test-Path $jar) {
    try { Remove-Item $jar -Force -ErrorAction Stop }
    catch {
      Write-Host 'Nao consegui apagar o .jar antigo: ele esta em uso. Feche outras janelas do Cristal Master e tente de novo.' -ForegroundColor Red
      exit 1
    }
  }
  & .\mvnw.cmd -q package "-Dmaven.test.skip=true"
  if ($LASTEXITCODE -ne 0) { Write-Host 'O build falhou. Veja o README (secao Problemas comuns).' -ForegroundColor Red; exit 1 }
  if (-not (Test-Path $jar) -or -not (JarExecutavel $jar)) {
    Write-Host 'O build terminou, mas o .jar gerado nao e executavel. Rode .\mvnw.cmd clean package "-Dmaven.test.skip=true" e veja se algum erro aparece na etapa repackage.' -ForegroundColor Red
    exit 1
  }
}

# 4b) Banco H2: o OneDrive costuma travar o arquivo do banco ("The file is locked"). Se o projeto esta dentro do
# OneDrive, o banco passa a ficar em %LOCALAPPDATA%\CristalMaster (a menos que DB_ARQUIVO ja esteja definida).
if (-not $env:DB_ARQUIVO -and $Banco -eq 'h2' -and $PSScriptRoot -like '*OneDrive*') {
  $pastaDb = Join-Path $env:LOCALAPPDATA 'CristalMaster'
  New-Item -ItemType Directory -Force -Path $pastaDb | Out-Null
  $env:DB_ARQUIVO = ((Join-Path $pastaDb 'cristalmaster') -replace '\\', '/')
  Write-Host "Projeto dentro do OneDrive: o banco fica em $pastaDb (fora da sincronizacao)." -ForegroundColor Yellow
}

# 4c) Ja existe um Cristal Master rodando (outra janela, VS Code, Eclipse...)? Ele segura o banco e a porta.
$outros = @()
try {
  $outros = @(Get-CimInstance Win32_Process -Filter "Name='java.exe'" -ErrorAction Stop |
    Where-Object { $_.CommandLine -like '*cristalmaster*' })
} catch { $outros = @() }
if ($outros.Count -gt 0) {
  Write-Host 'Ja existe um Cristal Master rodando e ele esta segurando o banco/a porta:' -ForegroundColor Yellow
  foreach ($o in $outros) { Write-Host "  PID $($o.ProcessId)" }
  $resp = Read-Host 'Encerrar esse(s) programa(s) e continuar? (S/N)'
  if ($resp -match '^[sSyY]') {
    foreach ($o in $outros) { Stop-Process -Id $o.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Seconds 2
  } else {
    Write-Host 'Encerre o outro programa (Ctrl + C na janela dele ou botao Stop da IDE) e rode de novo.' -ForegroundColor Red
    exit 1
  }
}

# 5) Firewall: libera a porta 8443 para o celular (so na primeira vez; o Windows pede permissao de Administrador)
$regra = $null
try { $regra = Get-NetFirewallRule -DisplayName 'Cristal Master' -ErrorAction Stop } catch { $regra = $null }
if (-not $regra) {
  Write-Host 'Liberando a porta 8443 no firewall para o celular (aceite o pedido de permissao do Windows)...' -ForegroundColor Yellow
  $cmdFw = "New-NetFirewallRule -DisplayName 'Cristal Master' -Direction Inbound -Protocol TCP -LocalPort 8443 -Action Allow -Profile Any | Out-Null"
  try {
    Start-Process powershell -Verb RunAs -Wait -WindowStyle Hidden -ArgumentList @('-NoProfile', '-Command', $cmdFw)
  } catch {
    Write-Host 'Nao foi possivel liberar a porta. Se o celular nao abrir, rode como Administrador:' -ForegroundColor Yellow
    Write-Host '  New-NetFirewallRule -DisplayName "Cristal Master" -Direction Inbound -Protocol TCP -LocalPort 8443 -Action Allow -Profile Any'
  }
}

# 6) Pagina de acesso com o QR Code do endereco do celular (gerada em certs\acesso.html)
$urlCelular = "https://$ip`:8443/"
$urlPc = 'https://localhost:8443/'
$paginaAcesso = $null
try {
  $modelo = Get-Content -Raw -Encoding UTF8 'docs\acesso-modelo.html'
  $paginaAcesso = Join-Path (Resolve-Path 'certs').Path 'acesso.html'
  $conteudo = $modelo.Replace('__URL_CELULAR__', $urlCelular).Replace('__URL_PC__', $urlPc)
  Set-Content -Path $paginaAcesso -Value $conteudo -Encoding UTF8
} catch { $paginaAcesso = $null }

Write-Host ''
Write-Host "No celular (mesmo Wi-Fi), abra:  $urlCelular" -ForegroundColor Green
Write-Host "No computador:                   $urlPc"
Write-Host 'Aviso de certificado: toque/clique em Avancado e continue.'
Write-Host 'Para encerrar: Ctrl + C ou feche esta janela.'
Write-Host ''

# 7) Sobe a API e, quando a porta 8443 abrir, abre o navegador (site + pagina com o QR Code)
$perfis = 'https'
if ($Banco -eq 'mysql') { $perfis = 'https,mysql' }
Write-Host "Banco: $Banco"
Write-Host 'Iniciando o sistema...'
$proc = Start-Process -FilePath $javaExe -ArgumentList @('-jar', $jar, "--spring.profiles.active=$perfis") -NoNewWindow -PassThru
$null = $proc.Handle
$pronto = $false
for ($t = 0; $t -lt 180; $t++) {
  if ($proc.HasExited) { break }
  try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect('127.0.0.1', 8443)
    $tcp.Close()
    $pronto = $true
    break
  } catch { Start-Sleep -Milliseconds 500 }
}
if ($pronto) {
  Write-Host ''
  Write-Host 'Sistema no ar! Abrindo o navegador...' -ForegroundColor Green
  Start-Process $urlPc
  if ($paginaAcesso) { Start-Sleep -Seconds 1; Start-Process $paginaAcesso }
} else {
  Write-Host ''
  Write-Host 'O sistema encerrou antes de ficar pronto. Veja a mensagem de erro acima (README, secao Problemas comuns).' -ForegroundColor Red
}
$proc.WaitForExit()
