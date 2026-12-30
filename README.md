# Retrato — cadastro e contagem de pessoas

Aplicação Rails para cadastrar pessoas e acompanhar os números do grupo. O painel apresenta quatro cards coloridos com gráficos de pizza para gênero, idades e cidades; as distribuições de idade e cidade mostram as cinco categorias mais frequentes e agrupam o restante em “Outros”. A lista de cadastros tem altura fixa, rolagem própria e busca pelo nome.

O formulário inclui **País** e **Cidade**: São Paulo é uma cidade, então os dois dados ficam separados.

## Requisitos

- Ruby 4.0.6 locally; Render uses Ruby 3.4.13 from `.ruby-version`
- Bundler

## Preparar e iniciar

No PowerShell, na pasta do projeto:

```powershell
cd D:\Projetos_calude\Ruby_and_gemini
bundle install
bundle exec rails db:prepare
bundle exec rails server
```

Abra <http://localhost:3000>. Os dados ficam no SQLite local, em `storage\development.sqlite3`.

## Testes

```powershell
bundle exec rails test
```

## Publicar no Render

O arquivo `render.yaml` configura um serviço Ruby e um PostgreSQL gratuitos. O serviço gratuito pode dormir quando não recebe acessos, e o PostgreSQL gratuito expira após 30 dias. A base SQLite local não é apagada nem substituída.

1. Crie um repositório GitHub privado e envie o projeto. Não adicione arquivos de banco, `config\master.key` ou URLs de conexão; eles são ignorados pelo Git.
2. No Render, crie um **Blueprint** conectado ao repositório e informe o conteúdo de `config\master.key` quando for solicitado para `RAILS_MASTER_KEY`.
3. Aguarde o deploy e a migração automática do PostgreSQL. O Render fornecerá a URL pública do app.
4. Para importar os cadastros do SQLite local, use a **External Database URL** do PostgreSQL no PowerShell. A URL é segredo: não a salve no repositório nem a compartilhe.

```powershell
$env:DATABASE_URL = Read-Host "External Database URL do Render"
$env:RAILS_ENV = "production"
bundle exec rails data:import_local_people
Remove-Item Env:DATABASE_URL
Remove-Item Env:RAILS_ENV
```

A importação mantém os IDs e horários originais, ignora IDs já existentes e pode ser executada novamente sem duplicar os mesmos registros. O banco SQLite local permanece intacto.
