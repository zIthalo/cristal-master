# AI_LOG: Registro de uso de IA

Este arquivo reúne dois registros, sem exclusões: **Parte 1**, o registro da equipe por aula (Aulas 02 a 05), e **Parte 2**, o registro dos prompts enviados ao Claude durante o desenvolvimento. Novas entradas são sempre adicionadas ao final.

---

# Parte 1: Registro da equipe (Aulas 02 a 05)

## Registro de uso de IA

Os prompts enviados à IA durante o desenvolvimento ficam registrados em [`AI_LOG.md`](AI_LOG.md).
Aula 02 - Escopo e Setup
Data

16/10/2026

Prompt enviado à IA

Qual arquitetura utilizar para um MVP de controle descentralizado de estoque FIFO para uma indústria de transformação de plásticos?

Resposta resumida da IA

Foi sugerida uma arquitetura baseada em:

Spring Boot
Maven
MySQL
API REST
PWA para acesso por dispositivos móveis
Controle de lotes por QR Code
Implementação de regras FIFO

Também foi recomendado limitar o escopo do MVP para garantir a entrega dentro do tempo disponível da disciplina.

Decisão da equipe

Foi decidido utilizar:

Java 21
Spring Boot
Maven
MySQL
Hibernate/JPA

O escopo foi reduzido para focar apenas nas funcionalidades essenciais de controle FIFO, evitando implementar autenticação avançada, recuperação de senha e integrações externas nesta fase.

Atividades realizadas
Criação do repositório Git.
Criação do README.md.
Estrutura inicial do projeto Spring Boot.
Configuração do banco de dados MySQL.
Criação do banco cristalmaster.
Configuração do Hibernate para criação automática das tabelas.
Aula 03 - Modelagem de Dados e Mock Industrial
Data

16/10/2026

Prompt enviado à IA

Como modelar um banco de dados simples para um MVP de controle FIFO sem criar uma estrutura excessivamente complexa?

Resposta resumida da IA

Foi sugerida uma modelagem enxuta composta por poucas entidades focadas no processo principal:

Produto
Lote
Movimentação

A recomendação foi manter entre 3 e 5 tabelas para atender ao escopo do MVP.

Decisão da equipe

A equipe decidiu adotar uma modelagem simplificada para acelerar o desenvolvimento do backend e permitir a futura integração com o frontend.

Entidades criadas
Produto

Representa os materiais armazenados no estoque.

Campos:

id
sku
nome
Lote

Representa os lotes físicos controlados pelo FIFO.

Campos:

id
codigoQr
fileira
qtdInicial
qtdAtual
Movimentacao

Representa entradas e saídas de estoque.

Campos:

id
tipo
quantidade
dataHora
Atividades realizadas
Criação das entidades JPA.
Configuração das anotações @Entity.
Criação automática das tabelas pelo Hibernate.
Validação da conexão com o MySQL.
Teste de inicialização do Spring Boot.
Resultado obtido

Tabelas criadas automaticamente:

Plain Text
perfis
produtos
lotes
movimentacoes
Dificuldades e correções

Durante a validação da aplicação houve conflito na porta:

Plain Text
8080 already in use

Entretanto, verificou-se que o Hibernate conseguiu criar as tabelas normalmente antes da interrupção da aplicação.

Próximos Passos
Construção do mock industrial.
Geração de dados simulados para lotes.
Criação de cenários normais e cenários com violação de FIFO.
Desenvolvimento dos repositories e services.
Aula 03 - Mock Industrial
Prompt enviado à IA
"Como criar um mock industrial simples para um sistema de controle FIFO utilizando a estrutura atual do projeto?"

Resposta resumida da IA
Foi sugerida a criação de um arquivo JSON contendo registros simulados de lotes, contemplando situações normais e situações de anomalia para validação da lógica de negócio.

Decisão da equipe
Optou-se por utilizar um arquivo JSON dentro da pasta mock para representar os dados simulados do sistema, evitando aumentar a complexidade do MVP com scripts de geração automática neste momento.

Implementação realizada
Arquivo criado:

mock/dados-mock.json

O arquivo contém:

Lotes em situação normal.
Simulação de saída regular de estoque.
Caso de violação FIFO.
Caso de lote vencido.
Resultado
O mock permite validar cenários industriais sem necessidade de integração com equipamentos reais ou ambiente produtivo.
Aula 05 - Regra de Negócio FIFO
Prompt enviado à IA
"Como implementar uma primeira versão da regra FIFO para validar se o lote selecionado corresponde ao lote esperado?"

Resposta resumida da IA
Foi sugerida a criação de um serviço responsável por validar a saída dos lotes, aplicando a lógica FIFO e tratando cenários de erro.

Decisão da equipe
Foi criada a classe FifoService contendo a função validarSaida(), responsável por verificar se o lote selecionado corresponde ao lote esperado.

Casos testados
Caso normal:

LOT001 → LOT001

Resultado:

FIFO OK

Caso anômalo:

LOT001 → LOT005

Resultado:

FIFO VIOLADO

Caso de erro:

null → LOT001

Resultado:

Erro: lote inválido

Resultado
A lógica central de validação FIFO foi implementada e executada com sucesso através de testes em terminal.
Evidência dos Testes
Saída obtida no terminal:

=== CASO NORMAL === FIFO OK

=== CASO ANOMALIA === FIFO VIOLADO

=== CASO ERRO === Erro: lote inválido

---

# Parte 2: Registro dos prompts enviados ao Claude

# AI_LOG: Registro de prompts

Registro cronológico dos prompts enviados à IA (Claude) durante o desenvolvimento.
Novas entradas são **adicionadas ao final**; nenhuma entrada anterior é removida.

---

## Prompt 1 (12/10/2026)

**Prompt enviado:**

> Estamos desenvolvendo um sistema de controle de estoque para o almoxarifado da Cristal Master, uma indústria que trabalha com resinas e aditivos. Ele é um PWA mobile, ou seja, um aplicativo web que o operador abre direto no celular, sem instalar nada de loja, e que usa a câmera para ler QR Codes dos lotes.
>
> **O problema que ele resolve**
> O almoxarifado tem dois problemas ligados:
> 1. O FIFO (primeiro a entrar, primeiro a sair) é quebrado. Os pallets de resina, de cerca de 1.000 kg, ficam em fileiras profundas no chão. Com pressa, o operador de empilhadeira pega o pallet mais fácil de alcançar (o da frente, mais novo) e deixa os antigos no fundo, até vencerem.
> 2. O saldo do sistema não bate com a realidade. As movimentações são anotadas em fichas de papel e só são digitadas no ERP, em computadores fixos, no fim do turno. Nesse intervalo, o estoque registrado e o estoque real ficam diferentes (os "furos de estoque").
>
> **Como o sistema ataca isso**
> * O app indica qual lote e qual posição do piso devem sair primeiro, antes mesmo de o operador pegar o material.
> * O operador lê o QR Code do lote. Se for o lote errado (fora de ordem, vencido ou com quantidade acima do saldo), o sistema bloqueia e registra a tentativa.
> * Toda movimentação é gravada na hora, sem ficha de papel e sem digitação em lote.
> * Cada fileira do piso recebe um código (ex.: `F01`) e um único lote por vez, sinalizado com fita ou tinta no chão. Isso cumpre a restrição do desafio de não gastar com estrutura física, como porta-pallets.
>
> Quero desenvolver este software. Estou com uma estrutura de pastas e quero uma ajuda.
>
> No arquivo AI.log quero que você insira os novos prompts enviados à você sem excluir os demais, analise a estrutura de cada arquivo e documento e siga conforme. Preciso que vá atualizando o arquivo readme também.
>
> Verifique se nestes arquivos encaminhados já possuimos o SpringBoot. Preciso criar um banco de dados e fazer a conexão. Quero também fazer um teste manualmente, então preciso que me ensine a fazer pois vou apresentar.

**Análise da estrutura enviada:**

- `pom.xml`: Spring Boot **4.1.1**, Java 21, dependências `starter-data-jpa`, `starter-webmvc`, `mysql-connector-j` (runtime), `lombok` e starters de teste. **O Spring Boot já está presente.**
- `application.properties`: continha apenas `spring.application.name`. **Faltava a configuração do datasource.**
- `CristalmasterApplication.java` e `CristalmasterApplicationTests.java`: classes geradas pelo Initializr (o teste `contextLoads` exige banco ativo).
- `AI_LOG.md` e `dados-mock.json`: vazios.
- `README.md`: texto padrão do VS Code, sem informação do projeto.
- `.class`, `HELP.md`, `NEWLY_CREATED_BY_SPRING_INITIALIZR`: artefatos gerados (os `.class` ficam em `target/`, ignorado pelo Git; o arquivo marcador pode ser apagado).
- `_gitignore` / `_gitattributes`: precisam ser renomeados para `.gitignore` / `.gitattributes`.
- `maven-wrapper.properties`: deve ficar em `.mvn/wrapper/`.

**Ações realizadas:**

- `src/main/resources/application.properties`: configurada conexão MySQL via variáveis de ambiente (com padrões de desenvolvimento), JPA `ddl-auto=update`.
- `src/main/java/br/com/cristalmaster/controller/HealthController.java`: endpoint `GET /api/health` que valida a conexão com o banco.
- `docs/banco.sql`: script de criação do banco `cristalmaster` e do usuário `cristal`.
- `docs/GUIA_TESTE_MANUAL.md`: roteiro de teste manual e teste negativo para a apresentação.
- `README.md`: reescrito com contexto do problema, solução, stack, estrutura, execução e roadmap.
- `AI_LOG.md`: este registro.

**Observação:** o arquivo foi tratado como `AI_LOG.md` (nome presente na estrutura), embora o prompt cite "AI.log". O código não foi compilado nem executado no ambiente da IA (sem acesso ao repositório Maven); a validação deve ser feita seguindo o guia.

---

## Prompt 2 (12/10/2026)

**Prompt enviado:**

> Verifique e me informe se estes arquivos enviados contemplam o que se pede abaixo:
>
> 1. Implementação de Rotas Base:
>    * `GET /health`: Deve testar ativamente a conexão com o banco e retornar o status real do sistema.
>    * `POST /api/dados` ou `GET /api/exemplo`: Uma primeira rota que grave ou consulte um dado do mock criado na aula anterior.
> 2. Consolidação do Sprint 1 no `AI_LOG.md`:
>    * Registre os prompts de setup, como a IA ajudou a configurar a conexão e eventuais erros de sintaxe ou bibliotecas obsoletas geradas pelo modelo.

**Resultado da verificação:** os arquivos **não** contemplavam o pedido por completo.

- `/health`: o teste de conexão era ativo, mas a rota estava em `/api/health`.
- Rota de dados: inexistente. Não havia entidade, repository nem controller, e o `dados-mock.json` enviado estava vazio (0 bytes).
- `AI_LOG.md`: só continha o prompt 1, sem consolidação do Sprint 1.
- ~~Defeito no `pom.xml` (tag `<n>`)~~ **Afirmação da IA retirada:** na Prompt 6 foi verificado que o `pom.xml` enviado sempre teve `<name>cristalmaster</name>`. O defeito apontado não existia (erro de leitura da IA).

