# Estúdio Fotográfico — App Flutter (CRUD de sessões)

Aplicativo Flutter que consome uma API REST e executa as quatro operações CRUD
(listar, cadastrar, editar e excluir) sobre o recurso **sessao**.

## Campos
| Campo   | Tipo   |
|---------|--------|
| id      | int (gerado pela API, preservado em PUT/DELETE) |
| cliente | String |
| tipo    | String |
| valor   | double |

## URL-base utilizada
`http://10.0.2.2:3000/sessoes` (emulador Android)

Para outros ambientes, altere a constante `baseUrl` em `lib/sessao_service.dart`:
- iOS (API no mesmo computador): `http://localhost:3000/sessoes`
- Dispositivo físico: `http://<IP-DO-COMPUTADOR>:3000/sessoes`

## Endpoints
- `GET /sessoes` — lista
- `POST /sessoes` — cadastra (`{"cliente","tipo","valor"}`)
- `PUT /sessoes/:id` — atualiza
- `DELETE /sessoes/:id` — remove (com confirmação no app)

## Como executar
1. Instale o [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x).
2. Clone o repositório e, na pasta do projeto, gere as pastas de plataforma (apenas na primeira vez):
   ```bash
   flutter create . --project-name estudio_fotografico
   flutter pub get
   ```
3. **Android:** como a API usa HTTP (sem TLS), em `android/app/src/main/AndroidManifest.xml`
   adicione ao `<application ...>` o atributo `android:usesCleartextTraffic="true"`
   (e `<uses-permission android:name="android.permission.INTERNET"/>` caso não exista).
4. Inicie a API do professor (porta 3000), abra um emulador e rode:
   ```bash
   flutter run
   ```

## Estrutura
- `lib/main.dart` — ponto de entrada
- `lib/sessao.dart` — modelo
- `lib/sessao_service.dart` — chamadas HTTP e tratamento de erros
- `lib/sessoes_page.dart` — listagem, exclusão com confirmação
- `lib/sessao_form_page.dart` — formulário de cadastro/edição com validação

## Funcionalidades
- Listagem com cliente, tipo e valor; puxar para atualizar.
- Cadastro e edição pelo mesmo formulário (edição vem pré-preenchida, mantém o `id`).
- Exclusão com diálogo de confirmação.
- Listagem recarregada após cadastrar/editar/excluir.
- Mensagens de erro quando a API falha ou está inacessível.
