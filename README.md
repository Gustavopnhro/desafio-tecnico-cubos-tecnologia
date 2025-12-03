# Desafio técnico - Cubos Tecnologia

Documento requerido para a exibição dos comandos para execução em casa seção.

## Docker (como rodar)

Pensando em algo direto e rápido o ambiente foi preparado para subir tudo via Docker Compose: frontend (Nginx), backend (Node) e Postgres conforme o desafio

1. Requisitos: ter Docker Desktop/Engine rodando.
2. Copie o `.env.example` para `.env`.
3. Na raiz `desafio-tecnico`, execute:
   ```
   docker compose up -d --build
   ```
   Isso cria as imagens locais e sobe 3 containers. O backend fica apenas na rede privada; o frontend exige a porta 80; o Postgres fica interno.
4. Teste a página: abra `http://localhost` no navegador. O frontend chama `/api`, que passa pelo Nginx até o backend, que por sua vez vai consultar o Postgres já inicializado com o script em `sql/script.sql`.
5. Para acompanhar os logs:
   ```
   docker compose logs -f
   ```
6. Para parar:
   ```
   docker compose down
   ```

7. Para parar e limpar os resquícios:
   ```
   docker compose down -v
   ```


## Terraform (opcional)

Se preferem orquestrar via Terraform localmente, há um modulo em `terraform/` usando o provider Docker que replica o docker-compose.

1. Instale Terraform (>= 1.6) e deixe o Docker rodando.
2. No diretorio `terraform`:
   ```
   terraform init
   terraform apply
   ```
   Isso cria redes `tf_public`/`tf_private`, volume `tf_postgres_data`, containers `tf-postgres`, `tf-backend`, `tf-frontend` e expõe o frontend na porta 80.
3. Para destruir:
   ```
   terraform destroy
   ```

Observacoes:
- Credenciais padrao estao em `variables.tf`; sobreponha com `-var` ou `terraform.tfvars` para nao usar os valores de exemplo.
- O script SQL é montado via bind em `/docker-entrypoint-initdb.d/init.sql`.
- Os containers usam `restart = "always"` para reerguer automaticamente.

## Variaveis do backend

Para que o backend leia as configuracoes do banco e da porta que o frontend usa, foram adicionadas as variaveis:
```js
const user = process.env.DB_USER;
const pass = process.env.DB_PASSWORD;
const host = process.env.DB_HOST;
const db_port = process.env.DB_PORT;
const port = Number(process.env.BACKEND_PORT);
```
Elas serao preenchidas a partir do `.env` (via `env_file` no docker-compose). Sem elas o backend nao consegue montar a string de conexao nem saber a porta de escuta.


Notas:
- O Postgres usa a imagem `postgres:15.8-alpine` com healthcheck; o volume `postgres-data` persiste os dados.
- O backend recebe variações via `.env` e não exige porta para fora; o acesso será sempre pelo proxy `/api`.

## Variáveis do backend

Para que o backend leia as configurações do banco e da porta que o frontend será exposto, foram adicionadas as variáveis:
```js
const user = process.env.DB_USER;
const pass = process.env.DB_PASSWORD;
const host = process.env.DB_HOST;
const db_port = process.env.DB_PORT;
const port = Number(process.env.BACKEND_PORT);
```
Elas vão ser preenchidas a partir do `.env` (via `env_file` no docker-compose). Sem elas o backend não vai conseguir montar a string de conexão do banco, então garanta que está preenchido corretamente.