---

## Prompt 3 (12/10/2026)

**Prompt enviado:**

> faça o que se pede.

**Ações realizadas:**

- ~~`pom.xml`: corrigida a tag `<n>` para `<name>`.~~ Nenhuma correção era necessária (ver retratação no Prompt 6).
- `HealthController`: passou a responder em `GET /health` (mantido o alias `/api/health`) e inclui o campo `status`.
- Como o mock enviado estava vazio, foi **definido um modelo de Lote** e preenchido o `dados-mock.json` com 5 lotes de exemplo (um deles com validade já vencida, para demonstrar bloqueio futuro). O arquivo foi copiado para `src/main/resources/`.
- Criados: `model/Lote`, `repository/LoteRepository`, `controller/LoteController` e `config/MockDataLoader` (carrega o mock na tabela se ela estiver vazia).
- Rotas: `GET /api/exemplo` (lista em ordem FIFO), `GET /api/exemplo/{codigo}` e `POST /api/dados` (grava lote; retorna 400 para campos inválidos e 409 para código duplicado ou fileira ocupada).

---

# Consolidação do Sprint 1

## Objetivo
Subir o backend Spring Boot, conectar ao banco MySQL, expor um health check real e uma primeira rota de dados baseada em mock.

## Prompts de setup (resumo)

| # | Pedido | Resultado |
|---|--------|-----------|
| 1 | Contexto do projeto; verificar se o Spring Boot existe; criar banco, conexão e roteiro de teste manual | Confirmado Spring Boot 4.1.1 / Java 21 no `pom.xml`; configurada a conexão MySQL; criados `banco.sql`, health check e guia de teste |
| 2 | Auditar se o entregue atendia ao Sprint 1 | Identificadas lacunas (rota `/health`, rota de dados, mock vazio, log incompleto) |
| 3 | Corrigir as lacunas | Rotas, entidade, mock e correção do `pom.xml` |

## Como a IA ajudou a configurar a conexão

