# Comunicados Escolares API

API REST em Ruby on Rails para gerenciamento de comunicados escolares, com envio assíncrono e estatísticas de leitura.

## Stack

- Ruby `3.0.0`
- Rails `7.1`
- PostgreSQL
- Active Job (fila assíncrona padrão do Rails em desenvolvimento)

## Funcionalidades implementadas

- CRUD de comunicados
- Seleção de destinatários por:
  - escola inteira (`whole_school`)
  - turmas específicas (`classrooms`)
  - alunos específicos (`students`)
- Envio assíncrono de comunicado com fanout em lotes para responsáveis
- Registro de entregas por responsável/aluno (`announcement_deliveries`)
- Marcação de leitura por responsável com `read_at`
- Estatísticas por comunicado:
  - total de destinatários
  - lidos
  - não lidos
  - percentual de leitura

## Modelagem (resumo)

- `School` has_many `Classroom`
- `Classroom` has_many `Student` (via `ClassroomStudent`)
- `Student` has_many `Guardian` (via `GuardianStudent`)
- `Announcement` pertence a `School`, e guarda segmentação:
  - `AnnouncementClassroom` para turmas
  - `AnnouncementStudent` para alunos
- `AnnouncementDelivery` representa a entrega final para cada par `guardian + student`

Foram adicionados índices compostos e constraints de unicidade para reduzir custo de consulta e evitar duplicidade de entrega.

## Endpoints

### Comunicados

- `GET /announcements`
- `POST /announcements`
- `GET /announcements/:id`
- `PATCH /announcements/:id`
- `DELETE /announcements/:id`
- `POST /announcements/:id/send`
- `GET /announcements/:id/stats`

### Entregas/Leitura

- `GET /announcement_deliveries`
- `PATCH /announcement_deliveries/:id/read`

## Headers usados

- `X-School-Id`: obrigatório para endpoints de comunicados
- `X-Guardian-Id`: obrigatório para endpoints de entregas/leitura

## Payload de criação/edição de comunicado

Exemplo `whole_school`:

```json
{
  "announcement": {
    "title": "Reunião pedagógica",
    "content": "Detalhes da reunião",
    "attachment_url": "https://cdn.exemplo.com/arquivo.pdf",
    "target_type": "whole_school"
  }
}
```

Exemplo `classrooms`:

```json
{
  "announcement": {
    "title": "Aviso para turmas",
    "content": "Conteúdo",
    "target_type": "classrooms",
    "classroom_ids": [1, 2, 3]
  }
}
```

Exemplo `students`:

```json
{
  "announcement": {
    "title": "Aviso individual",
    "content": "Conteúdo",
    "target_type": "students",
    "student_ids": [10, 20, 30]
  }
}
```

## Setup

1) Instalar dependências:

```bash
bundle install
```

2) Configurar acesso ao PostgreSQL no `config/database.yml`.

Se o seu usuário Linux não existir como role no Postgres, crie com:

```bash
sudo -u postgres createuser --superuser $USER
```

3) Preparar banco:

```bash
bundle exec rails db:prepare
```

4) Popular com volume alto (padrão: 10k alunos / 15k responsáveis):

```bash
bundle exec rails db:seed
```

Você pode sobrescrever o volume com variáveis:

```bash
SEED_STUDENTS_COUNT=10000 SEED_GUARDIANS_COUNT=15000 SEED_CLASSROOMS_COUNT=50 SEED_SCHOOLS_COUNT=3 bundle exec rails db:seed
```

5) Subir API:

```bash
bundle exec rails server
```

## Rodando com Docker

Pré-requisito: Docker e Docker Compose instalados.

1) Subir containers:

```bash
docker compose up --build
```

2) Em outro terminal, popular o banco:

```bash
docker compose exec api bundle exec rails db:seed
```

3) API disponível em:

- `http://localhost:3000`

Comandos úteis:

```bash
docker compose down
docker compose down -v
```

## Validação rápida

Use o arquivo `requests.http` (na raiz do projeto) para testar os endpoints.

## Decisões técnicas importantes

- **Fanout em lotes**: `AnnouncementFanoutService` processa estudantes em batches (`in_batches`) e usa `insert_all` para escrita massiva.
- **Assíncrono**: `ProcessAnnouncementJob` executa o processamento fora da request de envio.
- **Integridade de dados**: índices únicos impedem duplicidade nos relacionamentos e nas entregas.
- **Escalabilidade inicial**: queries de estatísticas usam contagens no banco com índice por `announcement_id` e `status`.
