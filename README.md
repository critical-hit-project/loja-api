# loja-service

Carrinho de compras do Critical Hit. Valida o jogo no `jogo-service` e cobra o usuário no `usuario-service`.

Porta **8080** · Banco `critical_hit`, schema `loja`.

## Links

- Swagger UI: http://localhost:8080/swagger-ui/index.html
- OpenAPI: http://localhost:8080/v3/api-docs

## Como executar

Este é o único `docker-compose.yaml` usado. Ele sobe tudo:

| Serviço | Porta | Pasta |
|---|---|---|
| postgres | 5435 (host) → 5432 | – |
| jogo-service | 8081 | `../jogo` |
| usuario-service | 8082 | `../usuario-api` |
| loja-service | 8080 | `.` |

```powershell
docker compose up -d --build
```

Para apagar o banco e recriar os dados padrão: `docker compose down -v`.

## Como os serviços se conectam

A loja chama os outros pelo nome do serviço na rede do Docker:

| Variável | Valor no compose |
|---|---|
| `SERVICES_JOGO_URL` | `http://jogo-service:8081` |
| `SERVICES_USUARIO_URL` | `http://usuario-service:8082` |

## Endpoints

| Método | Endpoint | Descrição |
|---|---|---|
| POST | `/carrinho` | Comprar: `{"usuarioId": 1, "jogoIds": [1, 2]}` |
| GET | `/carrinho` | Listar todos |
| GET | `/carrinho/{id}` | Buscar por id |
| GET | `/carrinho/usuario/{usuarioId}` | Por usuário |
| GET | `/carrinho/status/{status}` | Por status (`ABERTO`, `FINALIZADO`, `CANCELADO`) |
| GET | `/carrinho/data/{data}` | Por data (`2026-12-02`) |

## Fluxo da compra

1. Cria o carrinho `ABERTO`.
2. Busca cada jogo no `jogo-service`. O jogo precisa estar habilitado.
3. Soma os preços e chama `POST /usuarios/{id}/compras/efetivar` no `usuario-service`.
4. Marca o carrinho `FINALIZADO`. Se algo falhar, marca `CANCELADO`.

## Roteiro de teste (Swagger)

Os dados padrão vêm das migrations V2 do jogo e do usuário.

| Teste | Entrada | Esperado |
|---|---|---|
| Compra normal | usuário 1, jogos `[1]` | `FINALIZADO`, carteira 500 → 250,10 |
| Saldo insuficiente | usuário 2, jogos `[1]` | falha, carrinho `CANCELADO` |
| Jogo indisponível | usuário 1, jogos `[10]` | falha, carrinho `CANCELADO` |
| Jogo já comprado | repetir a compra normal | falha, carrinho `CANCELADO` |