- Diagnóstico: o `application.properties` só tinha `spring.application.name`; faltava o datasource.
- Configuração da URL JDBC do MySQL com parâmetros `useSSL=false`, `allowPublicKeyRetrieval=true` e `serverTimezone=America/Sao_Paulo`.
- Credenciais lidas de variáveis de ambiente (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`) com padrões de desenvolvimento, para não versionar senha.
- `spring.jpa.hibernate.ddl-auto=update` para criar a tabela `lote` a partir da entidade.
- Script `docs/banco.sql` com banco `utf8mb4` e usuário dedicado (`cristal`), sem usar o root na aplicação.

## Erros de sintaxe, bibliotecas obsoletas e falhas da IA

Registro honesto: **a IA não executou o projeto** (sem Maven/MySQL no ambiente dela), então abaixo estão falhas encontradas por revisão, não erros de execução.

| Item | Tipo | Descrição | Correção |
|------|------|-----------|----------|
| `<n>` no `pom.xml` | **Falso positivo da IA** | A IA afirmou que a tag era inválida, mas o arquivo sempre teve `<name>` | Nenhuma; afirmação retirada |
| Rota `/api/health` | Divergência do requisito | O Sprint pede `/health` | Rota passou a responder em `/health` (e `/api/health`) |
| Mock vazio | Dependência ausente | `dados-mock.json` com 0 bytes | Mock definido e preenchido com 5 lotes |
| `com.fasterxml.jackson` | Biblioteca obsoleta (risco) | O Spring Boot 4 usa Jackson 3 (`tools.jackson`). Modelos costumam sugerir o pacote antigo `com.fasterxml` por causa do treinamento | `MockDataLoader` usa `tools.jackson.databind.json.JsonMapper` |
| Starters do Boot 4 | Nomenclatura (risco) | Boot 4 usa `spring-boot-starter-webmvc` (antes `-web`) e `-webmvc-test`; código antigo da internet pode apontar nomes antigos | Mantidos os nomes do `pom.xml` gerado pelo Initializr |
| Teste `contextLoads` | Comportamento | Falha se o MySQL estiver desligado | Documentado no guia de teste |
| Erro de shell da IA | Falha de ferramenta | Expansão de chaves `{a,b}` no `mkdir` não funcionou no `/bin/sh` e três arquivos não foram criados | Detectado na saída do comando e arquivos recriados |

> **Pendente de validação:** compilação e execução reais. Se houver erro ao rodar `./mvnw spring-boot:run` (versão do driver, imports do Boot 4, dialect do Hibernate), registrar aqui o log, a causa e a correção.

## Entregas do Sprint 1

- [x] Conexão com MySQL configurada
- [x] `GET /health` com teste ativo do banco
- [x] `GET /api/exemplo`, `GET /api/exemplo/{codigo}` e `POST /api/dados`
- [x] Mock carregado automaticamente na tabela `lote`
- [x] README e guia de teste atualizados
- [ ] Validação em execução real (pendente do usuário)

---

## Prompt 4 (15/10/2026)

**Prompt enviado:**

> tentei rodar o código e este erro apareceu: *(log da execução pelo VS Code com JDK 23; trecho principal abaixo)*
>
> `java.lang.ClassFormatError: Invalid method Code length 0 in class file br/com/cristalmaster/models/Lote`
> (ocorrido em "Bootstrapping Spring Data JPA repositories", antes de qualquer conexão com o banco)

**Primeiro erro real de execução do Sprint 1.**

- **Sintoma:** a aplicação inicia o Spring Boot 4.1.1 e falha ao carregar a classe `Lote`, um `.class` inválido (método com corpo vazio).
- **O que o log mostra:** a classe está no pacote `br.com.cristalmaster.models` (plural), enquanto o código entregue pela IA usa `br.com.cristalmaster.model` (singular). Ou seja, o projeto do usuário tem uma versão própria da classe.
- **Contexto:** execução pelo VS Code (classpath `target/classes`, via argfile) e com **JDK 23**, enquanto o `pom.xml` declara Java 21.
- **Causa provável (não confirmada):** `.class` corrompido/incompleto em `target/classes`, gerado pelo compilador incremental da IDE. Pode envolver o Lombok não processado e/ou o JDK 23, que desativa o processamento de anotações por padrão. Pacotes `model` e `models` coexistindo também podem deixar classes antigas em `target/`.
- **Conclusão parcial:** o erro não é de banco. O contexto do Spring sobe até o JPA, então a configuração do `application.properties` ainda não foi testada.
- **Correção sugerida:** apagar `target/` (`mvnw.cmd clean`), rodar pelo Maven (`mvnw.cmd spring-boot:run`) em vez do botão Run da IDE, limpar o workspace do Java Language Server, e padronizar um único nome de pacote (`model` ou `models`) em todos os imports. Se persistir, usar JDK 21.
- **Status:** aguardando o resultado do usuário.

---

## Prompt 5 (15/10/2026)

**Prompt enviado:**

> Vou te enviar os arquivos do novo programa feito.
>
> Preciso que me auxilie em como apresentar o programa em uma sala de aula. Não vou conseguir te enviar todos os arquivos de uma vez só então enviarei aos poucos.
>
> No primeiro momento observe os arquivos e entenda tudo sobre eles.

**Ações realizadas:**

- Nenhum arquivo novo havia sido anexado a esta mensagem; o pedido foi registrado e a IA aguarda o envio dos arquivos em partes.
- Combinado: a IA analisa cada lote de arquivos conforme chegam, mantém um mapa do projeto e só monta o roteiro de apresentação em sala quando o usuário indicar que enviou tudo.

---

## Prompt 6 (21/10/2026)

**Prompt enviado:**

> Segue a primeira leva de arquivos
>
> *(anexos: `pom_1.xml`, `mvnw_1`, `mvnw_1.cmd`, `_env.example`, `_gitignore_1`, `_gitattributes_1`, `README_1.md`)*

**Análise da 1ª leva:**

- `pom_1.xml`: idêntico ao `pom.xml` original. Já inclui `maven-compiler-plugin` com `annotationProcessorPaths` para o Lombok (relevante para o erro de `ClassFormatError` com JDK 23).
- `mvnw_1` idêntico ao original; `mvnw_1.cmd` difere só por fim de linha CRLF (esperado pelo `.gitattributes`).
- `_gitignore_1` / `_gitattributes_1`: iguais ao padrão do Initializr; **`.env` não está no `.gitignore`**.
- `_env.example`: **vazio (0 bytes)**.
- `README_1.md`: o README gerado pela IA com texto do usuário colado ao final (Sprint 1 e 2, FIFO). Ver pendências na resposta.
- Pelo README, o projeto novo usa pacotes `controllers/models/repositories/routes/services`, tabelas `produtos`, `lotes`, `movimentacoes`, `perfis` e `FifoService`/`FifoTeste`. **Esse código ainda não foi enviado.**

**Retratação:** a IA havia afirmado que o `pom.xml` tinha a tag inválida `<n>`. Verificado: nunca existiu. Entradas anteriores do log foram corrigidas.

---

## Prompt 7 (21/10/2026)

**Prompt enviado:**

> Segue a segunda leva.
>
> *(anexos: `application_1.properties`, `_env`, `_env_1`, `env.ts`, `maven-wrapper_1.properties`, `ControleDemo`, `ExemploController`, `HealthController`, `ProdutoController`, `CristalmasterApplication_1`, `Lote`, `Movimentacao`, `Perfil`, `Produto`, `ProdutoRepository`, `FifoService`, `FifoTeste`, `CristalmasterApplicationTests_1`, `dados-mock_1.json`, `AI_LOG_1.md`)*

**Análise da 2ª leva (projeto do usuário, pacotes `controllers/models/repositories/services`):**

- Entidades `Produto`, `Lote`, `Movimentacao`, `Perfil` com getters/setters manuais (sem Lombok) e tabelas `produtos`, `lotes`, `movimentacoes`, `perfis`. Sem relacionamentos entre elas; `Lote` não tem produto, data de entrada nem validade.
- Apenas `ProdutoRepository` existe (não há repositories de `Lote`, `Movimentacao` e `Perfil`).
- `HealthController` (`GET /health`) retorna o texto fixo "Sistema OK" sem consultar o banco. `ExemploController` (`GET /api/exemplo`) retorna texto fixo. `ProdutoController` tem `GET/POST /produtos` e é a única rota que lê/grava no banco.
- `FifoService` (classe simples, sem `@Service`) compara dois códigos de lote informados; não calcula o lote esperado, não verifica validade nem saldo, não registra tentativas. `FifoTeste` e `ControleDemo` são classes com `main` para demonstração em terminal.
- `dados-mock_1.json`: 7 lotes com campo `produto` (texto) e `situacao`, ambos inexistentes na entidade `Lote`. Há várias fileiras com mais de um lote (F01: LOT001, LOT002, LOT006; F03: LOT004, LOT007), contrariando a regra de um lote por fileira. O mock não é lido pela aplicação.
- `application_1.properties`: MySQL local com `root` e senha vazia, sem variáveis de ambiente.
- `env.ts` e `_env_1`: configuração de um projeto **Node.js/TypeScript** (dotenv, `DATABASE_URL`, porta 3000, banco `cristal_master`), incompatível com o projeto Spring Boot (banco `cristalmaster`, porta 8080). Aparenta ser sobra de outra implementação. `_env` está vazio.
- `AI_LOG_1.md`: log próprio do usuário por aula (02, 03, 05), com um trecho de README colado no topo e sem Aula 04.
- Duplicatas idênticas aos originais: `CristalmasterApplication_1`, `CristalmasterApplicationTests_1`, `maven-wrapper_1.properties`.

---

## Prompt 8 (21/10/2026)

**Prompt enviado:**

> Vou te encaminhar as imagens da estrutura de pastas, toda atualização que eu te solicitar você deve me entregar um arquivo .zip com os arquivos seguindo esta estrutura.
>
> *(anexos: 3 imagens da árvore de pastas do projeto `cristal-master-main`)*

**Estrutura identificada (raiz `cristal-master-main`):**

- Raiz (projeto Spring Boot): `pom.xml`, `mvnw`, `mvnw.cmd`, `.gitignore`, `.gitattributes`, `.env.example`, `README.md`, `.mvn/wrapper/`, `src/`, `target/`.
- `src/main/java/br/com/cristalmaster/`: `controllers/`, `models/`, `repositories/`, `services/`, `ControleDemo.java`, `CristalmasterApplication.java`. Não há `config/` nem `routes/` (citados no README).
- `src/main/resources/application.properties` e `src/test/java/br/com/cristalmaster/CristalmasterApplicationTests.java`.
- `docs/AI_LOG.md` e `mock/dados-mock.json` (o mock fica **fora** do classpath do Spring).
- `backend/` com `.env`, `backend/` e `src/`: aparenta ser o resquício do projeto Node/TypeScript (`env.ts`), separado do Spring Boot.

**Regra combinada:** toda atualização pedida pelo usuário será entregue em um `.zip` com os caminhos relativos à raiz do projeto, seguindo esta estrutura. Nenhum arquivo foi alterado neste prompt.

---

## Prompt 9 (21/10/2026)

**Prompt enviado:**

> Agora quero saber como funciona exatamente este programa e qual problema ele está resolvendo no momento. Gostaria também que colocasse comentários nos códigos com uma descrição do que eles fazem e inserir a informação no readme também.

**Ações realizadas:**

- Explicação do funcionamento e do problema atacado: hoje o programa detecta se o lote escolhido respeita a ordem FIFO (comparação manual de dois códigos) e tem a base de dados e a API de produtos; a regra ainda não está integrada à API/banco.
- Comentários (Javadoc e comentários de linha, em português) inseridos em 13 arquivos Java e no `application.properties`. **Nenhuma linha de código foi alterada**: verificado removendo os comentários e comparando com os originais (14 arquivos idênticos). `dados-mock.json`, `pom.xml` e `.env` não foram comentados (JSON não aceita comentários).
- Executado o `FifoTeste` no ambiente da IA: resultados `FIFO OK`, `FIFO VIOLADO` e `Erro: lote inválido`, conforme o esperado. A aplicação Spring não foi executada (sem MySQL/Maven no ambiente da IA).
- `README.md` reescrito para refletir o projeto real (pacotes `controllers/models/repositories/services`, rotas reais, tabelas, fluxo, como executar, limitações e próximos passos), substituindo a mistura anterior entre a estrutura da IA e a do usuário.
- Entrega em `.zip` seguindo a estrutura de pastas do projeto: `cristalmaster-atualizacao-comentarios.zip`.

---

## Prompt 10 (21/10/2026)

**Prompt enviado:**

> Como o usuário pode colocar o código para rodar e velo funcionando?

**Ações realizadas:**

- Explicado o passo a passo (Windows/PowerShell) para: ligar o MySQL e criar o banco `cristalmaster`, subir a API com `mvnw.cmd spring-boot:run`, ver as rotas no navegador, cadastrar produto via `Invoke-RestMethod`, conferir no MySQL e rodar a demonstração FIFO no terminal (`FifoTeste` e `ControleDemo`).
- Registrados os problemas comuns (porta 8080 ocupada, acesso negado, banco inexistente, `ClassFormatError`).
- Observação: o `curl` do README funciona no `cmd`; no PowerShell, `curl` é um apelido de outro comando, então usar `curl.exe` ou `Invoke-RestMethod`.
- Nenhum arquivo do projeto foi alterado.

---

## Prompt 11 (21/10/2026)

**Prompt enviado:**

> Há a possibilidade do sistema já criar o banco automaticamente sem ter a necessidade de ter que ligar o xampp, ligar o mysqlworkbench e fazer as queries manuais?
>
> *(anexo: trecho da resposta anterior da IA: "O Hibernate cria as tabelas, mas não cria o banco.")*

**Resposta resumida:**

- **Criar o banco automaticamente: sim.** Basta acrescentar `?createDatabaseIfNotExist=true` à URL JDBC (`spring.datasource.url`) no `application.properties`. O usuário do MySQL precisa ter permissão de criar bancos (o `root` tem). Com isso e `ddl-auto=update`, tanto o banco quanto as tabelas são criados na primeira execução.
- **Dispensar o servidor MySQL: não** com MySQL. O servidor precisa estar em execução, mas o **MySQL Workbench não é necessário** (é só um cliente) e o XAMPP serve apenas para iniciar o servidor (basta o módulo MySQL).
- Alternativas para não depender de instalação: MySQL via Docker (`compose.yaml`) ou um perfil de demonstração com banco H2 embutido (deixa de ser MySQL).
- Não testado no ambiente da IA (sem MySQL disponível). Nenhum arquivo do projeto foi alterado; oferecida a entrega em `.zip` com a mudança.

---

## Prompt 12 (21/10/2026)

**Prompt enviado:**

> Aplique a mudança da URL para dar início no mysql através do xampp, depois farei um teste com o h2.
>
> O banco de dados onde vou apresentar possui senha e a senha é senai.

**Ações realizadas:**

- `application.properties`: URL passou a `jdbc:mysql://localhost:3306/cristalmaster?createDatabaseIfNotExist=true` e a senha do `root` foi definida conforme informado pelo usuário. Comentários atualizados.
- `README.md`: removido o passo manual `CREATE DATABASE`; incluídas instruções para iniciar o MySQL pelo XAMPP e nota sobre a senha.
- Alertas passados ao usuário: (1) o XAMPP vem com `root` sem senha, então a senha configurada só funcionará no banco da apresentação; (2) a senha em arquivo versionado fica visível em repositório público; (3) o XAMPP atual usa MariaDB em vez de MySQL, compatível com o driver, mas **não testado** no ambiente da IA.
- Entrega: `cristalmaster-atualizacao-banco-automatico.zip` (`README.md` e `src/main/resources/application.properties`). O teste com H2 fica para uma próxima etapa a pedido do usuário.

---

## Prompt 13 (21/10/2026)

**Prompt enviado:**

> crie uma apresentação simples para este projeto.

**Ações realizadas:**

- Criada uma apresentação de 7 slides (artefato de slides, 16:9, com opção de baixar em PowerPoint ou PDF): capa, problema do almoxarifado, solução proposta, o que já funciona hoje, como funciona (camadas), regra FIFO em ação e próximos passos.
- O conteúdo segue o estado real do código: deixa claro que a regra FIFO ainda é manual e não está ligada à API nem ao banco.
- A apresentação não foi revisada visualmente pela IA (sem renderização no ambiente); o usuário deve percorrer os slides antes de apresentar.
- Não há arquivos novos no projeto; o `.zip` não se aplica a este pedido.

---

## Prompt 14 (21/10/2026)

**Prompt enviado:**

> No arquivo ControleDemo.java não consegui provocar o caso erro.

**Diagnóstico:** o `ControleDemo` lê os códigos com `sc.nextLine()`, que devolve texto vazio (`""`) quando o usuário só aperta Enter, nunca `null`. O `FifoService` só tratava `null` como erro, então a entrada vazia caía em `FIFO VIOLADO` (ou `FIFO OK` se os dois fossem vazios). O caso de erro só era alcançável pelo `FifoTeste`, que passa `null` direto no código.

**Correção:** `FifoService.validarSaida` passou a tratar também código vazio ou só com espaços (`isBlank()`) como `Erro: lote inválido`. Executado no ambiente da IA antes e depois: vazio → `FIFO VIOLADO` (antes) e `Erro: lote inválido` (depois); `null`, `LOT001 x LOT001` e `LOT001 x LOT005` mantiveram o resultado. README atualizado (tabela de cenários e como provocar o erro).

**Entrega:** `cristalmaster-correcao-caso-erro.zip` (`FifoService.java` e `README.md`).

---

## Prompt 15 (21/10/2026)

**Prompt enviado:**

> em breve palavras como funcionam estes testes dentro do controledemo.java?

**Resposta resumida:** o `ControleDemo` é um menu de terminal; a opção 1 lê dois códigos digitados e chama `FifoService.validarSaida`, que responde `FIFO OK`, `FIFO VIOLADO` ou `Erro: lote inválido`. Não são testes automáticos: o resultado é conferido manualmente. Nenhum arquivo alterado.

---

## Prompt 16 (21/10/2026)

**Prompt enviado:**

> CristalmasterApplication.java
>
> para que serve este arquivo?

**Resposta resumida:** é a classe principal do projeto Spring Boot: o `main` chama `SpringApplication.run`, e a anotação `@SpringBootApplication` ativa a configuração automática, varre os pacotes abaixo de `br.com.cristalmaster`, conecta ao MySQL e sobe o servidor web na porta 8080. Nenhum arquivo alterado.

---

## Prompt 17 (22/10/2026)

**Prompt enviado:**

> *(texto da Aula 06 colado: por que a API industrial precisa de validação, conceito de payload, validação por esquemas, códigos HTTP 200/201/400/422/404/500, e requisitos do "Projeto 1 – Vibração")*
>
> Com base no programa que estamos desenvolvendo precisamos dar um próximo passo seguindo estes tópicos.

**Observação sobre o enunciado:** o texto colado detalha apenas o Projeto 1 (Vibração); os requisitos do projeto de FIFO não vieram. A IA aplicou as regras gerais da aula e o exemplo de FIFO que o próprio texto traz (400 para baixa de lote novo antes do antigo; 422 para payload fora do esquema).

**Ações realizadas:**

- Validação por esquema com Bean Validation (`spring-boot-starter-validation`, adicionada ao `pom.xml`) nos DTOs `LoteRequest` e `SaidaRequest`.
- `ApiExceptionHandler` (`@RestControllerAdvice`): 422 para payload inválido/JSON ilegível, 400 para regra de negócio, 404 para lote inexistente; dado malformado não gera 500.
- Novas rotas: `GET/POST /api/lotes`, `GET /api/lotes/{codigoQr}` e `POST /api/saidas`.
- `EstoqueService`: calcula o lote esperado (mais antigo do produto, com saldo e dentro da validade), reaproveita o `FifoService`, bloqueia lote vencido, quantidade acima do saldo e FIFO violado, registrando `TENTATIVA_BLOQUEADA` (com `noRollbackFor`), e baixa o saldo com movimentação `SAIDA` na hora.
- Entidades: `Lote` ganhou `produto`, `dataEntrada` e `validade`; `Movimentacao` ganhou `codigoQr` e `motivo`.
- `docs/TESTES_API.md` com roteiro em PowerShell cobrindo 200, 201, 400, 404 e 422; README atualizado.
- **Verificação:** checagem de sintaxe com o `javac` do ambiente da IA (sem erros de sintaxe; erros de dependências ausentes são esperados). **Não compilado com Maven nem executado com MySQL**; o nome `spring-boot-starter-validation` e o comportamento no Spring Boot 4 precisam ser confirmados ao rodar.
- Entrega: `cristalmaster-aula06-validacao-http.zip`.

---

## Prompt 18 (22/10/2026)

**Prompt enviado:**

> Seguem os próximos passos que precisamos dar: *(orientações da Aula 07 coladas: construir a interface do utilizador; tecnologia visual à escolha; desenho para leitura a 2 metros com verde para normal e vermelho/amarelo para anomalias; consumir a API/mock; registrar no AI_LOG os prompts usados e os ajustes de estilo/usabilidade corrigidos manualmente; exemplos de prompts para Andon, mobile de armazém/PWA e gráficos; e a seção "O que cada um dos 5 Projetos precisa construir visualmente", da qual só o Projeto 1 (Vibração) veio no texto)*

**Observação sobre o enunciado:** a descrição visual do projeto de FIFO não veio. A IA seguiu o exemplo recomendado para "Interface Mobile de Armazém / PWA" (campo do código em destaque, nome do produto, cartão verde "Lote Correto – Baixa Autorizada" e cartão vermelho "Violação de FIFO – Lote Esperado").

**Prompt de geração efetivamente usado (resumo):** interface mobile responsiva para operador de armazém conferir lotes em modo FIFO, consumindo a API Spring Boot existente; campo de lote em destaque; quantidade; cartões de retorno verde/vermelho/amarelo; fonte grande e alto contraste; sem menus supérfluos; PWA simples.

**Decisões de tecnologia e design:**

- HTML + CSS + JavaScript puros, servidos pelo Spring Boot em `src/main/resources/static/` (sem bibliotecas e sem build; abre em `http://localhost:8080/`). PWA com `manifest.webmanifest` e `sw.js` (rede primeiro; `/api/` nunca é guardado em cache).
- Verde, vermelho e amarelo reservados ao estado do lote; o resto da tela é neutro (azul-marinho e papel). A fileira aparece como a fita amarela do piso. Resultado em faixa de largura total, vermelho pulsando (respeita "reduzir movimento"). Fonte Bahnschrift (estilo sinalização industrial) com reservas do sistema.
- Nova rota `GET /api/fifo/proximos` (lote que deve sair primeiro de cada produto), para a tela indicar o lote certo antes da retirada sem duplicar a regra no JavaScript.
- Leitura de QR pela câmera com `BarcodeDetector` (Chrome/Android), exige HTTPS ou localhost.

**Verificação feita pela IA:** sintaxe do JS e do manifest; checagem de sintaxe do Java; 17 verificações automáticas da tela com a API simulada (jsdom): estados 200, 400 FIFO, 400 vencido, 400 saldo, 404, 422, 500, sem rede, texto do servidor sem virar HTML e toque na lista preenchendo o código. **Não foi aberta em navegador real, não foi vista em celular e o backend não foi executado com Maven/MySQL.**

**Ajustes de estilo/usabilidade corrigidos manualmente (a preencher pelo aluno após testar em navegador e celular):**

- [ ] Tamanho das fontes e legibilidade a 2 metros
- [ ] Contraste dos cartões verde/vermelho/amarelo no monitor/celular usados
- [ ] Largura dos botões e campos no celular (toque com luva?)
- [ ] Funcionamento da câmera (HTTPS/`localhost`) e do botão "Ler QR"
- [ ] Textos das mensagens de bloqueio
- [ ] Outros: ______

**Entrega:** `cristalmaster-aula07-interface.zip` (12 arquivos: tela, rota nova, README, roteiro de testes e `docs/carregar-demo.ps1`).

---

## Prompt 19 (22/10/2026)

**Prompt enviado:**

> Apenas para informação. Sempre coloque o AI log dentro da pasta DOCS.

**Ações realizadas:**

- Regra registrada: o `AI_LOG.md` passa a ser entregue sempre em `docs/AI_LOG.md`.
- Como o projeto já tinha um `docs/AI_LOG.md` próprio da equipe (Aulas 02 a 05), os dois registros foram **unidos em um só arquivo, sem apagar nada**: Parte 1 (equipe, texto original) e Parte 2 (conversas com a IA, Prompts 1 a 19). Entrega: `cristalmaster-ai-log-docs.zip` com `docs/AI_LOG.md`, para extrair por cima do arquivo atual.

---

## Prompt 20 (22/10/2026)

**Prompt enviado:**

> Como rodar o arquivo?

**Resposta resumida:** pergunta interpretada como "como rodar o sistema com a interface". Passo a passo: aplicar os zips na ordem, ligar o MySQL no XAMPP, subir com `.\mvnw.cmd clean spring-boot:run`, abrir `http://localhost:8080/`, carregar os lotes de demonstração (`docs/carregar-demo.ps1`, com `-ExecutionPolicy Bypass` se o Windows bloquear) e testar os cenários verde, vermelho e amarelo. Avisos: não abrir o `index.html` com duplo clique; a senha `senai` só vale no banco da apresentação. Nenhum arquivo do projeto foi alterado.

---

## Prompt 21 (22/10/2026)

**Prompt enviado:**

> Erro no powershell: *(log do `mvnw.cmd clean spring-boot:run`)*
> Trecho principal: `Failed to execute goal ... maven-compiler-plugin:3.15.0:compile ... Fatal error compiling: error: release version 21 not supported`

**Erro real de execução (Aula 07):**

- **Sintoma:** o Maven baixou os plugins, limpou o `target`, copiou os 7 recursos (a tela em `static/`) e parou ao compilar os 23 arquivos Java com `release version 21 not supported`.
- **Causa:** o Maven estava rodando com um JDK **anterior ao 21** (o `JAVA_HOME`/`java` do PowerShell aponta para uma versão antiga). O `pom.xml` pede Java 21. Não é erro do código: a falha ocorre antes de o código ser compilado.
- **Correção sugerida:** apontar `JAVA_HOME` e o `Path` da sessão para um JDK 21 ou superior (o log anterior do usuário mostrava o JDK 23 em `C:\Program Files\Java\jdk-23`), confirmar com `.\mvnw.cmd -version` e rodar de novo; para fixar, definir `JAVA_HOME` nas variáveis de ambiente do Windows ou instalar o JDK 21.
- **Status:** aguardando o resultado do usuário. O código novo (validação, rotas, tela) ainda não foi compilado.

---

## Prompt 22 (22/10/2026)

**Prompt enviado:**

> Rodei o código .\mvnw.cmd clean spring-boot:run e funcionou.

**Resultado:** após apontar o `JAVA_HOME` para um JDK 21 ou superior, o projeto compilou e subiu. Isso resolve as dúvidas pendentes da compilação: a dependência `spring-boot-starter-validation` foi resolvida pelo Maven e os 23 arquivos Java (validação, rotas, entidades, `EstoqueService`) compilaram no Spring Boot 4.1.1.

**Ainda não confirmado (a testar pelo aluno):** comportamento das rotas com o MySQL real (roteiro em `docs/TESTES_API.md`), aparência da tela em navegador/celular e câmera. Registrar os ajustes de usabilidade no checklist do Prompt 18.

---

## Prompt 23 (22/10/2026)

**Prompt enviado:**

> Explique passo a passo como rodar os testes.

**Resposta resumida:** passo a passo de quatro conjuntos de testes: (1) automático `.\mvnw.cmd test` (só verifica se o contexto sobe; exige MySQL ligado); (2) roteiro da API em PowerShell (`docs/TESTES_API.md`: 200, 201, 400, 404, 422) com conferência das tentativas bloqueadas no banco; (3) cenários da tela (verde, vermelho e amarelo) com os lotes de `docs/carregar-demo.ps1`; (4) FIFO no terminal (`FifoTeste` e `ControleDemo`).

**Ajuste feito na documentação:** identificado que o roteiro da API e o script de demonstração usam as mesmas fileiras (F01 a F03), o que geraria erro 400 "fileira ocupada" se misturados. `docs/TESTES_API.md` passou a ter a seção "Antes de começar" (banco limpo, como apagar o banco pelo `mysql.exe` do XAMPP, dois PowerShell) e o comando de conferência das movimentações. Entrega: `cristalmaster-docs.zip` (`docs/AI_LOG.md` e `docs/TESTES_API.md`).

---

## Prompt 24 (29/10/2026)

**Prompt enviado:**

> *(orientações da Aula 08 coladas: Integração Ponta a Ponta e Checkpoint 2; consumo da API pelo frontend com `fetch`/`axios` trocando dados fixos por `GET`/`POST`; CORS no backend; indicação de carregamento e de erro de comunicação; teste do fluxo completo com o script de simulação/mock rodando em segundo plano; fechamento do Sprint 2 no `AI_LOG.md` com os prompts das Aulas 05 a 08 e os erros/alucinações da IA na integração; exemplos de prompts para CORS em FastAPI/Express e para chamar a API em JavaScript/React/Streamlit)*
>
> preciso aprontar esta tarefa. tenho o projeto em andamento

**Resposta resumida:** nenhum arquivo tinha sido anexado. A IA pediu o projeto em `.zip` e a stack (backend, frontend, simulador), porque os prompts modelo da aula pressupõem FastAPI/Express.

---

## Prompt 25 (29/10/2026)

**Prompt enviado:**

> *(print do Explorer do VS Code com a pasta `cristal-master`)*

**Resposta resumida:** a IA identificou Spring Boot/Maven (`pom.xml`, `mvnw`, `.mvn`), pediu o `.zip` e já sugeriu uma classe `CorsConfig`. **Essa primeira sugestão estava incompleta:** liberava só `/api/**` com portas fixas em `allowedOrigins`, deixando `/produtos` e `/health` de fora. Corrigida na entrega (`/**` com `allowedOriginPatterns`).

---

## Prompt 26 (29/10/2026)

**Prompt enviado:**

> Pessa para min mostrar as pastas necessárias. vou lhe mandar o readmi

**Resposta resumida:** lista de pastas a expandir e de arquivos a colar (controllers, `application.properties`, tela, mock, `AI_LOG.md`) e do que não precisava mandar (`.mvn`, `target`, `zpastaBackup`...).

---

## Prompt 27 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `README.md`)*

**Análise:** a tela já é servida pelo próprio Spring (mesma origem, o navegador nem aplica CORS) e já consome a API; o `dados-mock.json` não é lido por ninguém, então não serve como "mock rodando em segundo plano"; as tentativas bloqueadas são gravadas, mas nenhuma rota as devolve. Proposta: simulador pela API real, polling na tela e rota `GET /api/movimentacoes`.

---

## Prompt 28 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `static/index.html`)*

**Resposta resumida:** aproveitar o `#conexao` e o `#atualizado` já existentes; acrescentar a seção "Movimentações ao vivo", a faixa vermelha de erro e o "Carregando...". Pedido o `app.js`.

---

## Prompt 29 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `application.properties`)*

**Resposta resumida:** porta 8080 (padrão); senha `senai`; alerta de que `spring.jpa.show-sql=true` vai encher o console com o polling da tela e do simulador.

---

## Prompt 30 (29/10/2026)

**Prompt enviado:**

> Que mais você precisa

**Resposta resumida:** lista em ordem de prioridade: `app.js`, controllers, `Movimentacao`, `MovimentacaoRepository`, `EstoqueService`, `AI_LOG.md`, `carregar-demo.ps1`.

---

## Prompt 31 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `static/js/app.js`)*

**Ações realizadas:** primeira versão do pacote da Aula 08: `app.js` (polling a cada 3 s, tempo-limite de 5 s, "Carregando...", faixa vermelha, dados esmaecidos sem sumir, "Movimentações ao vivo", destaque e avisos para o que chega), `index.html`, `css/integracao.css`, `config/CorsConfig.java`, `controllers/MovimentacaoController.java` e `mock/simulador.ps1`. O `app.js` foi executado contra uma API simulada (DOM mínimo em Node) em 4 cenários: primeira carga, dados novos, API caindo e API voltando.

**Falha da IA:** o primeiro teste deu erro por causa do próprio teste (relógio falso disparando o temporizador errado), não do `app.js`; corrigido o teste e os 4 cenários passaram.

---

## Prompt 32 (29/10/2026)

**Prompt enviado:**

> Se precisar de mais arquivos para eu lhe mandar, me informe antes de eu anexar os arquivos no código

**Resposta resumida:** pedidos o `docs/carregar-demo.ps1` (nomes dos campos do lote) e o `static/sw.js` (cache). **A IA tinha deduzido os nomes dos campos do `POST /api/lotes` no simulador sem confirmar**; pediu o script para conferir.

---

## Prompt 33 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `docs/carregar-demo.ps1`)*

**Ações realizadas:** campos confirmados (`codigoQr`, `produto`, `fileira`, `quantidade`, `dataEntrada`, `validade`); produtos do simulador trocados pelos da demo (Resina Cristal, Aditivo Azul, Aditivo Vermelho).

**Erro da IA corrigido na revisão:** no `simulador.ps1`, o filtro para achar um lote "fora do FIFO" usava `$_` dentro de outro `Where-Object` (`$_.produto -eq $_.produto`), comparando o lote com ele mesmo (sempre verdadeiro). Removido.

---

## Prompt 34 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `static/sw.js`)*

**Resposta resumida:** o service worker já busca da rede primeiro e nunca guarda `/api/` em cache, então não atrapalha a tela nova. Incluído o `integracao.css` no cache de reserva (versão `v2`). Entrega: `aula08-integracao.zip`.

---

## Prompt 35 (29/10/2026)

**Prompt enviado:**

> onde eu acho repositories

**Resposta resumida:** `src/main/java/br/com/cristalmaster/repositories/` (ou Ctrl + P no VS Code).

---

## Prompt 36 (29/10/2026)

**Prompt enviado:**

> *(print da pasta `repositories` com `LoteRepository`, `MovimentacaoRepository` e `ProdutoRepository`)*

**Resposta resumida:** o `MovimentacaoRepository` já existia; orientado a **não** copiar o do pacote.

---

## Prompt 37 (29/10/2026)

**Prompt enviado:**

> *(conteúdo do `MovimentacaoRepository.java`)*

**Resposta resumida:** estende `JpaRepository<Movimentacao, Long>`, então o `findAll(Pageable)` usado pelo `MovimentacaoController` já existe. Tabela de onde copiar cada arquivo do pacote.

---

## Prompt 38 (29/10/2026)

**Prompt enviado:**

> Todo promp que voce recebeu e que voce receberá, voce deve preencher o arqi AI_LOG.md

**Regra registrada:** todo prompt da conversa passa a ser registrado no `docs/AI_LOG.md`. Nesta conversa os prompts foram reunidos numa tabela à parte; na entrega final (Prompt 42) foram convertidos para este formato (Prompts 24 a 42).

---

## Prompt 39 (29/10/2026)

**Prompt enviado:**

> *(print da tela parada em "Conectando", listas vazias e "Sem atualização")* Abri a tela do front end mas o banco de dados não está se conectando embora eu tenha ativado o xampp. também não está aparecendo a atualização quando pressiono o botão atualizar. Verifique, revise e corrija.

**Erro real de execução (Aula 08):**

- **Sintoma:** tela parada em "Conectando", sem "Carregando...", sem faixa de erro, e o botão Atualizar sem efeito.
- **Diagnóstico pela tela:** se o `app.js` tivesse rodado, o topo mudaria para "Servidor online/offline". Conclusão: o JavaScript não executou (arquivo não aplicado, fora de `static/js/` ou versão antiga).
- **Causa provável do banco:** o `application.properties` usa a senha `senai` (banco da apresentação) e o MySQL do XAMPP vem com o `root` sem senha, então o Spring não consegue conectar (`Access denied`).
- **Falha da IA:** a primeira entrega falhava **em silêncio** quando o `app.js` não carregava. Corrigido: o `index.html` passou a mostrar em vermelho quando o `app.js` não carrega ou dá erro; o `app.js` diferencia erro 500 (provável banco) de API desligada; cache do service worker `v3`.

---

## Prompt 40 (29/10/2026)

**Prompt enviado:**

> em que pasta fica o spring boot

**Resposta resumida:** o Spring Boot não é uma pasta à parte: a própria `cristal-master` (com o `pom.xml`) é o projeto. Classe principal `CristalmasterApplication.java`; subir com `.\mvnw.cmd spring-boot:run` ou pelo botão Run. A pasta `backend/` é resto do projeto Node antigo.

---

## Prompt 41 (29/10/2026)

**Prompt enviado:**

> retorne todos os arquivos em suas respectivas pastas em um arquivo .zip para colocarmos na máquina de outro parceiro de trabalho

**Resposta resumida:** a IA só tinha os arquivos colados na conversa, então entregou `cristal-master-aula08.zip` com os arquivos da Aula 08 nas pastas certas e avisou que **não era o projeto completo** (faltavam `pom.xml`, models, services, CSS, ícones). Orientado a compactar a pasta inteira no próprio computador ou usar o Git.

---

## Prompt 42 (29/10/2026)

**Prompt enviado:**

> *(anexo: `CristalMaster_29-10.zip`, projeto completo)* Pesso que analize novamente todos os arquivos e me retorne com a tarefa atendida para hoje que lhe mandei

**Análise do projeto completo:** nenhum arquivo da Aula 08 tinha sido aplicado ainda (`app.js` e `index.html` da Aula 07, sem `CorsConfig`, `MovimentacaoController`, `integracao.css` e simulador). Conferido no código real: as mensagens do `EstoqueService` batem com o que a tela espera; o `cadastrarLote` aceita lote já vencido (o cenário "lote vencido" do simulador funciona); o `Movimentacao` tem os campos que a rota nova devolve.

**Ações realizadas:**

- Aplicados no projeto: `CorsConfig`, `MovimentacaoController`, `app.js`, `index.html`, `integracao.css`, `sw.js`, `mock/simulador.ps1`.
- `HealthController`: `GET /health` passou a **testar a conexão com o banco** (200 ou 503 com o motivo). Era requisito do Sprint 1 e o próximo passo nº 1 do README.
- `application-xampp.properties`: perfil `xampp` (root sem senha) para rodar em casa ou na máquina do parceiro sem alterar a senha da apresentação.
- `simulador.ps1`: números negativos passados entre parênteses (`NovoLote (-200) (-1)`).
- `README.md`, `docs/TESTES_API.md` (teste 7: health, movimentações, CORS) e `docs/AULA08_INTEGRACAO.md` (roteiro e problemas comuns) atualizados.
- Consolidação do Sprint 2 escrita abaixo.

**Verificação:** classes Java novas compiladas com `javac` contra versões mínimas das classes do Spring (sem erros); `app.js` retestado nos 4 cenários. **Não executado no ambiente da IA:** o Maven Central é bloqueado ali (HTTP 403), não há MySQL nem PowerShell. A compilação completa, o MySQL e o simulador precisam ser validados pela equipe no roteiro de `docs/AULA08_INTEGRACAO.md`.

**Entrega:** `CristalMaster_29-10_aula08.zip` (projeto completo, mesma estrutura do enviado).

---

## Prompt 43 (29/10/2026)

**Prompt enviado:**

> Temos um problema. foi feito estilos no css e não esta pegando, consegues revisar

**Diagnóstico:** os dois CSS do projeto enviado (`estilo.css` e `integracao.css`) estão com a sintaxe correta (chaves e comentários fechados); os estilos novos feitos depois não foram enviados. A causa mais provável é de entrega dos arquivos, não do CSS:

- O Spring Boot serve a tela a partir da **cópia** em `target/classes/static`, feita quando a API sobe. Editar `src/main/resources/static/css/...` com a API rodando não muda o que o navegador recebe até reiniciar.
- O navegador e o service worker podiam reaproveitar o CSS antigo do cache.

**Correções:**

- `application.properties`: `spring.web.resources.static-locations=file:src/main/resources/static/,classpath:/static/` (a tela passa a ser lida direto da pasta do projeto: alterou o CSS, basta F5) e `spring.web.resources.cache.cachecontrol.no-cache=true` (o navegador sempre confere se o arquivo mudou).
- `sw.js`: busca com `cache: 'no-cache'` e versão `v4`.
- Alerta: o `integracao.css` é carregado **depois** do `estilo.css`; regra com o mesmo seletor nos dois arquivos vale a do `integracao.css`.

**Não testado no ambiente da IA** (sem Spring/navegador); validar reiniciando a API uma vez e recarregando a página.

---

# Consolidação do Sprint 2 (Aulas 05 a 08)

## Objetivo

Sair da fundação técnica (Sprint 1) para um sistema que funciona de ponta a ponta: regra FIFO de verdade na API, validação com códigos HTTP corretos, tela do operador e, no fechamento, a tela reagindo ao simulador pela API e pelo banco.

## Principais prompts do Sprint 2

| Aula | Prompt (resumo) | Resultado |
|------|-----------------|-----------|
| 05 | "Como implementar uma primeira versão da regra FIFO para validar se o lote selecionado corresponde ao lote esperado?" (Parte 1) e Prompts 6 a 16 (envio do projeto em levas, comentários, como rodar, criação automática do banco, senha `senai`, apresentação, caso de erro do `ControleDemo`) | `FifoService.validarSaida` com casos OK, VIOLADO e erro; código comentado; banco criado sozinho (`createDatabaseIfNotExist=true`); código vazio tratado como inválido |
| 06 | Prompt 17: texto da Aula 06 (validação, payload, esquemas, códigos HTTP) "com base no programa que estamos desenvolvendo" | Bean Validation (`LoteRequest`, `SaidaRequest`), `ApiExceptionHandler` (400/404/422), `EstoqueService` com FIFO, validade e saldo, `TENTATIVA_BLOQUEADA`, `docs/TESTES_API.md` |
| 07 | Prompt 18: orientações da Aula 07 (interface para leitura a 2 metros, verde/vermelho/amarelo, consumir a API); Prompts 19 a 23 (AI_LOG em `docs/`, como rodar, erro de JDK, testes) | Tela PWA em HTML/CSS/JS servida pelo Spring, `GET /api/fifo/proximos`, leitura de QR, `carregar-demo.ps1` |
| 08 | Prompts 24 a 42: orientações da Aula 08 e envio dos arquivos; tela parada em "Conectando"; projeto completo | Polling, CORS, carregando/erro, `GET /api/movimentacoes`, "Movimentações ao vivo", simulador, `/health` com teste do banco, perfil `xampp` |

## Onde a IA errou ou alucinou na integração front ↔ back

| # | Aula | Erro da IA | Como foi resolvido |
|---|------|-----------|--------------------|
| 1 | 08 | **Stack errada nos prompts modelo:** os exemplos da aula falam em FastAPI/Express e portas 3000/5173; nosso backend é Spring Boot na 8080 com a tela na mesma origem | Explicada a stack; CORS feito em Spring (`WebMvcConfigurer`) |
| 2 | 08 | **CORS incompleto:** a primeira `CorsConfig` sugerida liberava só `/api/**` e portas fixas | `addMapping("/**")` com `allowedOriginPatterns("http://localhost:*", "http://127.0.0.1:*")` |
| 3 | 08 | **Campos deduzidos sem confirmar:** o simulador foi escrito com os nomes dos campos do `POST /api/lotes` "chutados" | Conferidos com o `carregar-demo.ps1` e o `LoteRequest` antes de aplicar |
| 4 | 08 | **Bug de PowerShell:** `$_` aninhado em dois `Where-Object` no simulador (filtro sempre verdadeiro) | Filtro reescrito na revisão |
| 5 | 08 | **Falha silenciosa:** quando o `app.js` não rodava, a tela ficava parada em "Conectando" sem explicar nada | Diagnóstico em vermelho no `index.html`; mensagens diferentes para API fora, erro 500 (banco) e rota inexistente |
| 6 | 08 | **Mock que não era mock:** o `dados-mock.json` do Sprint 1 não é lido pela aplicação e está em formato antigo | Simulador pela API real (`mock/simulador.ps1`) |
| 7 | 07 | **Tela dependente do texto do erro:** a tela identifica "FIFO violado" e "Lote vencido" pelo começo da mensagem da API | Mantido e documentado; próximo passo: a API devolver um código (`FIFO_VIOLADO`) |
| 8 | 07 | **Testes só com API falsa:** as 17 verificações da Aula 07 e os 4 cenários da Aula 08 usaram API simulada; a IA nunca rodou o Spring com MySQL | Validação real pela equipe (roteiro em `docs/AULA08_INTEGRACAO.md`) |
| 9 | 06 | **Dependência não confirmada:** o nome `spring-boot-starter-validation` no Boot 4 foi sugerido sem compilar | Confirmado quando a equipe compilou (Prompt 22) |
| 10 | 05/06 | **Afirmação falsa sobre o `pom.xml`** (tag `<n>`), feita no Sprint 1 e retratada no Prompt 6 | Retratação registrada |

## O que a equipe arrumou "no braço"

- **JDK errado na compilação** (Prompt 21): `release version 21 not supported`; a equipe apontou o `JAVA_HOME` para um JDK 21+ e o projeto compilou (Prompt 22).
- **Senha do MySQL** (Prompt 39): o banco não conectava no XAMPP por causa da senha `senai`; agora há o perfil `xampp`.
- **CSS alterado que não aparecia** (Prompt 43): a tela era servida da cópia em `target/` e o navegador usava cache; agora é lida direto de `src/` e sem cache.
- **Arquivos da Aula 08 no lugar certo** (Prompts 35 a 37 e 42): conferência do `MovimentacaoRepository` existente e aplicação dos arquivos no projeto completo.

## Validação real a registrar pela equipe

- [ ] API sobe e `/health` responde `Sistema OK - banco de dados conectado`
- [ ] Tela em `http://localhost:8080/` carrega e atualiza sozinha
- [ ] Simulador rodando e a tela mostrando entradas, saídas e bloqueios ao vivo
- [ ] API parada → faixa vermelha; API de volta → faixa some
- [ ] CORS testado pelo Live Server ou pelo `curl.exe` do roteiro
- Problemas encontrados ao rodar: ______

## Entregas do Sprint 2

- [x] Regra FIFO na API com validade e saldo, bloqueio e registro da tentativa
- [x] Validação de payload e códigos HTTP (200, 201, 400, 404, 422, 503)
- [x] Tela do operador (PWA) consumindo a API, sem dados fixos
- [x] CORS, carregando e erro de comunicação
- [x] Simulador em segundo plano e tela reagindo ao vivo
- [x] `AI_LOG.md` com os prompts do Sprint 2 e os erros da IA
- [ ] Validação em execução real (pendente da equipe)

---

# Registro pós-auditoria (Fase 2, equipe Cubaltec, 05/11/2026)

Entradas adicionadas ao final, sem alterar o histórico anterior. Contexto: a auditoria deu nota 5/10 ("está funcionando, porém não está explicado como faz para rodar").

## Prompt 44 (19/11/2026)

**Prompt enviado:**

> *(anexo: `SETUP_AUDIT.md`, mais o texto da auditoria colado: nota 5/10 e o roteiro da Fase 2 com os pontos 1 a 5 e as perguntas aos autores)* Projeto aplicado II. Você é um especialista em desenvolvimento de software. Haja como um engenheiro senior. [link do repositório] Este verifique este link e encontre o arquivo AI_LOG, nele você deve preencher cada prompt passado à você. Preciso que você conserte o projeto de acordo com o que se pede neste texto que colei e no arquivo que estou te enviando.

**O que a IA fez:** leu a página principal e o `AI_LOG.md` do GitHub e constatou que a `main` pública só tinha documentação (README da stack Node/React, `schema_mvp.sql`, `simulator.js`), sem `pom.xml`, `src/` nem scripts. Sem o código, não conseguiu corrigir o projeto; entregou arquivos-modelo (README "Como executar", `.env.example`, `.gitignore`, trechos de `pom.xml` e `application.properties`) e avisou que nada foi validado por execução.

## Prompt 45 (19/11/2026)

**Prompt enviado:**

> O github foi atualizado. Verifique o link e verifique todas as pastas e arquivos

**O que a IA fez:** a página principal veio idêntica à anterior (10 commits, mesma listagem) e o GitHub bloqueia o acesso automatizado às subpastas e ao histórico. A IA informou o que conseguiu ver, levantou que o push poderia não ter chegado à `main` ou que a página estava em cache, e pediu o zip do projeto.

## Prompt 46 (19/11/2026)

**Prompt enviado:**

> O zip do projeto contém muitos arquivos. Consegue verificar?

**O que a IA fez:** o zip não tinha chegado (a pasta de uploads só tinha o `SETUP_AUDIT`). Sugeriu um zip enxuto, sem `target/`, `node_modules/`, `.git/`, `zpastaBackup/` e `backend/`, e o comando `Compress-Archive` para gerá-lo.

## Prompt 47 (19/11/2026)

**Prompt enviado:**

> *(anexo: `cristal-master.zip`)* Segue o .zip do projeto.

**Análise do projeto real (374 arquivos, 5 MB):**

- Já estavam resolvidos: `spring-boot-starter-validation` no `pom.xml` (Ponto 2); `pom.xml`, `mvnw`, `mvnw.cmd` e `.mvn/` versionados; cópia duplicada `src/main/java/br/com/cristalmaster/br/com/` removida (commit `f300023`); `docs/carregar-demo.ps1` existente (Ponto 4). As diferenças entre a pasta de trabalho e o último commit eram só de fim de linha (CRLF/LF), sem mudança de conteúdo.
- Ainda abertos: senha `senai` escrita no `application.properties` (Ponto 3); `.env.example` vazio; README sem JAVA_HOME, pasta, `.\`, explicação de perfil e de "banco criado sozinho" (Pontos 1 e 5); 96 arquivos de `zpastaBackup/` e 3 de `backend/` versionados; `wrapper/` solto na raiz; `java-upgrade/` e `.github/modernize/` (ferramenta de upgrade do Copilot) na pasta; PDF com nome corrompido (`#U2013`) na raiz.

**Correções aplicadas:**

- `application.properties`: senha e usuário por `${DB_SENHA:}` e `${DB_USUARIO:root}`, com `spring.config.import=optional:file:.env[.properties]`. O Spring Boot também aceita `SPRING_DATASOURCE_PASSWORD`. Sem nada definido, a senha é vazia (padrão do XAMPP). `application-xampp.properties`: comentário atualizado.
- `.env.example` preenchido; `.gitignore` passa a ignorar `.env`, `zpastaBackup/`, `backend/`, `java-upgrade/` e `wrapper/`.
- `README.md`: seção "Como executar" reescrita (pré-requisitos, passo a passo com `.\mvnw.cmd -v` e JAVA_HOME, senha, health, seed pelo `simulador.ps1` ou `carregar-demo.ps1`, explicação de "perfil" e de "banco criado sozinho", tabela de problemas comuns) e árvore do projeto atualizada.
- Limpeza: `zpastaBackup/`, `backend/`, `wrapper/` e `java-upgrade/` fora do pacote entregue; os dois primeiros saem do Git com `git rm -r --cached`, mediante concordância dos autores.

**Não executado no ambiente da IA:** sem acesso à internet (o Maven não baixa dependências), sem MySQL e sem PowerShell. O build e o guia precisam ser validados pela equipe em clone limpo, anotando o tempo (último item da auditoria).

---

## Prompt 48 (19/11/2026)

**Prompt enviado:**

> Agora, com base nisto, você consegue criar um executável? Este sistema deve ser utilizado em dispositivos móveis e deve ler qr codes.

**Análise:** o projeto roda como programa Java e a tela é um PWA. A leitura de QR já existia, mas só no Chrome/Android (`BarcodeDetector`) e só em HTTPS ou `localhost`, ou seja, não funcionaria em um celular acessando `http://IP:8080`.

**Ações realizadas:**

- `application-https.properties`: perfil `https` (porta 8443, certificado PKCS12 em `certs/`).
- `iniciar.ps1` e `iniciar.bat`: conferem Java 21+, descobrem o IP da rede, geram o certificado autoassinado (com `keytool`), compilam o `.jar` se ainda não existir, mostram o endereço para o celular e sobem a API.
- `app.js`: leitura de QR com *fallback* para a biblioteca jsQR (iPhone/Safari, Firefox) quando o arquivo `js/jsQR.js` existir; sem ele, o botão fica oculto como antes.
- `README.md`: seção "Uso no celular, com leitura de QR Code".

**Verificação:** a sintaxe do `app.js` e o comando `keytool` foram testados no ambiente da IA. **Não executado:** build do `.jar`, `iniciar.ps1` (sem PowerShell), HTTPS com celular real, leitura de QR em iPhone e instalação como PWA com certificado autoassinado. Não foi criado `.exe` nem `.apk`.

---

## Prompt 49 (19/11/2026)

**Prompt enviado:**

> é possível que este programa rode em mais versões do java que não sejam apenas a partir da 21? Gostaria que o programa rodasse em uma versão do java mais antiga para abranger mais tipos de usuário e para o programa rodar em mais computadores.

**Análise:** o Spring Boot 4.x exige no mínimo o Java 17. O código só usa `record` (Java 16) nos DTOs e nenhum recurso exclusivo do Java 21 foi encontrado por busca no código. Java 11 ou 8 exigiriam voltar ao Spring Boot 2.7 (sem suporte desde 2023), migrar `jakarta.*` para `javax.*` e reescrever os `record`: não recomendado.

**Ações realizadas:** `java.version` do `pom.xml` de 21 para 17; mínimo do `iniciar.ps1`, do README e do roteiro da Aula 08 atualizado para Java 17.

**Não executado:** a compilação em JDK 17 (o ambiente da IA só tem o JRE 21, sem `javac`). A equipe deve validar com um JDK 17 real.

---

## Prompt 50 (20/11/2026)

**Prompt enviado:**

> O que é necessário para simular um tipo de uso real, tanto no computador quanto no celular? Quero este passo a passo detalhado no readme.

**Análise:** lendo o código (`EstoqueService`, controllers, `app.js`, `simulador.ps1`, `carregar-demo.ps1`), a IA montou um roteiro baseado nas regras reais (vencido, saldo e FIFO, nessa ordem) e nos dados do `carregar-demo.ps1`. Encontrou também um conflito: com o perfil `https` a API deixa de responder em `http://localhost:8080`, que é o padrão dos dois scripts de carga.

**Ações realizadas:**

- `README.md`: nova seção "Simulando o uso real (computador + celular)" com requisitos, preparação, roteiro de 10 passos com o resultado esperado de cada um, carga contínua com o simulador, teste de queda da API, uso só no computador, como zerar o banco e problemas comuns no celular.
- `docs/qrcodes-demo.html` e `docs/qrcodes/*.png`: QR Codes de `LOT201` a `LOT205` e de um código inexistente (`LOT999`), gerados com OpenCV e conferidos por decodificação de volta (cada imagem lê exatamente o código esperado).
- `docs/carregar-demo.ps1` e `mock/simulador.ps1`: parâmetro `-Api` (já existia no simulador) e aceitação do certificado autoassinado quando a URL é `https://`.

**Não executado:** o roteiro completo, os scripts alterados (sem PowerShell no ambiente da IA) e a leitura dos QR Codes pela câmera de um celular. Os resultados esperados vêm da leitura do código, não de uma execução; a equipe deve conferir cada passo e corrigir a tabela se algo divergir.

---

## Prompt 51 (20/11/2026)

**Prompt enviado:**

> Qual seria uma outra alternativa para o projeto rodar sem a necessidade de utilizar um mysql ligado? Este programa não poderia criar um mysqlite para rodar sem a necessidade de ligar um mysql local para facilitar o uso de demais pessoas?

**Análise:** o código usa só JPA/Hibernate (sem SQL nativo, `@Query` ou `columnDefinition`), então é portável entre bancos. Entre os embutidos, a IA escolheu o **H2 em modo arquivo** em vez do SQLite: o H2 é um único `.jar` Java, o Hibernate já traz o dialeto e o `ddl-auto=update` funciona; o SQLite exigiria `sqlite-jdbc` e `hibernate-community-dialects` e tem limitações de `ALTER TABLE`.

**Ações realizadas:**

- `pom.xml`: dependência `com.h2database:h2` (escopo `runtime`, versão gerenciada pelo Spring Boot), mantendo o driver do MySQL.
- `application.properties`: banco padrão passa a ser H2 em arquivo (`jdbc:h2:file:./dados/cristalmaster;MODE=MySQL`); a pasta `dados/` entra no `.gitignore`.
- Novo `application-mysql.properties` (MySQL com `DB_SENHA`) e `application-xampp.properties` autossuficiente (root sem senha).
- `iniciar.ps1`/`iniciar.bat`: parâmetro `-Banco mysql` (padrão `h2`) e recompilação do `.jar` quando o `pom.xml` é mais novo.
- `README.md`: pré-requisitos, passo a passo, seção "Banco de dados", roteiro de simulação e "Zerar o banco" atualizados.

**Não executado:** build e execução com o H2 (o Maven não baixa dependências no ambiente da IA). A equipe deve subir a API sem MySQL, rodar `carregar-demo.ps1` e conferir o `/health`. Ponto de atenção: o arquivo do H2 só abre em um programa por vez (a API e a IDE não podem usar a mesma pasta `dados/` ao mesmo tempo).

---

## Prompt 52 (20/11/2026)

**Prompt enviado:**

> Você consegue criar um ambiente de testes para poder testar se tudo funciona antes de nos entregar?

**Análise:** o ambiente da IA tem só um Java 21 de execução (com o módulo do compilador), sem Maven, sem as bibliotecas do Spring, sem PowerShell e sem internet. Logo, o sistema real **não pode ser compilado nem executado ali**. A IA separou o que pôde verificar sozinha do que precisa ser rodado pela equipe.

**Ações realizadas:**

- Testes JUnit em `src/test`: `FifoServiceTest` (regra FIFO pura) e `RoteiroApiTest` (roteiro do README pela API com `MockMvc`, banco H2 em memória e datas relativas a hoje, com rollback por teste). `src/test/resources/application.properties` isola os testes do banco real.
- `docs/teste-fumaca.ps1`: teste de fumaca pela API no ar, repetível, com saída OK/FALHOU e código de saída.
- `iniciar.ps1`: o build passa a usar `-Dmaven.test.skip=true`, para que um erro nos testes nunca impeça o programa de subir.
- `README.md`: seção "Testes (conferir antes de entregar)" com os três níveis de teste e um checklist.

**O que a IA conseguiu verificar de fato:** (1) `FifoService` e `FifoTeste` compilados e executados, com as saídas `FIFO OK`, `FIFO VIOLADO` e `Erro: lote inválido`; (2) sintaxe de todos os `.java` (main e test) e ausência de recursos além do Java 17, com `javac -source 17`: os únicos erros restantes são de bibliotecas ausentes; (3) simulação em Python das regras do `EstoqueService` aplicada ao roteiro do README, com resultado igual à tabela; (4) `app.js` e `sw.js` sem erro de sintaxe (`node --check`), `pom.xml` e manifesto bem formados, arquivos `.properties` coerentes; (5) os 6 QR Codes decodificados de volta com o código correto.

**Não verificado (precisa da equipe):** compilação com Maven, `mvnw test`, subida com H2, `iniciar.ps1`, `teste-fumaca.ps1` e demais scripts PowerShell (só conferidos por balanceamento de sintaxe), HTTPS, câmera e leitura de QR no celular. Possível ajuste: nomes de classes de teste do Spring Boot 4 (foram usadas só classes estáveis do `spring-test`, mas isso não foi compilado).

---

## Prompt 53 (20/11/2026)

**Prompt enviado:**

> Tentei rodar esta parte no celular: [seção "Uso no celular" do README]. Mas no meu powershell aparece isto: `powershell -ExecutionPolicy Bypass -File iniciar.ps1` -> `Java 17 ou mais novo e necessario (encontrado: 0). Instale o JDK 17+ ou ajuste o JAVA_HOME:`

**Diagnóstico:** erro do `iniciar.ps1` escrito pela IA, não do Java do usuário. O `java -version` escreve na saída de erro; com `$ErrorActionPreference = 'Stop'` e `2>&1`, o Windows PowerShell 5.1 lança exceção, o `catch` zerava a saída e a versão virava 0. Um `JAVA_HOME` apontando para um Java antigo ou inexistente também gerava o mesmo "0", com mensagem enganosa. Esse defeito não foi percebido antes porque o script nunca pôde ser executado no ambiente da IA (sem PowerShell).

**Correção:** `iniciar.ps1` agora checa o Java com `-XshowSettings:properties -version` sob `ErrorActionPreference = Continue`, lê `java.specification.version` e `java.home`, tenta o `JAVA_HOME` e, se estiver antigo ou inválido, cai para o `java` do PATH e aponta o `JAVA_HOME` (só naquela janela) para ele, para o `mvnw` compilar com o Java certo. Também passou a escolher o IP da placa com gateway (evita adaptadores virtuais) e a achar o `keytool` na mesma pasta do Java escolhido.

**Não executado:** o script corrigido (sem PowerShell no ambiente da IA); apenas balanceamento de sintaxe. A equipe deve testar.

---

## Prompt 54 (20/11/2026)

**Prompt enviado:**

> *(imagem: `ERR_CONNECTION_REFUSED` em `https://localhost:8443/` no Chrome e no Brave)* Tentei abrir no computador o link https://localhost:8443/ [...] Copiei tudo que apareceu no terminal do iniciar.bat: *(log completo da inicialização)*

**Diagnóstico (a partir do log):** o `iniciar.ps1` corrigido já detectava o Java 25, gerava o programa e o Tomcat chegou a inicializar na 8443 com HTTPS. A API caiu ao abrir o H2: `Database may be already in use` / `MVStoreException: The file is locked: ...\dados\cristalmaster.mv.db`, seguido do erro final `Unable to determine Dialect without JDBC metadata` (consequência, não causa). Como a API encerrou, o navegador recebeu `ERR_CONNECTION_REFUSED`. Algo mantinha o arquivo travado: outro processo Java com a API (outra janela ou IDE) ou o OneDrive (o projeto está em `C:\Users\...\OneDrive\Documentos\...`).

**Correção:** `application.properties` passa a aceitar `DB_ARQUIVO` (padrão `./dados/cristalmaster`); `iniciar.ps1` (a) com o projeto dentro do OneDrive guarda o banco em `%LOCALAPPDATA%\CristalMaster`, e (b) procura outro `java.exe` com `cristalmaster` na linha de comando e oferece encerrá-lo antes de subir. README: nova linha em "Problemas comuns" e notas sobre onde fica o banco.

**Não executado:** as alterações (sem PowerShell no ambiente da IA). A causa exata do travamento (processo duplicado ou OneDrive) não pôde ser confirmada pelo log e precisa ser conferida na máquina da equipe.

---

## Prompt 55 (20/11/2026)

**Prompt enviado:**

> Existe alguma forma de colocarmos a aplicação para funcionar apenas abrindo um arquivo que sobe a API e já libera o acesso ao site para PC e para celular?

**Análise:** o `iniciar.bat` já subia a API em HTTPS, mas ainda exigia passos manuais: liberar o firewall, abrir o navegador e digitar o IP no celular. A IA completou o fluxo de um clique. Um instalador `.exe` sem Java instalado continua fora do alcance (exigiria `jpackage` com JDK e Maven na máquina de build).

**Ações realizadas:**

- `iniciar.ps1`: cria a regra de firewall da porta 8443 (pede permissão de Administrador uma única vez); gera `certs\acesso.html` a partir do modelo; sobe a API com `Start-Process`, espera a porta 8443 abrir e abre o navegador no sistema e na página de acesso.
- `docs/acesso-modelo.html`: página com o QR Code do endereço do celular, instruções e botão para o PC. O QR é gerado por um codificador em JavaScript puro, sem bibliotecas e sem internet.
- `README.md`: seção "Uso no celular" reescrita para o fluxo de um clique.

**Verificado no ambiente da IA:** o codificador de QR (versões 1 a 8, com vários blocos de correção) foi decodificado de volta com OpenCV em 8 de 8 textos; a página foi renderizada no Chromium (Playwright) sem erro de JavaScript e o QR da captura de tela decodificou exatamente `https://192.168.1.5:8443/`; a sintaxe do `iniciar.ps1` foi conferida por balanceamento.

**Não executado:** o `iniciar.ps1` (sem PowerShell no ambiente da IA): firewall com elevação, detecção da porta, abertura do navegador e a leitura do QR pelo celular. A equipe deve testar.

---

## Prompt 56 (21/11/2026) — Roteirização do vídeo pitch (Saga SENAI)

**Prompt enviado:**

> Estamos trabalhando neste projeto em um grupo de 3 pessoas. Precisamos fazer um vídeo pitch sobre este projeto. *(regras da entrega: 2 a 3 minutos, YouTube público ou não listado, integrantes aparecendo e falando, proibida voz sintética, IA só para estruturar o roteiro; estrutura em 4 blocos: gancho e dor real, solução proposta, demonstração na prática, diferencial e convite; passo a passo de gravação, edição e publicação; prompt sugerido para gerar o roteiro)*

**Contexto usado pela IA:** README e AI_LOG do projeto (empresa Cristal Master, resinas e aditivos; problema do FIFO quebrado e do saldo digitado só no fim do turno; solução em PWA com QR Code; demonstração com `carregar-demo.ps1` e o roteiro do README).

**O que a IA entregou:** rascunho de roteiro de ~335 palavras em 4 blocos com falas divididas entre os três integrantes, indicação de rosto/tela em cada trecho, ordem de demonstração baseada no roteiro de testes do README, checklist de gravação e publicação e alertas (não prometer o que ainda não foi testado, confirmar a data da apresentação).

**Regra cumprida:** a IA ajudou apenas a estruturar o texto. A fala e a gravação são da equipe, sem narração ou voz sintética.

**Intervenção humana e refatoração:** [A EQUIPE PREENCHE: o que mudaram no texto para soar natural, quem falou cada bloco, tempo cronometrado do ensaio e do vídeo final, link do YouTube (público ou não listado) testado em aba anônima.]

---

## Prompt 57 (21/11/2026)

**Prompt enviado:**

> docs\carregar-demo.ps1 -Api — Rodei este arquivo pela IDE vscode e apareceu isto no terminal: *(5 linhas `Falhou:` em branco, seguidas de `Pronto. Abra http://localhost:8080/ no navegador.`)*

**Diagnóstico:** o botão Run do VS Code executa o script sem argumentos, então valeu o endereço padrão `http://localhost:8080`. A API estava no ar pelo `iniciar.bat`, que só atende em HTTPS na porta 8443; por isso as 5 chamadas falharam. A mensagem `Falhou:` saiu vazia porque, em falha de conexão, `ErrorDetails.Message` é nulo (só existe quando o servidor responde com corpo), e o aviso final também citava a porta errada.

**Correção:** `docs/carregar-demo.ps1`, `mock/simulador.ps1` e `docs/teste-fumaca.ps1` passaram a (a) procurar sozinhos a API em `https://localhost:8443` e depois em `http://localhost:8080` quando não recebem `-Api`, avisando se nenhuma responde; (b) aceitar o certificado autoassinado sempre, com `Add-Type` protegido contra execução repetida na mesma sessão do VS Code (antes daria erro de tipo já existente); (c) mostrar `Exception.Message` quando não há corpo de resposta; (d) citar o endereço real no aviso final; (e) usar `return` em vez de `exit` no teste de fumaça para não fechar o terminal do VS Code. Na primeira tentativa de edição, a IA danificou o `carregar-demo.ps1` (o delimitador do bloco parou dentro do `Add-Type`); o problema foi percebido pela contagem de chaves, os originais foram restaurados e a edição refeita.

**Não executado:** os scripts (sem PowerShell no ambiente da IA); apenas balanceamento de chaves/parênteses e conferência dos trechos alterados.

---

## Prompt 58 (21/11/2026)

**Prompt enviado:**

> Rodei o iniciar.bat e isto apareceu. *(saída: Java 25 detectado; "Projeto dentro do OneDrive: o banco fica em ...\AppData\Local\CristalMaster"; "Iniciando o sistema..."; "nenhum atributo de manifesto principal em target\cristalmaster-0.0.1-SNAPSHOT.jar"; "O sistema encerrou antes de ficar pronto.")*

**Diagnóstico:** o Java e o desvio do banco para fora do OneDrive funcionaram. O erro `no main manifest attribute` significa que o `.jar` em `target\` existe, mas é o simples (sem `Main-Class` do Spring Boot): o empacotamento (`repackage`) não terminou em algum build anterior, por exemplo interrompido ou travado pelo OneDrive. O `pom.xml` está correto (plugin `spring-boot-maven-plugin` padrão). A falha de projeto estava no `iniciar.ps1`, que só verificava se o arquivo existia e se o `pom.xml` era mais novo, e não se o `.jar` era executável.

**Correção:** `iniciar.ps1` agora (a) abre o `.jar` como zip e confere se o `META-INF/MANIFEST.MF` tem `Main-Class`; (b) regenera o programa quando o `.jar` não é executável ou quando `pom.xml` ou algum arquivo de `src` é mais novo; (c) apaga o `.jar` antigo antes de gerar e, se ele estiver em uso, avisa; (d) confere de novo o resultado do build e orienta o `clean package` se ainda não for executável. README: nova linha em "Problemas comuns".

**Não executado:** o script (sem PowerShell no ambiente da IA). A causa exata do build interrompido anterior não pôde ser confirmada.

---

## Prompt 59 (21/11/2026)

**Prompt enviado:**

> Estou neste passo do readme: "Carregue os 5 lotes de demonstração [...] `powershell -ExecutionPolicy Bypass -File docs\carregar-demo.ps1 -Api https://localhost:8443`". Mas meu terminal retorna isto: *(5 linhas `Falhou: O servidor remoto retornou um erro: (400) Solicitação Incorreta.` e `Pronto. Abra https://localhost:8443/ no navegador.`)*

**Diagnóstico:** a API estava no ar e acessível por HTTPS (a conexão não falhou); o `400` vem de regra de negócio. Lendo `EstoqueService.cadastrarLote`, as únicas recusas com 400 são validade não posterior à entrada (não é o caso: as datas do script são válidas), código de lote repetido e fileira ocupada. Logo, os 5 lotes provavelmente já estavam no banco (carga anterior). A IA não conseguiu confirmar isso pelo terminal do usuário; o script escondia a mensagem real porque o Windows PowerShell 5.1 não preenche `ErrorDetails.Message` nesse caso.

**Correção:** `docs/carregar-demo.ps1` agora lê o corpo da resposta de erro e mostra a mensagem da API, informa `Ja existia: LOTxxx` quando o lote já foi carregado e avisa como zerar o banco. README: linha em "Problemas comuns".

**Não executado:** o script (sem PowerShell no ambiente da IA).

---

## Prompt 60 (21/11/2026)

**Prompt enviado:**

> Estou no computador da faculdade e meu projeto não está rodando. segue a saída do terminal: *(`.\mvnw.cmd -v` mostra Java 11.0.16 (OpenLogic, `C:\Program Files\OpenJDK\jdk-11.0.16.8-hotspot`); depois `$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"` e novo `.\mvnw.cmd -v` retorna "The JAVA_HOME environment variable is not defined correctly")*

**Diagnóstico:** o computador do laboratório só tem Java 11, e o projeto exige 17+ (Spring Boot 4). O usuário copiou literalmente a linha de exemplo do README (`C:\Program Files\Java\jdk-17`), pasta que não existe nessa máquina; por isso o `mvnw` passou a recusar o `JAVA_HOME`. Rebaixar o projeto para Java 11 não é possível (exigiria voltar ao Spring Boot 2.7, sem suporte).

**Solução imediata (comandos entregues ao usuário):** `Remove-Item Env:JAVA_HOME`; baixar o Eclipse Temurin 17 em zip (`https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse`, ~190 MB, sem instalar e sem Administrador) para `%USERPROFILE%\jdk17`; apontar o `JAVA_HOME` para a pasta extraída e conferir com `.\mvnw.cmd -v`. O link foi conferido em pesquisa na web; o download em si não pôde ser testado no ambiente da IA.

**Melhoria no projeto:** `iniciar.ps1` agora procura um JDK portátil na pasta `jdk\` do projeto e, se não houver Java 17+ no computador, pergunta se pode baixar o Temurin 17 para lá (e usa-o, apontando o `JAVA_HOME` só naquela janela). `.gitignore` ignora `jdk/`. README: nova linha em "Problemas comuns". Também foi observado que o exemplo do README induz a erro e precisa ser conferido antes de usar.

**Não executado:** o script alterado (sem PowerShell no ambiente da IA) e o download. A rede da faculdade pode bloquear o download; nesse caso, baixar o zip em outro computador e extrair em `jdk\`.

---

## Prompt 61 (21/11/2026)

**Prompt enviado:**

> Abri o meu iniciar.bat e recebi este retorno: *("Aviso de segurança ... Deseja executar ...\iniciar.ps1? [N] [R] [U]" respondido com R; "o JAVA_HOME (...jdk-11.0.16.8-hotspot\) aponta para um Java antigo (versao 11)"; "Java: C:\Program Files\Common Files\Oracle\Java\javapath\java.exe (versao 27)"; falha do `maven-compiler-plugin` com `ExceptionInInitializerError: com.sun.tools.javac.tree.EndPosTable` e avisos de `lombok.permit.Permit`)*

**Diagnóstico:** (1) O Windows pediu confirmação porque os arquivos vieram de download (marca de zona da Internet) e a política do computador exige isso. (2) A detecção do `iniciar.ps1` aceitou qualquer Java 17 ou mais novo e escolheu o Java 27 do PATH; o Lombok do projeto ainda não suporta o `javac` dessa versão, o que gera esse `ExceptionInInitializerError` (o Java 25, usado antes pela equipe, compilou normalmente). Erro de projeto do script: faltava um limite máximo.

**Correção:** `iniciar.ps1` passa a exigir JDK (com `javac`) de 17 a 25; procura em `JAVA_HOME`, no PATH, em pastas comuns de instalação, na pasta `jdk\` do projeto e, por último, oferece baixar o JDK 17 portátil; avisa por que ignorou cada Java; usa o `java.home` real (e não o atalho `javapath`) para executar o programa e para o `keytool`. `iniciar.bat` executa `Unblock-File` nos scripts antes de iniciar. README: faixa 17 a 25 e duas novas linhas em "Problemas comuns".

**Não executado:** o script (sem PowerShell no ambiente da IA). O limite de 25 vem do resultado observado (Java 25 compilou, Java 27 falhou); versões 26 e 28+ não foram testadas.

---
