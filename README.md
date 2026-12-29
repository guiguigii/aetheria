# AETHERIA

**O Mundo Além das Muralhas**

MMORPG medieval para Discord em português brasileiro. O servidor mantém personagens globais, um mundo compartilhado e carteiras e cofres separados por servidor Discord.

## Conteúdo e sistemas

- Seis classes, 18 especializações, 42 técnicas, progressão até o nível 100 e redistribuição de atributos.
- Cinco regiões ilustradas, localidades com NPCs, missões recorrentes e permanentes, reputação regional e de facção.
- Combates persistentes por turnos, habilidades, efeitos, itens, chefes cooperativos, incursões mundiais compartilhadas e masmorras com salas procedurais reproduzíveis por semente.
- Equipamentos, melhorias pessoais, durabilidade, reparo, comparação, desmontagem e depósito.
- Nove ofícios, coleta, fabricação, ferramentas e especializações. A ferramenta no inventário aumenta a experiência do respectivo ofício.
- Lojas, mercado, leilões, trocas diretas, taxas e registros financeiros. Cristais desbloqueiam títulos cosméticos.
- Grupos, guildas, cargos, liderança, cofres, construções, diplomacia e guerras.
- Duelos e arenas 2 contra 2 e 3 contra 3, classificação, temporadas, torneios de eliminação simples, dupla e todos contra todos.
- Administração com auditoria, sanções por servidor, limites de uso e manutenção por BullMQ e Redis.

O catálogo de comandos está em [docs/commands.md](docs/commands.md). Dentro do Discord, use `/ajuda` e selecione uma área.

## Requisitos

Node.js 22.18 ou superior, npm, PostgreSQL 16 e Redis 7. Para implantação em contêineres, use Docker com Compose. O Redis é opcional na execução local, pois o bot usa um temporizador de manutenção quando `REDIS_URL` está vazio. Use Redis para filas persistentes.

## Configurar o Discord

1. Crie uma aplicação no [Discord Developer Portal](https://discord.com/developers/applications), abra a seção Bot e obtenha o token. Guarde-o apenas no ambiente do servidor.
2. Copie o Application ID para `DISCORD_CLIENT_ID`. Configure o token em `DISCORD_TOKEN`.
3. Em Installation ou OAuth2, gere um convite com os escopos `bot` e `applications.commands`. Conceda ao bot acesso ao canal, envio de mensagens, embeds e anexos. Os jogadores precisam poder usar comandos de aplicativo.
4. Para testar comandos em um servidor específico, configure `DISCORD_GUILD_ID`. Sem ele, os comandos são publicados globalmente e podem levar algum tempo para aparecer.
5. Administradores do Discord podem operar `/admin` no próprio servidor. Opcionalmente, `ADMIN_ROLE_ID` autoriza um cargo específico. Para criar conteúdo mundial compartilhado, o operador também deve incluir o ID do administrador em `WORLD_ADMIN_IDS`.

O bot usa interações de aplicativo e não precisa do privilégio Message Content. Convites de jogadores usam códigos e não enviam mensagens privadas automaticamente.

## Instalação local

1. Copie `.env.example` para `.env` e preencha as variáveis. Crie um banco PostgreSQL dedicado e ajuste `DATABASE_URL`. Configure `REDIS_URL` para o Redis disponível.
2. Na raiz do projeto, execute:

```sh
npm ci
npm run db:generate
npm run build
npm run db:migrate
npm run db:seed
npm start
```

O processo registra os comandos no Discord e conecta o bot. O comando `npm test` compila o projeto e executa os testes, incluindo integração com PostgreSQL via PGlite.

## Docker

Copie `.env.example` para `.env`, configure as credenciais Discord e substitua `POSTGRES_PASSWORD` por uma senha forte. Para senhas com caracteres especiais, use uma senha segura compatível com URL ou ajuste a codificação na configuração da conexão.

```sh
docker compose up --build -d
docker compose logs -f aetheria
```

O Compose inicia PostgreSQL, Redis e o bot. Dados do banco e da fila permanecem nos volumes nomeados. O banco e o Redis não são publicados na internet pelo arquivo Compose. Para parar, use `docker compose down`. A opção `-v` remove os volumes e seus dados.

## Configuração

| Variável | Uso |
| --- | --- |
| `DISCORD_TOKEN` | Token secreto do bot |
| `DISCORD_CLIENT_ID` | ID da aplicação |
| `DISCORD_GUILD_ID` | Servidor opcional para registro de comandos de teste |
| `DATABASE_URL` | URL PostgreSQL para Prisma |
| `REDIS_URL` | URL Redis para BullMQ |
| `POSTGRES_PASSWORD` | Senha usada pelo Compose |
| `ATTRIBUTE_RESET_COST` | Custo em ouro da redistribuição |
| `ADMIN_ROLE_ID` | Cargo autorizado a administrar o servidor |
| `WORLD_ADMIN_IDS` | IDs Discord autorizados a cadastrar conteúdo global, separados por vírgula |

## Banco, atualização e recuperação

O schema está em `prisma/schema.prisma` e a migração inicial em `prisma/migrations`. A carga inicial usa operações de atualização por ID. A execução do seed atualiza definições de conteúdo existentes, portanto faça backup antes de personalizá-las.

Para atualizar, faça backup, instale as dependências com `npm ci`, gere o cliente, compile e execute `npm run db:migrate`. Execute o seed quando houver mudanças no conteúdo inicial. No Docker, reconstrua a imagem e confira os logs.

Os scripts de backup e recuperação exigem Node.js, `pg_dump`, `pg_restore` e a variável `DATABASE_URL` exportada no ambiente. Execute-os a partir da raiz do projeto.

```sh
sh scripts/backup.sh
RESTORE_CONFIRM=YES sh scripts/restore.sh backups/arquivo.dump
```

Restaure em um banco vazio, com o bot parado. Guarde backups fora do servidor e teste restaurações periódicas. O índice do arquivo é verificado pelo script de backup.

## Organização

- `src/core` contém regras de combate, torneios e conquistas.
- `src/services` contém operações de jogo e transações.
- `src/index.js` integra os serviços às interações Discord.
- `src/workers` contém manutenção agendada.
- `src/content.js` e `src/world-locations.js` definem conteúdo inicial.
- `assets` contém ilustrações originais e seus geradores estão em `scripts`.
- `test` contém testes unitários e de integração.

## Hospedagem

Use um processo com conexão persistente ao Discord, PostgreSQL com armazenamento durável e Redis acessível. Planos gratuitos e ambientes como Replit podem suspender processos, limitar memória ou oferecer armazenamento efêmero. Verifique as condições do plano antes de hospedar uma comunidade. Para produção, configure monitoramento, backups externos e segredos pelo provedor.

## Validação

Consulte [docs/validation.md](docs/validation.md) para resultados executados, limitações e verificações de implantação. Não inclua o arquivo `.env` em repositórios ou pacotes.
