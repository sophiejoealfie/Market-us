# Social integrations — implementation plan

All connections are pending implementation and provider approval.

| Provider | Official API family | Intended publishing |
|---|---|---|
| Facebook | Meta Graph | Pages |
| Instagram | Instagram API | Eligible professional accounts |
| LinkedIn | LinkedIn Marketing / Share APIs | Authorized member or organization |
| TikTok | Content Posting API | Video |
| X | X API | Posts |
| YouTube | YouTube Data API | Video |
| Pinterest | Pinterest API | Pins |
| Threads | Threads API | Posts |
| Google Business Profile | Business Profile APIs | Eligible location updates |

## Backend contract
Authenticate the user, verify workspace membership, initiate provider OAuth with expiring single-use state bound to the user/workspace, and use PKCE where supported. Validate callback state and exchange authorization codes on the server. Encrypt access and refresh tokens with managed keys; never send them to the dashboard or log them. Track expiry, scopes and provider account identifiers. Support revocation and disconnection.

Create a campaign with per-channel content and media validation. Store a separate delivery job for each selected account, with schedule, idempotency key, attempt count and status. A worker verifies authorization, refreshes tokens as supported and publishes via a provider adapter. Respect rate limits and reconcile uncertain results before retrying. Record provider post IDs and sanitized errors.

Inbound comments, messages and reviews require separate capabilities, permissions and verified webhooks where available. Do not promise universal inbox access. Add workspace isolation, audit logging, consent, deletion and integration tests before launch.

## Production prerequisites
Managed authentication, database and row-level authorization; durable job queue; secure media storage; HTTPS callback URLs; provider developer apps and approvals; privacy policy and terms. No secrets in GitHub.
